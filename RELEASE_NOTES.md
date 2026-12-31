## 更新内容

<<<<<<< HEAD
自 v0.8.5 以来的全部更新：

- **卡片截图高清化**：插件自动同步到客体加载位置，应用被打开过一次后卡片即为高清截图，不再模糊；离开前台时自动刷新截图。
- **切换器动画**：打开时当前全屏应用缩小进卡片、其余卡片错峰进入；点卡片放大回全屏；打开即是中间大、两侧小的聚焦形态，不再先等大再变化。
- **下拉锁定卡片**：卡片下拉可锁定，清理全部时保留被锁定的应用，锁图标有弹出反馈。
- **小窗避让**：新小窗按对角阶梯自动避开已有小窗，不再完全重叠。
- **最小化暂停**：最小化的视频应用自动暂停播放（后台播放/PiP 除外）。
- **小窗顶栏即时出现**：缩成小窗的瞬间补齐顶栏，不再延迟滑入；多个小窗时同样即时。
- **小窗不再刷新**：卡片切换到全屏应用后，小窗内容不再从底部刷新一遍。
- **放大动画与边缘吸附**：长按卡片小窗放大回全屏带平滑动画；拖动小窗到屏幕边缘松手自动吸附贴边。
- **启动兼容检查**：LiveContainer 内部接口变化时插件自动停用并记录日志，不再可能因找不到内部名称而崩溃。
- 设置面板底部仅显示版本号，诊断日志已注释关闭。
=======
LC高级后台：液态玻璃细条呼出 iOS 式卡片切换器，支持小窗、锁定清理与中英文界面。

自 v0.9.10 以来：

- **上滑呼出（实验）体验大幅改进**：触发更稳定，连续上滑不再失效；上滑不再误触客体应用底部导航栏，也不再触发其按下动画；底栏点按保持正常响应；开启上滑后，客体应用底部区域的点按响应会有约 0.12 秒的轻微延迟，属正常现象。如遇上滑手势问题，欢迎到 issue #5 评论反馈。
>>>>>>> 938fc3b791bca438a60098864b65e3ce7d86fc4b

安装：推荐最新版 LiveContainer，将 dylib 放进 `Tweaks/UIAddOns` 文件夹并 Sign，不要开「注入到 LiveContainer 自身」开关；旧版稳定版（3.8.0 等，已被官方标记为过时）仍用模块根目录 + 注入开关。更新后重启一次 LiveContainer 即可，客体截图会自动同步，无需手动复制第二份。

## What's New

<<<<<<< HEAD
Everything since v0.8.5:

- **Sharp card thumbnails**: the plugin mirrors itself where guests load it, so cards become high-resolution after an app has been opened once; thumbnails refresh automatically when an app leaves the foreground.
- **Switcher animations**: the front full-screen app shrinks into its card while other cards stagger in; tapping a card grows it back to full screen; the switcher opens already in the focused center-large form.
- **Pull-down card lock**: pull a card down to lock it; clear-all keeps locked apps, with a lock-icon pop as feedback.
- **Window avoidance**: new floating windows cascade diagonally instead of stacking exactly on existing ones.
- **Minimize pause**: minimized video apps pause automatically (except background-play/PiP).
- **Instant window bars**: bars appear the moment an app shrinks to a window, with no delayed slide-in, even with several windows open.
- **No floating refresh**: floating window content no longer refreshes bottom-up after switching to a full-screen app.
- **Maximize animation and edge snap**: smooth animation when long-pressing a windowed card back to full screen; drag a floating window near a screen edge and release to snap it against the edge.
- **Startup compatibility check**: if LiveContainer's internal interfaces change, the plugin disables itself and logs instead of risking a crash.
- Settings panel footer shows only the version; diagnostic logging is commented out.
=======
LC Advanced Background: a liquid-glass strip opens an iOS-style card switcher, with floating windows, lock-and-clear, and zh/en UI.

Since v0.9.10:

- **Swipe-up entry (experimental) greatly improved**: triggering is stable across repeated swipes; swiping up no longer triggers the guest app's bottom tab bar or its press animation; tab-bar taps stay responsive; with swipe-up enabled, taps in the guest app's bottom area respond with a slight ~0.12s delay, which is expected. Swipe-gesture feedback is welcome on issue #5.
>>>>>>> 938fc3b791bca438a60098864b65e3ce7d86fc4b

Install: latest LiveContainer recommended — place the dylib in `Tweaks/UIAddOns` and Sign it, without the "Inject into LiveContainer itself" toggle; older stable builds (3.8.0 etc., marked outdated upstream) still use the Modules root plus the inject toggle. Restart LiveContainer once after updating — guest capture syncs automatically, no second copy to maintain.
