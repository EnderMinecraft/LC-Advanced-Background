## 更新内容

LC高级后台：液态玻璃细条呼出 iOS 式卡片切换器，支持小窗、锁定清理与中英文界面。

自 v0.9.10 以来：

- **上滑呼出（实验）体验大幅改进**：触发更稳定，连续上滑不再失效；上滑不再误触客体应用底部导航栏，也不再触发其按下动画；底栏点按保持正常响应；开启上滑后，客体应用底部区域的点按响应会有约 0.12 秒的轻微延迟，属正常现象。如遇上滑手势问题，欢迎到 issue #5 评论反馈。

安装：推荐最新版 LiveContainer，将 dylib 放进 `Tweaks/UIAddOns` 文件夹并 Sign，不要开「注入到 LiveContainer 自身」开关；旧版稳定版（3.8.0 等，已被官方标记为过时）仍用模块根目录 + 注入开关。更新后重启一次 LiveContainer 即可，客体截图会自动同步，无需手动复制第二份。

## What's New

LC Advanced Background: a liquid-glass strip opens an iOS-style card switcher, with floating windows, lock-and-clear, and zh/en UI.

Since v0.9.10:

- **Swipe-up entry (experimental) greatly improved**: triggering is stable across repeated swipes; swiping up no longer triggers the guest app's bottom tab bar or its press animation; tab-bar taps stay responsive; with swipe-up enabled, taps in the guest app's bottom area respond with a slight ~0.12s delay, which is expected. Swipe-gesture feedback is welcome on issue #5.

Install: latest LiveContainer recommended — place the dylib in `Tweaks/UIAddOns` and Sign it, without the "Inject into LiveContainer itself" toggle; older stable builds (3.8.0 etc., marked outdated upstream) still use the Modules root plus the inject toggle. Restart LiveContainer once after updating — guest capture syncs automatically, no second copy to maintain.
