<div align="center">

# LC高级后台

**LiveContainer 多任务的 iOS 式卡片后台**

[![Release](https://img.shields.io/github/v/release/HHYWYH/LC-Advanced-Background?style=flat-square)](https://github.com/HHYWYH/LC-Advanced-Background/releases)
[![Downloads](https://img.shields.io/github/downloads/HHYWYH/LC-Advanced-Background/total?style=flat-square)](https://github.com/HHYWYH/LC-Advanced-Background/releases)
[![Stars](https://img.shields.io/github/stars/HHYWYH/LC-Advanced-Background?style=flat-square)](https://github.com/HHYWYH/LC-Advanced-Background/stargazers)
![Platform](https://img.shields.io/badge/platform-iOS-lightgrey?style=flat-square)

[简体中文](#lc高级后台) | [English](#lc-advanced-background-english)

<img src="docs/image.gif" width="320" alt="演示">

</div>

## 功能

- 打开多任务应用时官方侧栏和顶栏不出现，应用直接全屏；屏幕边缘一条透明液态玻璃细条（可拖动换边、记位置）。
- 点细条打开 iOS 式卡片切换器：点卡片切换，上滑关闭，底部「收起 / 清理 / 返回」液态玻璃按钮，关闭无翻页动画。
- 长按卡片切换为可拖动、可缩放的小窗，小窗常驻顶层，手动最小化才收起；标题栏左侧图标弹出官方菜单（含画中画），右侧三个独立液态玻璃按钮，颜色可跟随应用图标。
- 长按细条调宽度、高度、透明度、圆角和形状预设；卡片缩略图为应用自身画面。
- 界面语言跟随系统（中文 / English）；不联网、不收集数据；已在 iOS 27.2.1–27.3.1 测试。

版本更新内容见 [Releases](https://github.com/HHYWYH/LC-Advanced-Background/releases)。

同作者的另一个插件：[源浏览器 LC Source Browser](https://github.com/HHYWYH/LC-Source-Browser)。

## 安装

1. 下载 Release 里的 `LCAdvancedBackground.dylib`；
2. LiveContainer「模块」页**根目录**导入，点 **Sign** 签名（不签名会报 `code signature invalid`）；
3. 开启开发者模式「注入到 LiveContainer 自身」，彻底重启 LiveContainer；
4. 建议开启多任务设置「默认以多任务模式启动」和「以最大化启动」。

只在主 LiveContainer 生效（LC2/LC3 是启动器，无模块页）；普通模式启动的应用不受影响。

## 救回

LC 打不开时：用「文件」App 进 `Documents/Tweaks` 删除或改名停用 dylib，并一并删除 App Group `LiveContainer/Tweaks` 里的副本，再打开 LC。

---

# LC Advanced Background (English)

## Features

- The official Dock and window bar never appear in multitask; apps open full-screen, with a transparent liquid-glass strip at the screen edge (draggable, position remembered).
- Tap the strip for an iOS-style card switcher: tap to switch, swipe up to close, Minimize / Clear / Back glass buttons, no page-flip on close.
- Long-press a card for a draggable, resizable floating window that stays on top until minimized manually; the title-bar icon opens the official menu (including Picture in Picture), and the three glass buttons can tint to the app icon.
- Long-press the strip to adjust width, height, opacity, corner radius and shape presets; card thumbnails show the app's own screen.
- UI language follows the system (Chinese / English); no network, no data collection; tested on iOS 27.2.1–27.3.1.

See [Releases](https://github.com/HHYWYH/LC-Advanced-Background/releases) for what's new in each version.

Also by the same author: [LC Source Browser](https://github.com/HHYWYH/LC-Source-Browser).

## Install

1. Download `LCAdvancedBackground.dylib` from the Release;
2. Import it into the **root** of LiveContainer's **Modules** page and tap **Sign** (without signing it fails with `code signature invalid`);
3. Enable **Inject into LiveContainer itself** in developer settings and fully restart LiveContainer;
4. Enabling "Launch in multitask mode" and "Launch maximized" is recommended.

Main LiveContainer only (LC2/LC3 are launcher-only); classic launches are unaffected.

## Rescue

If LiveContainer won't open: delete or rename the dylib in `Documents/Tweaks` via the Files app, delete the mirrored copy in the App Group's `LiveContainer/Tweaks` too, then reopen LC.
