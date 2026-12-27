## 更新内容

- 修复锁屏后台启动（如 Refresh All）时 LiveContainer 崩溃：插件改为等界面层级就绪后再初始化。
- 小窗应用常驻顶层：切换到全屏应用时小窗继续浮在屏幕上，只有手动点最小化才真正最小化；多个小窗保持原有叠放顺序。
- 恢复官方画中画入口：点窗口标题栏左侧应用图标弹出官方标题菜单；从卡片切回画中画应用时会先停掉画中画。
- 全屏应用缩略图在小窗常驻时仍会正常更新。

## What's New

- Fixed a LiveContainer crash on locked/background launch (e.g. Refresh All): the plugin now waits for the UI hierarchy before initializing.
- Windowed apps stay on top: switching to a full-screen app keeps floating windows visible until you minimize them manually; multiple windows keep their stacking order.
- Restored the official Picture in Picture entry: tap the app icon in the window title bar for the official title menu; switching back to a PiP app stops PiP first.
- Full-screen thumbnails keep updating while floating windows are on top.
