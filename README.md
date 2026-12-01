# osu! pop

<p align="center">
  <img src="https://img.shields.io/badge/Quickshell-0.3.2-ff66aa?style=flat-square&logo=qt&logoColor=white" alt="Quickshell 0.3.2" />
  <img src="https://img.shields.io/badge/niri-ready-ff66aa?style=flat-square" alt="niri" />
  <img src="https://img.shields.io/badge/Hyprland-supported-6644cc?style=flat-square" alt="Hyprland" />
  <img src="https://img.shields.io/badge/Wayland-layer--shell-6644cc?style=flat-square" alt="Wayland" />
  <img src="https://img.shields.io/badge/QML-Qt%206-41cd52?style=flat-square&logo=qt&logoColor=white" alt="Qt 6" />
  <img src="https://img.shields.io/badge/License-MIT-eeaa00?style=flat-square" alt="MIT" />
  <img src="https://img.shields.io/badge/GitHub-Wglly%2Fosu--pop-181717?style=flat-square&logo=github" alt="GitHub" />
  <img src="https://img.shields.io/badge/Language-中文%20%7C%20English-ff66aa?style=flat-square" alt="中文 / English" />
</p>

<p align="center">
  <b>简体中文</b> · <a href="README.en.md">English</a>
</p>

一个以 **osu!lazer 主菜单** 为原型、使用 **Quickshell / QML** 编写的 Wayland 桌面外壳。
它把 osu! 的主菜单布局直接变成桌面：中央是 osu! 标志，左右两侧是斜切色块按钮，顶部是带媒体控制的状态栏，底部是 Dock 与可展开的仪表盘。

> 非 osu! 官方客户端。与 ppy / osu! 团队无隶属关系。

![主菜单](screenshots/menu.png)

## 特点

