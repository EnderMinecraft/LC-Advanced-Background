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
    private var holdTimer: Timer?
    private weak var draggedView: UIView?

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

    private func cancelHoldTimer() {
        holdTimer?.invalidate()
        holdTimer = nil
    }

    private func frontFullScreenView() -> UIView? {
        func zOrder(_ view: UIView) -> Int {
            view.superview?.subviews.firstIndex(of: view) ?? -1
        }
        return RunningApps.shared.liveEntries()
            .compactMap { $0.view }
            .filter { !$0.isHidden && $0.alpha > 0.1 && CardSwitcher.isMaximized($0) }
            .max(by: { zOrder($0) < zOrder($1) })
    }

    private func applyDragVisual(translationY: CGFloat) {
        guard let view = draggedView else { return }
        let dy = min(0, translationY)
        let raw = abs(dy) / 260
        let progress = raw <= 1 ? raw : 1 + 0.18 * (1 - 1 / raw)
        let scale = max(0.72, 1.0 - progress * 0.22)
        let liftY = dy * 0.55

        view.layer.cornerCurve = .continuous
        view.layer.cornerRadius = min(40, progress * 38)
        view.clipsToBounds = progress > 0.005
        view.transform = CGAffineTransform(translationX: 0, y: liftY)
            .scaledBy(x: scale, y: scale)
    }

    private func resetDraggedView(animated: Bool) {
        guard let view = draggedView else { return }
        draggedView = nil
        let restore = {
            view.transform = .identity
            view.alpha = 1
            CardSwitcher.applyWindowBorder(
                view, rounded: !CardSwitcher.isMaximized(view))
        }
        if animated {
            UIView.animate(
                withDuration: 0.30,
                delay: 0,
                usingSpringWithDamping: 0.85,
                initialSpringVelocity: 0,
                options: [.allowUserInteraction, .beginFromCurrentState],
                animations: restore
            )
        } else {
            UIView.performWithoutAnimation(restore)
        }
    }

    private func triggerSwitcher() {
        guard !didTriggerForPan, let manager = self.manager else { return }
        didTriggerForPan = true
        cancelHoldTimer()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        catcherWindow?.isHidden = true
        CardSwitcher.shared.show(manager: manager)
        // Reset the shrunken host view once the switcher covers it.
        let viewToReset = draggedView
        draggedView = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            guard let view = viewToReset else { return }
            UIView.performWithoutAnimation {
                view.transform = .identity
                view.alpha = 1
                CardSwitcher.applyWindowBorder(
                    view, rounded: !CardSwitcher.isMaximized(view))
            }
        }
    }

    private func triggerMinimizeAll() {
        guard !didTriggerForPan, let manager = self.manager else { return }
        didTriggerForPan = true
        cancelHoldTimer()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        catcherWindow?.isHidden = true

        let finishMinimize = {
            let selector = NSSelectorFromString("minimizeAllWindowsWithExcept:")
            if manager.responds(to: selector) {
                UIView.performWithoutAnimation {
                    _ = manager.perform(selector, with: nil)
                }
            }
            for entry in RunningApps.shared.liveEntries() {
                guard let view = entry.view else { continue }
                view.layer.removeAllAnimations()
                view.transform = .identity
                view.alpha = 1
                CardSwitcher.applyWindowBorder(
                    view, rounded: !CardSwitcher.isMaximized(view))
                view.isHidden = true
            }
            self.draggedView = nil
        }

        if let view = draggedView {
            UIView.animate(
                withDuration: 0.22,
                delay: 0,
                options: [.curveEaseIn, .beginFromCurrentState],
                animations: {
                    view.layer.cornerCurve = .continuous
                    view.layer.cornerRadius = 42
                    view.clipsToBounds = true
                    view.transform = CGAffineTransform(
                        translationX: 0, y: -140
                    ).scaledBy(x: 0.52, y: 0.52)
                    view.alpha = 0
                },
                completion: { _ in
                    finishMinimize()
                }
            )
        } else {
            finishMinimize()
        }
    }

    @objc private func handleBottomPan(_ gesture: UIPanGestureRecognizer) {
        let swipeThreshold: CGFloat = -28
        let flickVelocity: CGFloat = -280
        let stillSpeed: CGFloat = 140
        let holdDelay: TimeInterval = 0.24

        switch gesture.state {
        case .began:
            didTriggerForPan = false
            cancelHoldTimer()
            draggedView = frontFullScreenView()
        case .changed:
            guard !didTriggerForPan else { return }
            let translation = gesture.translation(in: nil)
            let velocity = gesture.velocity(in: nil)
            applyDragVisual(translationY: translation.y)
            if translation.y < swipeThreshold {
                if abs(velocity.y) < stillSpeed {
                    if holdTimer == nil {
                        holdTimer = Timer.scheduledTimer(
                            withTimeInterval: holdDelay,
                            repeats: false
                        ) { [weak self] _ in
                            self?.triggerSwitcher()
                        }
                    }
                } else {
                    cancelHoldTimer()
                }
            } else {
                cancelHoldTimer()
            }
        case .ended:
            cancelHoldTimer()
            if !didTriggerForPan {
                let translation = gesture.translation(in: nil)
                let velocity = gesture.velocity(in: nil)
                if translation.y < swipeThreshold || velocity.y < flickVelocity {
                    triggerMinimizeAll()
                } else {
                    resetDraggedView(animated: true)
                }
            }
            didTriggerForPan = false
        case .cancelled, .failed:
            cancelHoldTimer()
            if !didTriggerForPan {
                resetDraggedView(animated: true)
            }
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
