import ObjectiveC
import SwiftUI
import UIKit

// MARK: - Bottom gesture preference

enum BottomGestureMode: String, CaseIterable, Identifiable {
    case off = "off"
    case deferOnly = "defer"
    case deferAndSwitcher = "switcher"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .off: return L10n.gestureOff
        case .deferOnly: return L10n.gestureDeferOnly
        case .deferAndSwitcher: return L10n.gestureDeferAndSwitcher
        }
    }

    static var current: BottomGestureMode {
        let raw = UserDefaults.standard.string(
            forKey: StripKey.bottomGestureMode) ?? "off"
        return BottomGestureMode(rawValue: raw) ?? .off
    }
}

// MARK: - Home bar deferral + bottom swipe-up catcher

final class BottomGestureController: NSObject {
    static let shared = BottomGestureController()

    private weak var hookedVC: UIViewController?
    private var hookedClasses = Set<ObjectIdentifier>()
    private var catcherWindow: UIWindow?
    private weak var manager: NSObject?
    private var lastDeferred = false
    private var lastAutoHide = false
    private var didTriggerForPan = false

    private override init() { super.init() }

    private var hasVisibleFullScreenApp: Bool {
        RunningApps.shared.liveEntries().contains { entry in
            guard let view = entry.view else { return false }
            return !view.isHidden && view.alpha > 0.1
                && CardSwitcher.isMaximized(view)
        }
    }

    private func shouldDefer() -> Bool {
        BottomGestureMode.current != .off && hasVisibleFullScreenApp
    }

    private func shouldAutoHide() -> Bool {
        UserDefaults.standard.bool(forKey: StripKey.autoHideHome)
            && hasVisibleFullScreenApp
    }

    func update(manager: NSObject?) {
        // Never overwrite a valid dock manager with nil (e.g. from apply()).
        if let manager {
            self.manager = manager
        }
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first,
              let rootVC = scene.windows.first?.rootViewController
        else { return }

        installHooksIfNeeded(on: rootVC)

        let deferNow = shouldDefer()
        let autoHideNow = shouldAutoHide()
        if deferNow != lastDeferred {
            lastDeferred = deferNow
            rootVC.setNeedsUpdateOfScreenEdgesDeferringSystemGestures()
        }
        if autoHideNow != lastAutoHide {
            lastAutoHide = autoHideNow
            rootVC.setNeedsUpdateOfHomeIndicatorAutoHidden()
        }

        let showCatcher = BottomGestureMode.current == .deferAndSwitcher
            && hasVisibleFullScreenApp
            && !CardSwitcher.shared.isOpen
        if showCatcher {
            ensureCatcher(in: scene)
            catcherWindow?.isHidden = false
        } else {
            catcherWindow?.isHidden = true
        }
    }

    func apply() {
        lastDeferred = !shouldDefer()
        lastAutoHide = !shouldAutoHide()
        update(manager: self.manager)
    }

    private func installHooksIfNeeded(on rootVC: UIViewController) {
        hookedVC = rootVC
        let cls: AnyClass = type(of: rootVC)
        let id = ObjectIdentifier(cls)
        guard !hookedClasses.contains(id) else { return }
        hookedClasses.insert(id)

        // 1. preferredScreenEdgesDeferringSystemGestures
        let edgeSel = #selector(
            getter: UIViewController.preferredScreenEdgesDeferringSystemGestures)
        if let method = class_getInstanceMethod(cls, edgeSel) {
            typealias Fn = @convention(c) (AnyObject, Selector) -> UInt
            let original = unsafeBitCast(
                method_getImplementation(method), to: Fn.self)
            let block: @convention(block) (AnyObject) -> UInt = { me in
                if BottomGestureController.shared.shouldDefer() {
                    return UIRectEdge.bottom.rawValue
                }
                return original(me, edgeSel)
            }
            class_replaceMethod(
                cls, edgeSel,
                imp_implementationWithBlock(block),
                method_getTypeEncoding(method))
        }