- **主菜单复刻**：居中 osu! 标志、脉冲/放射线、左右斜切色块按钮和深色菜单横带。
- **桌面化主菜单**：左侧灰色按钮为 `设置`，蓝色按钮打开 `游戏`，另外两个为 `文件 / 终端`，最右侧按钮为 `收起`；所有按钮都是与状态栏平行的平行四边形。
- **不遮挡窗口**：主菜单只在当前工作区没有窗口时映射；打开应用后自动让位，滚轮和按键交还给应用。
- **osu! 风格交互**：悬停/点击音效、图标弹性缩放、标志回弹，桌面滚轮触发大号圆形音量 OSD。
- **媒体展开**：打开媒体详情时中间栏与中心频谱线保持可见；媒体面板高度可调，状态栏弹层按内容收紧空白。
- **状态栏频谱**：顶栏可选音频可视化组件，实时显示频谱柱。
- **Dock 固定应用**：Dock 右侧 `+` 打开启动器并点击应用固定；悬停应用右上角 `×` 移除。Dock 优先显示应用图标，缺失时回退到简化符号图标。
- **桌面概览窗口预览**：支持窗口捕获的合成器会显示实时窗口截图，并使用 `ClippingRectangle` 做真实圆角裁切；niri 等不支持窗口捕获的环境会回退为应用图标预览。
- **桌面概览窗口圆角**：底部仪表盘中的窗口预览使用 `ClippingRectangle` 进行真实圆角裁切，截图内容不会越过圆角；拖动预览到其他桌面卡片可移动窗口。
- **桌面概览**：底部仪表盘顶部按工作区展示窗口内容缩略图，拖动缩略图到任意工作区卡片即可移动窗口；底部栏最小高度为 `780px`。概览支持横向铺满或竖向固定在右侧；横向默认 5 个、竖向默认 3 个，均可在设置 → 底部栏调整。
- **底部工具入口**：中间栏「文件」和「终端」按钮直接打开底部仪表盘的文件管理器 / 内置终端，不再启动外部应用。
- **保持唤醒**：顶栏咖啡杯按钮通过 `systemd-inhibit` 阻止空闲/睡眠，可随时开关；可在设置 → 顶栏中调整位置。
- **工作区点击**：顶栏工作区圆点支持鼠标点击切换，兼容 Hyprland 新版 Lua dispatcher 与旧版指令。
- **顶栏**：媒体控制（专辑封面版 / 游戏音乐图标版）、时钟、工作区、系统状态、**Wi-Fi、蓝牙、CPU/内存、亮度**、通知和用户卡片。
- **独立网络面板**：Wi-Fi 与蓝牙各有自己的下拉面板，可开关无线电、扫描、查看网络/设备列表并连接。
- **媒体面板高度**：设置 → 桌面 → 媒体面板高度，可在 `300–480px` 之间自由调整，默认 `340px`，封面会自动缩放适配。
- **歌词媒体识别**：读取 MPRIS 播放软件身份与媒体文件 URL；优先匹配同目录/同名 `.lrc`、媒体软件子目录，再匹配标题/艺术家，最后使用带专辑与时长的 LRCLIB；媒体面板显示播放软件与文件名。
- **音频可视化**：中间栏的 osu! 标志随系统音频能量缩放、上下跳动，周围射线按频谱实时伸缩和摆动；可在设置 → 中间栏关闭并调整灵敏度（50%–250%）。
- **顶栏布局编辑**：设置 → 顶栏，可把每个组件移到左/中/右并调整顺序，立即生效并持久化。
- **桌面层中间栏**：中心 osu! 标志与主菜单运行在壁纸层，不再作为全屏 top-layer overlay；应用窗口覆盖/切回时不会丢失或阻挡窗口操作。
- **应用避让**：顶栏通过 layer-shell exclusive zone 预留高度，niri / Hyprland 下的平铺窗口会自动从顶栏下方开始。
- **中间栏编辑**：设置 → 中间栏，可调整中间栏大小、按钮斜边角度，以及总开关和五个按钮的独立开关。
- **底部仪表盘**：底部「展开仪表盘」栏以向上卷出的方式展开为大型面板，包含内置文件管理器、终端、壁纸管理器和仪表盘；只在没有窗口的桌面显示，不会盖在应用窗口上。设置 → 底部栏可调整开关、高度和动画时长。
- **歌词**：媒体组件支持本地 `.lrc` 与 LRCLIB 在线歌词，顶栏媒体、播放器详情和仪表盘媒体卡片都会显示当前歌词。
- **免开应用工具**：文件管理器支持浏览 / 打开 / 新建文件夹 / 移入回收站；终端可直接执行 shell 命令；壁纸管理器可直接切换壁纸和轮播。
- **仪表盘**：媒体卡片、系统信息、CPU / 内存实时占用、用户卡片和 Arch × osu 新闻卡片集中展示。
- **贴点击位置展开**：音量/电池/用户 → 快速设置；Wi-Fi → Wi-Fi 面板；蓝牙 → 蓝牙面板；时钟 → 日历；媒体 → 播放器，全部定位在点击组件下方。
- **通知贴边**：通知中心贴住屏幕右上边缘向内滑入，外侧直角、内侧圆角，外缘不留缝。
- **资源详情**：顶栏 CPU / 内存组件可单独展开资源面板，显示 CPU、内存、运行时间与 Top 进程。
- **独立组件圆角**：状态栏、底部展开栏、设置面板、通知栏可分别设置 0–40px 圆角，并继续受全局圆角系数影响；Arcaea 主题固定直角。
- **电源设置**：设置 → 系统 → 电源设置可配置锁定、注销、挂起、重启、关机；快速设置中的电源菜单默认需要二次确认。
- **Dock 自动显隐**：空桌面时 Dock 常驻；有窗口时移到左下角自动显示，离开后以淡入淡出和缩放/位移动画收起。
- **自定义壁纸目录**：设置 → 壁纸可填写任意目录，自动扫描其中的 PNG / JPG / WEBP / GIF / SVG 等图片并加入壁纸管理器；自定义壁纸与主题内置壁纸合并，支持滚动浏览。
- **界面主题**：设置 → 外观 → 界面主题可切换 `osu!` / `in-falsus`。in-falsus 使用独立的深色几何背景、六边形故障风格中心图标、霓虹配色和全套直角；osu! 主题保留原有圆角与粉色风格。
- **多语言**：设置 → 外观可在简体中文 / English 之间切换；菜单、顶栏、设置、通知、仪表盘和内置工具都会跟着切换。
- **壁纸切换过渡**：切换桌面壁纸时使用 1.35 秒交叉淡入淡出，等新图加载完成后再开始过渡，避免闪白。
- **全局圆角**：外观设置中的圆角系数会统一缩放所有卡片、面板、通知和仪表盘圆角；设置/通知与顶栏的交界处保留内圆角，与屏幕接触的外侧边保持平直；底部仪表盘同理。
- **天气**：顶栏显示当前天气图标与温度，点击展开天气面板；底部仪表盘有天气卡片与未来三天预报；设置 → 桌面 → 天气城市可修改城市（`auto` 使用网络定位）。
- **用户头像**：设置 → 桌面 → 用户头像，支持输入本地图片路径 / 图片 URL、文件选择器选图或恢复默认；顶栏头像、快速设置和仪表盘用户卡片同步更新。
- **顶栏圆角**：顶栏底角使用圆角，贴住屏幕的顶边保持平直。
- **图标悬停联动**：鼠标移到中间栏选项上时，当前图标放大、其他图标缩小，最左侧灰色设置图标保持原尺寸。
- **媒体面板收缩**：顶栏媒体组件和点击后的播放器详情面板都缩小了尺寸，减少遮挡。
- **侧边抽屉**：设置从左侧屏幕边缘滑入，通知中心从右侧边缘滑入；顶栏信息面板向下展开。
- **无暗化**：打开任何面板都不再降低屏幕亮度，背景保持原亮度。
- **左侧设置面板**：参考游戏设置界面的贴左全高布局，不再使用居中的模态框。
- **Arch × osu 新闻卡片**：新闻不再占据桌面底部，而是收进仪表盘；轮播 Arch Linux / CachyOS / osu! 摘要，非超链接形式。
- **应用启动器**：搜索、图标网格、方向键/回车操作、直接执行桌面条目。
- **通知与媒体**：内置 NotificationServer、Toast、通知中心、勿扰模式和 MPRIS 大播放器。
- **niri + Hyprland**：自动检测合成器：niri 使用 `niri msg`，Hyprland 使用 `hyprctl`。
- **无电源操作**：没有 logout / reboot / shutdown / suspend 代码；关闭/收起操作只影响外壳显示，不会结束会话。

