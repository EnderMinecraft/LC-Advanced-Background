# LC Advanced Background — v0.9.11 (Build 37) Release Notes

**Comparison:** `HHYWYH/LC-Advanced-Background@f9152be` (`v0.8.5`) → `EnderMinecraft/LC-Advanced-Background@2fc05e0` (`v0.9.11`, build `37`, with conflict markers in `project.yml` and `RELEASE_NOTES.md` resolved)

**Diff summary (whitespace-ignored):** 16 files changed (`+3,530 / -233` lines) across 104 upstream commits (`f9152be..8e85b93`) and 18 fork commits ahead of `8e85b93` (including builds `30–37`).

---

## Highlights (Fork Customizations)

### iPadOS 26 Window Chrome

* **Left-aligned traffic lights (`TrafficLightsView`):** Replaced the previous icon + right-aligned circular buttons with a compact liquid-glass pill on the left containing red (Close), yellow (Minimize), and green (Maximize) dots.
* **Tap-to-enlarge interaction:** Tapping the capsule or any dot spring-animates it into enlarged `28pt` interactive buttons inside a `40pt` capsule, revealing crisp SF Symbols (`xmark`, `minus`, `arrow.up.left.and.arrow.down.right`) with light haptic feedback.
* **Auto-dismiss:** Collapses automatically when tapping anywhere outside the capsule (via a non-blocking window `UITapGestureRecognizer`) or after a `3.5s` inactivity timer.
* **Centered app title:** Displays the running app name centered in the navigation bar (`nav.titleView`) while preserving the official `titleMenuProvider` menu (including Picture in Picture) on tap.
* **Rounded floating window borders (`applyWindowBorder`):** Applies continuous `26pt` corner radius (`cornerCurve = .continuous`) with a subtle `0.75pt` white rim border on non-maximized windows; resets cleanly to `0` when maximized.

### LiveContainer UIAddOn Settings Page

* **Integrated into Add-Ons (`SettingsPage.swift` + `Bootstrap.m`):** Dynamically registers a native SwiftUI `Form` with `LCUITweakHelper.registerSettingsPage:` (host process only, safely skipped on older LiveContainer builds). Accessible at **Settings → Add-Ons → `LCAdvancedBackground.dylib`**.
* **Home Bar Gesture dropdown (`Picker` with `.pickerStyle(.menu)`):**
  * **Off (Default)** — passes straight through to upstream's `SwipeUpTest`.
  * **Double-Flick Only** — defers the bottom edge (`preferredScreenEdgesDeferringSystemGestures = .bottom` with `childForScreenEdgesDeferringSystemGestures` returning `nil`) so the first swipe wakes the Home indicator and the second goes Home.
  * **Double-Flick + Swipe-Up Switcher** — adds a bottom-edge transparent catcher window (`windowLevel = .alert`, `36pt` tall): **swipe up (release)** minimizes all windows, while **swipe up then hold (`0.24s`)** opens the card switcher.
* **Live drag animation:** Tracks upward drags 1:1 on the GPU compositor by scaling down `entry.view` (`1.0 → ~0.78` with rubber-banding), lifting it (`dy * 0.55`), and morphing corners continuously (`0 → ~38pt`). Canceling springs back; minimizing shrinks upward and fades out before calling `minimizeAllWindowsWithExcept:`.
* **Auto-Hide Home Indicator toggle:** Optional `prefersHomeIndicatorAutoHidden` support for full-screen multitask apps.
* **Edge Strip settings:** Mirrors the width, height, opacity, corner radius sliders and **Icon Tint** toggle bound to the same `StripKey` `UserDefaults` keys.

### CI & Build

* Updated `.github/workflows/build-dylib.yml` to run on `macos-26-intel` and download the prebuilt `xcodegen.zip` directly from GitHub Releases (avoids Homebrew building XcodeGen from source on Intel x86_64).

---

## Upstream & Fork Base Updates (`v0.8.5` → `v0.9.11`, Builds 2–37)

### Card Switcher & iOS Stack Style

* **Card stack & layout (Builds 35–37):** Added `CardStyle` enum, iOS-style stack ordering, lock indicator handling, and backdrop updates.
* **Hero transitions:** Added full-screen-to-card reverse hero animation on open and card-to-full-screen hero transition on switch, plus staggered card entrance.
* **Pull-down card lock:** Pull a card down to lock/protect it from **Clear All** (with spring-back velocity and rubber-banding).
* **Hit-testing & cleanup:** Added `CardScrollView` hit-testing for overlapping scaled cards, `CardSwitcher.forget(_:)` to clear per-app state on close, and `minimizedUUIDs` so only switcher-minimized apps pause background scenes.
* **Bottom bar:** Replaced the **Back** button with a **Settings** gear button tied directly to the settings panel (Builds 28–31).
* **Instant window bars:** Added `MaximizedObserver` KVO on `isMaximized`, `styleBarNow`, `barVerified` caching, KVC `navigationItem` lookup, diagonal cascade window slots (`slotFrame`), and edge snap on drag release (`snapToEdge`).

### Guest Swipe-Up Gesture & Edge Strip

* **Guest-side bottom swipe-up (`SwipeUpTest` + `GestureParams.swift`):** Window-level guest pan recognizer that forwards to the host via Darwin notification, holds/cancels guest touches to suppress bottom tab bar flashes, and provides tunable sensitivity/auto-calibration parameters.
* **Auto-hide edge strip (`FloatingOrb.swift`):** Auto-hides after an idle delay (default `3s`) while keeping an invisible enlarged touch target (`36×120`, smaller in landscape), hides during rotation, shows a rounded green preview frame while resizing, and adds snap-back + toast hints.

### Thumbnails, Compatibility & Docs

* **Sharper thumbnails (`Thumbnails.swift`):** Upgraded capture resolution (up to 1080px), added capture on resign-active, and moved switcher thumbnail reload earlier (`0.55s → 0.18s`).
* **`UIAddOns` support (`AdvancedBackground.swift` / `Bootstrap.m`):** Added compatibility checks before touching upstream internals, `UIAddOns` install guidance, and automatic mirroring to `Tweaks/global` for guest capture.
* **Documentation & assets:** Updated `README.md` (including link to the community iPadOS-style fork and `UIAddOns` install instructions) and added four demo GIFs (`docs/switcher.gif`, `docs/window.gif`, `docs/lock-clear.gif`, `docs/strip-settings.gif`).

---

## Fixes Included in This Export

* Resolved leftover merge conflict markers in `project.yml` (`MARKETING_VERSION: "0.9.11"`, `CURRENT_PROJECT_VERSION: "37"`) and `RELEASE_NOTES.md` that caused `xcodegen generate` to fail.