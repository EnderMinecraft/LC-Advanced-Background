## 更新内容

- 启动时兼容检查：LiveContainer 内部接口变化时插件自动停用并记录日志，不再可能因找不到内部名称而崩溃。
- nightly 版用户请将 dylib 放进 `Tweaks/UIAddOns` 文件夹（已在最新 nightly 验证细条、卡片、缩略图正常）；稳定版安装方式不变。

## What's New

- Startup compatibility check: if LiveContainer's internal interfaces change, the plugin disables itself and logs instead of risking a crash.
- Nightly users: place the dylib in the `Tweaks/UIAddOns` folder (strip, cards and thumbnails verified on the latest nightly); stable install is unchanged.