## 预览

| 底部仪表盘 | 内置文件管理器 |
| --- | --- |
| ![底部仪表盘](screenshots/dashboard.png) | ![内置文件管理器](screenshots/dashboard-files.png) |
| **内置终端** | **壁纸管理器** |
| ![内置终端](screenshots/dashboard-terminal.png) | ![壁纸管理器](screenshots/dashboard-wallpaper.png) |
| **通知中心** | **资源详情** |
| ![通知中心](screenshots/notifications.png) | ![资源详情](screenshots/resources.png) |
| **媒体与歌词** | **Wi-Fi 面板** |
| ![媒体与歌词](screenshots/media.png) | ![Wi-Fi 面板](screenshots/wifi.png) |
| **蓝牙面板** | **中间栏设置** |
| ![蓝牙面板](screenshots/bluetooth.png) | ![中间栏设置](screenshots/centerbar.png) |
| **顶栏布局** | **底部栏设置** |
| ![顶栏布局](screenshots/topbar.png) | ![底部栏设置](screenshots/bottombar.png) |
| **音量 OSD** | **启动器** |
| ![音量 OSD](screenshots/osd.png) | ![启动器](screenshots/launcher.png) |
| **设置** | **初始状态** |
| ![设置](screenshots/settings.png) | ![初始状态](screenshots/initial.png) |
| **English UI** | **English settings** |
| ![English UI](screenshots/menu-en.png) | ![English settings](screenshots/settings-en.png) |
| **English dashboard** | **Dashboard news** |
| ![English dashboard](screenshots/dashboard-en.png) | ![Dashboard news](screenshots/dashboard.png) |
| **User avatar** | **Avatar settings** |
| ![User avatar](screenshots/avatar.png) | ![Avatar settings](screenshots/avatar-settings.png) |
| **in-falsus wallpapers** | **in-falsus theme** |
| ![in-falsus wallpapers](screenshots/theme-in-falsus-wallpapers.png) | ![in-falsus theme](screenshots/theme-in-falsus.png) |

| **in-falsus menu** | **osu! theme** |
| ![in-falsus menu](screenshots/theme-in-falsus-menu.png) | ![osu! theme](screenshots/theme-osu.png) |

