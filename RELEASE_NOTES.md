## 更新内容

LC高级后台：液态玻璃细条呼出 iOS 式卡片切换器，支持小窗、锁定清理与中英文界面。

自 v0.9.0 以来：

- **上滑呼出（实验）**：设置面板新增入口模式（实验），默认仅细条；开启「细条+上滑」后，全屏应用内底部上滑也可呼出卡片，二次上滑回桌面。开启后需重开应用生效。
- **关闭状态清理**：应用关闭后锁定、顶栏与层级状态统一清理，重开不再残留。

安装：推荐最新版 LiveContainer，将 dylib 放进 `Tweaks/UIAddOns` 文件夹并 Sign，不要开「注入到 LiveContainer 自身」开关；旧版稳定版（3.8.0 等，已被官方标记为过时）仍用模块根目录 + 注入开关。更新后重启一次 LiveContainer 即可，客体截图会自动同步，无需手动复制第二份。

## What's New

LC Advanced Background: a liquid-glass strip opens an iOS-style card switcher, with floating windows, lock-and-clear, and zh/en UI.

Since v0.9.0:

- **Swipe-up entry (experimental)**: new entry mode (experimental) in the settings panel, strip-only by default; with "Strip + Swipe" enabled, swiping up from the bottom in a full-screen app also opens the cards, and a second swipe goes Home. Reopen apps after enabling.
- **Close-state cleanup**: lock, window-bar and layering state are cleared uniformly when an app closes, so reopening starts clean.

Install: latest LiveContainer recommended — place the dylib in `Tweaks/UIAddOns` and Sign it, without the "Inject into LiveContainer itself" toggle; older stable builds (3.8.0 etc., marked outdated upstream) still use the Modules root plus the inject toggle. Restart LiveContainer once after updating — guest capture syncs automatically, no second copy to maintain.