        // 2. childForScreenEdgesDeferringSystemGestures
        let childSel = #selector(
            getter: UIViewController.childForScreenEdgesDeferringSystemGestures)
        if let method = class_getInstanceMethod(cls, childSel) {
            typealias Fn = @convention(c) (AnyObject, Selector) -> UIViewController?
            let original = unsafeBitCast(
                method_getImplementation(method), to: Fn.self)
            let block: @convention(block) (AnyObject) -> UIViewController? = { me in
                if BottomGestureController.shared.shouldDefer() {
                    return nil
                }
                return original(me, childSel)
            }
            class_replaceMethod(
                cls, childSel,
                imp_implementationWithBlock(block),
                method_getTypeEncoding(method))
        }

        // 3. prefersHomeIndicatorAutoHidden
        let hideSel = #selector(
            getter: UIViewController.prefersHomeIndicatorAutoHidden)
        if let method = class_getInstanceMethod(cls, hideSel) {
            typealias Fn = @convention(c) (AnyObject, Selector) -> Bool
            let original = unsafeBitCast(
                method_getImplementation(method), to: Fn.self)
            let block: @convention(block) (AnyObject) -> Bool = { me in
                if BottomGestureController.shared.shouldAutoHide() {
                    return true
                }
                return original(me, hideSel)
            }
            class_replaceMethod(
                cls, hideSel,
                imp_implementationWithBlock(block),
                method_getTypeEncoding(method))
        }
    }

    private func ensureCatcher(in scene: UIWindowScene) {
        let bounds = scene.coordinateSpace.bounds
        let width: CGFloat = min(200, bounds.width * 0.5)
        let height: CGFloat = 36
        let frame = CGRect(
            x: (bounds.width - width) / 2,
            y: bounds.height - height,
            width: width,
            height: height)

        if let existing = catcherWindow {
            if existing.frame != frame {
                existing.frame = frame
            }
            return
        }

        let win = UIWindow(windowScene: scene)
        // Match FloatingOrb's windowLevel so the catcher reliably sits above
        // full-screen multitask guest windows.
        win.windowLevel = .alert
        win.backgroundColor = .clear
        win.frame = frame

        let vc = UIViewController()
        vc.view.backgroundColor = UIColor.black.withAlphaComponent(0.01)
        let pan = UIPanGestureRecognizer(
            target: self, action: #selector(handleBottomPan(_:)))
        pan.cancelsTouchesInView = true
        vc.view.addGestureRecognizer(pan)
        win.rootViewController = vc
        catcherWindow = win
    }

    @objc private func handleBottomPan(_ gesture: UIPanGestureRecognizer) {
        switch gesture.state {
        case .began:
            didTriggerForPan = false
        case .changed, .ended:
            guard !didTriggerForPan else { return }
            let translation = gesture.translation(in: nil)
            let velocity = gesture.velocity(in: nil)
            if translation.y < -22 || velocity.y < -220 {
                didTriggerForPan = true
                guard let manager = self.manager else { return }
                UIImpactFeedbackGenerator(style: .light)
                    .impactOccurred()
                catcherWindow?.isHidden = true
                CardSwitcher.shared.show(manager: manager)
            }
            if gesture.state == .ended {
                didTriggerForPan = false
            }
        case .cancelled:
            didTriggerForPan = false
        default:
            break
        }
    }
}

// MARK: - LiveContainer UIAddOn Settings Page

@_cdecl("LCABMakeSettingsViewController")
public func lcabMakeSettingsViewController() -> UIViewController {
    let vc = UIHostingController(rootView: LCABSettingsView())
    vc.title = "LC Advanced Background"
    return vc
}

struct LCABSettingsView: View {
    @AppStorage(StripKey.bottomGestureMode)
    private var bottomGestureRaw: String = BottomGestureMode.off.rawValue
    @AppStorage(StripKey.autoHideHome)
    private var autoHideHome: Bool = false

    @AppStorage(StripKey.width) private var stripW: Double = 20
    @AppStorage(StripKey.height) private var stripH: Double = 96
    @AppStorage(StripKey.alpha) private var stripAlpha: Double = 1.0
    @AppStorage(StripKey.radius) private var stripRadius: Double = 10
    @AppStorage(StripKey.tintButtons) private var tintButtons: Bool = true

    private var gestureMode: Binding<BottomGestureMode> {
        Binding(
            get: { BottomGestureMode(rawValue: bottomGestureRaw) ?? .off },
            set: { newValue in
                bottomGestureRaw = newValue.rawValue
                BottomGestureController.shared.apply()
            }
        )
    }

    var body: some View {
        Form {
            Section {
                Picker(L10n.homeBarGesture, selection: gestureMode) {
                    ForEach(BottomGestureMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.menu)

                Toggle(L10n.autoHideHomeBar, isOn: $autoHideHome)
                    .onChange(of: autoHideHome) { _ in
                        BottomGestureController.shared.apply()
                    }
            } header: {
                Text(L10n.gestureSection)
            } footer: {
                Text(L10n.gestureFooter)
            }

            Section {
                VStack(alignment: .leading) {
                    HStack {
                        Text(L10n.width)
                        Spacer()
                        Text("\(Int(stripW)) pt")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $stripW, in: 8...48, step: 1)
                }

                VStack(alignment: .leading) {
                    HStack {
                        Text(L10n.height)
                        Spacer()
                        Text("\(Int(stripH)) pt")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $stripH, in: 56...180, step: 1)
                }

                VStack(alignment: .leading) {
                    HStack {
                        Text(L10n.opacity)
                        Spacer()
                        Text(String(format: "%.2f", stripAlpha))
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $stripAlpha, in: 0.2...1.8)
                }

                VStack(alignment: .leading) {
                    HStack {
                        Text(L10n.cornerRadius)
                        Spacer()
                        Text("\(Int(stripRadius)) pt")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $stripRadius, in: 0...24, step: 1)
                }

                Toggle(L10n.tintButtons, isOn: $tintButtons)
                    .onChange(of: tintButtons) { _ in
                        CardSwitcher.restyleWindowBars()
                    }
            } header: {
                Text(L10n.stripSection)
            }
        }
        .navigationTitle("LC Advanced Background")
    }
}