| **osu! theme** | **Vertical overview** |
| ![osu! theme](screenshots/theme-osu.png) | ![Vertical overview](screenshots/desktop-overview-vertical.png) |

| **Desktop overview** | **Vertical overview** |
| ![Desktop overview](screenshots/desktop-overview.png) | ![Vertical overview](screenshots/desktop-overview-vertical.png) |

| **Desktop center bar** | **Media + lyrics identification** |
| ![Desktop center bar](screenshots/desktop-centerbar.png) | ![Media identification](screenshots/media-app-file.png) |

| **Weather panel** | **Weather card** |
| ![Weather panel](screenshots/weather.png) | ![Weather card](screenshots/dashboard.png) |
| **Audio visualizer** | **Media + lyrics identification** |
| ![Audio visualizer](screenshots/visualizer.png) | ![Media identification](screenshots/media-app-file.png) |

## 运行

需要 **Quickshell 0.3.2+**、Qt 6、PipeWire，以及可选的 `brightnessctl`、`nmcli`、`bluetoothctl`、`curl`、`playerctl`/MPRIS 播放器。

直接从源码目录运行：

```bash
qs -p /home/sennyou/DSH工作/osu-pop
```

或安装成 Quickshell 命名配置：

```bash
./install.sh
qs -c osu-pop
```

建议先停止其他 Quickshell 外壳，避免两个通知服务、顶栏或 Dock 重叠。

## 快捷键与合成器集成

### niri

在 `~/.config/niri/config.kdl` 中按需加入：

```kdl
binds {
    Mod+Q { close-window; }
    Mod+Space { spawn "qs" "ipc" "-c" "osu-pop" "call" "osu" "toggleLauncher"; }
    Mod+Shift+S { spawn "qs" "ipc" "-c" "osu-pop" "call" "osu" "settings"; }
    Mod+Shift+N { spawn "qs" "ipc" "-c" "osu-pop" "call" "osu" "notifications"; }
    XF86AudioRaiseVolume { spawn "qs" "ipc" "-c" "osu-pop" "call" "osu" "volumeUp"; }
    XF86AudioLowerVolume { spawn "qs" "ipc" "-c" "osu-pop" "call" "osu" "volumeDown"; }
}
```

如果使用源码目录而非 `install.sh`，把 `-c osu-pop` 改为 `-p /home/sennyou/DSH工作/osu-pop`。

`Mod+D`（niri）或 `Super+D`（Hyprland）可在任何窗口打开底部仪表盘；仪表盘会以强制浮层显示，再按一次或按 Esc 关闭。

如果 `Mod+Q` 原先写成 `spawn "inir" "close-window"`，在 osu-pop 运行时 inir 的 IPC 不存在，快捷键会失效。请改成原生的 `close-window;`，这样不依赖当前运行的是 inir 还是 osu-pop。

### Hyprland

外壳注册了五个 GlobalShortcut：

```conf
bind = SUPER, SPACE, global, quickshell:osu-launcher
bind = SUPER SHIFT, S, global, quickshell:osu-settings
bind = SUPER SHIFT, N, global, quickshell:osu-notifications
bind = SUPER, M, global, quickshell:osu-menu
bind = SUPER SHIFT, D, global, quickshell:osu-dashboard
```

此外可在配置里直接调用 IPC：

```conf
bind = SUPER, SPACE, exec, qs ipc -c osu-pop call osu toggleLauncher
bind = SUPER, D, exec, qs ipc -c osu-pop call osu toggleDashboardOverlay
bind = SUPER SHIFT, F, exec, qs ipc -c osu-pop call osu dashboardTool files
```

## 主菜单操作

| 区域 | 操作 |
| --- | --- |
| 中央 osu! 标志 | 展开 / 收起主菜单 |
| 设置（左侧灰） | 打开贴左设置面板 |
| 游戏（蓝/紫） | 启动本机 `osu-lazer` |
| 文件（金） | 打开文件管理器 |
| 终端（绿） | 打开终端 |
| 收起（粉，最右） | 收起中间栏，回到 osu! 标志 |
| 右键菜单空白处 | 返回 osu! 标志 |
| 桌面滚轮 | 调整主音量，显示黑色圆盘音量 OSD |

主菜单只在**当前工作区没有窗口**时显示；窗口打开后会自动让位。顶栏和 Dock 会继续浮在窗口上方，方便切换工作区和启动应用。顶栏媒体组件与主菜单分离，因此不会随菜单隐藏。

## 桌面组件

- **顶栏**：osu! 标志、工作区、当前窗口标题、时钟（可点开日历）、**媒体控制**、音量/电池、**Wi-Fi**、**蓝牙**、**CPU/内存占用**、**亮度**、通知、用户卡片。
- **Wi-Fi 面板**：无线电开关、扫描、网络列表、信号强度、已保存标记、连接与密码输入。
- **蓝牙面板**：适配器开关、扫描设备、已配对/已连接状态、连接/断开。
- **资源组件**：两个微型进度条分别显示 CPU 与内存占用，悬停可查看百分比。
- **Dock**：启动器、终端、文件、浏览器、编辑器、osu!lazer；显示当前正在运行的指示点。
- **媒体**：顶栏小组件显示封面/标题/播放状态，点击打开大播放器；不再占用右下角。
- **新闻**：仪表盘内的 `NEWS / LOCAL DIGEST` 卡片，轮播 Arch Linux、CachyOS 与 osu! 资讯，不绑定 URL、不表现为超链接。
- **通知**：右上角 Toast + 通知中心 + 勿扰模式。
- **底部仪表盘**：底部的「展开仪表盘」胶囊会向上卷出整块面板；上方是文件管理器 / 终端 / 壁纸管理器，下方是媒体、系统、性能、用户和新闻五张卡片。
- **新闻卡片**：使用共享的 `NewsFeed` 数据源，可在仪表盘内上一页 / 下一页切换。
- **内置文件管理器**：`Qt.labs.folderlistmodel` 目录浏览、路径跳转、打开文件、新建文件夹、移入回收站。
- **内置终端**：在面板内执行 shell 命令，维护当前工作目录，支持 `cd`、`clear` 和命令历史输出。
- **壁纸管理器**：四张本地壁纸缩略图、当前壁纸标记、自动轮播开关和下一张。

## 配置文件

配置保存在：

```text
~/.config/osu-pop/config.json
```

首次运行会自动创建。可调项包括：

- `backgroundIndex` / `backgroundRotation` / `backgroundDim`
- `language`：`zh_CN` 或 `en_US`
- `cornerScale`：全局圆角系数（0 直角，1 默认，2 双倍）
- `bottomDrawerEnabled` / `bottomDrawerHeight` / `bottomDrawerAnimationMs`：底部展开栏开关、高度与动画时长
- `triangles` / `reduceMotion` / `accentPulse`
- `uiSounds` / `uiSoundVolume` / `musicVolume`
- `showDock` / `showNowPlaying` / `showTips`
- `mediaStyle`：`cover`（专辑封面）或 `icon`（游戏工具栏音乐图标）
- `use24h` / `showSeconds`
- `uiTheme`：`osu` 或 `in-falsus`
- `inFalsusBackgroundIndex`：in-falsus 独立壁纸索引
- `wallpaperDir`：自定义壁纸目录
- `powerShowLock` / `powerShowLogout` / `powerShowSuspend` / `powerShowReboot` / `powerShowShutdown`：电源菜单动作开关
- `powerConfirm`：执行前确认
- `powerQuickButton`：快速设置电源按钮
- `statusBarRadius` / `bottomDrawerRadius` / `settingsPanelRadius` / `notificationRadius`：组件独立圆角
- `userName` / `avatarPath` / `userTag`
- `weatherLocation`：天气城市，默认 `auto`
- `gameCommand`（默认 `osu-lazer`）
- `dnd`
- `topbarHeight`：顶栏高度
- `topbarScale`：顶栏内容缩放
- `topbarDisabled`：隐藏的顶栏组件 ID 列表
- `topbarLayout`：顶栏组件位置，例如 `logo:L,workspaces:L,window:L,clock:C,media:R,status:R,wifi:R,bluetooth:R,resources:R,brightness:R,weather:R,keepawake:R,bell:R,profile:R`（`:L` / `:C` / `:R` 分别表示左/中/右）
- 底部仪表盘与工具没有额外必填配置；通过底部胶囊或 IPC `dashboard` 打开。
- 歌词会先查找 `~/.config/osu-pop/lyrics/*.lrc`，找不到时请求 LRCLIB；需要网络与 `curl`。
- `centerBarEnabled` / `centerBarScale` / `centerBarShear`：中间栏总开关、大小（0.75–1.25）和按钮角度（0–32°）
- `showCenterSettings` / `showCenterGame` / `showCenterFiles` / `showCenterTerminal` / `showCenterCollapse`：中间栏各按钮开关

## 开发结构

```text
shell.qml                  入口：图层、IPC、常驻窗口
core/                      Theme、Settings、UIState、Compositor、Audio、MPRIS、WifiService、BluetoothService、ResourcesService…
components/                Logo、菜单、顶栏组件（含 Wi-Fi/蓝牙/资源/亮度）、Dock、Dashboard、BottomDrawer、背景、OSD、Toast…
components/                 BottomDrawer、Dashboard、FileManagerTool、TerminalTool、WallpaperTool…
overlays/                  Launcher、Settings、TopBarSettings、QuickSettings、WifiPanel、BluetoothPanel、Notifications、Calendar、Media、Exit
assets/                    标志、壁纸、头像、音效、Nunito 字体
LICENSES/                  osu-resources 与 Nunito 的许可证
install.sh                 注册为 ~/.config/quickshell/osu-pop
```

## 素材与许可证

- 本项目代码：MIT（见 `LICENSE`）。
- 主菜单布局、按钮配色和音效参考 **osu!lazer**（MIT）。
- 壁纸、标志和按钮音效来自 [ppy/osu-resources](https://github.com/ppy/osu-resources)，采用 **CC BY-NC 4.0**（见 `LICENSES/osu-resources-LICENCE.md`）。仅限非商业使用。
- UI 字体 **Nunito**，SIL Open Font License 1.1（见 `LICENSES/Nunito-OFL.txt`）。
- Arch Linux 标志属于 Arch Linux 项目，仅用于资讯来源识别。
- 感谢 Quickshell、osu!lazer、ppy/osu-resources，以及 end-4 / illogical-impulse 社区对 Wayland 桌面外壳的启发。

## 已知限制

- 中间栏现在是桌面层组件：固定在壁纸上，应用窗口会自然覆盖它，不会抢占窗口输入；窗口关闭后无需重新映射即可重新可见。
- 没有实现 osu! 谱面数据库/Song Select；主菜单的 osu! 按钮直接启动本机 `osu-lazer`。
- 仪表盘新闻是**本地资讯摘要**，不是实时抓取；可在 `core/NewsFeed.qml` 的 `items` 中更新。
- MPRIS 音量取决于播放器是否支持 `volume`；不支持时使用外壳自己的音乐音量记忆。
- 状态栏弹出的快速设置/日历/播放器会尽量贴住点击位置，并在靠近屏幕边缘时自动夹紧，避免超出屏幕。
- 在 Quickshell 0.3.x + Qt 6.12 上可能出现 Qt 版本警告，这是发行版 Quickshell 构建版本与系统 Qt 小版本不一致导致的，不影响运行。
- 已在 **niri** 与 **Hyprland 0.57.2** 实测；Hyprland 通过 `hyprctl activewindow` 判定当前焦点，避免旧工作区的 `focusHistoryID` 导致空工作区中间栏被错误隐藏。
- 音频可视化依赖 `cava`（从系统默认输出采集频谱）。
- Wi-Fi 面板依赖 `nmcli`，蓝牙面板依赖 `bluetoothctl`；面板内已做空状态与失败提示。
- 内置终端是**命令执行器**而不是完整 PTY：它维护工作目录并执行单条命令，不适合运行全屏 TUI 程序（如 vim、htop）。需要完整终端时仍可从文件管理器或 Dock 启动系统终端。
- 歌词为尽力获取：本地 `.lrc` 优先；没有本地文件时请求 LRCLIB，离线或接口失败时显示暂无歌词。
- 底部仪表盘只会在当前工作区没有窗口时出现；打开应用后会自动收起并停止遮挡。
- 文件管理器的删除操作为 `gio trash`，只会移入回收站；新建文件夹使用固定名称，若已存在则直接复用。
- 底部仪表盘在打开应用后自动收起，不会盖住应用内容；顶栏与 Dock 仍会浮在窗口上方，这是桌面外壳的常驻部件。
