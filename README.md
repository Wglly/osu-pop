<h1 align="center">osu! pop</h1>
<p align="center"><b>为 Wayland 桌面加一点节奏</b></p>
<p align="center">
  <img alt="Rust 2024" src="https://img.shields.io/badge/Rust-2024-ff6699?style=flat-square&amp;labelColor=302637">
  <img alt="Quickshell Qt 6" src="https://img.shields.io/badge/Quickshell-Qt%206-aa91ee?style=flat-square&amp;labelColor=302637">
  <img alt="Wayland KWin · niri · Hyprland" src="https://img.shields.io/badge/Wayland-KWin%20·%20niri%20·%20Hyprland-6888ff?style=flat-square&amp;labelColor=302637">
  <img alt="Motion Cinematic Glider" src="https://img.shields.io/badge/Motion-Cinematic%20Glider-ff6699?style=flat-square&amp;labelColor=302637">
  <img alt="Code MIT" src="https://img.shields.io/badge/Code-MIT-9981c7?style=flat-square&amp;labelColor=302637">
</p>
<p align="center">简体中文 · <a href="README.en.md">English</a> · <a href="#tour">界面导览</a> · <a href="#run">安装</a> · <a href="#keys">快捷键</a> · <a href="#center">中间栏</a> · <a href="#music">音乐</a> · <a href="#help">排查</a></p>

在空工作区点开中央标志，直接启动游戏、文件管理器或终端。回到应用里，顶栏负责控制播放和查看系统状态，底部仪表盘可以随时呼出。Rust 负责窗口事件、应用搜索和系统采样，Quickshell 与 Qt Quick 绘制界面。

![展开的主菜单](previews/showMenu.png)

<a id="tour"></a>

## 界面导览

| 快速设置 | 外观与动效 |
| --- | --- |
| [![快速设置](previews/quick.png)](previews/quick.png) | [![外观与动效](previews/settings.png)](previews/settings.png) |

| 应用启动器 | 底部仪表盘 |
| --- | --- |
| [![应用启动器](previews/launcher.png)](previews/launcher.png) | [![底部仪表盘](previews/dashboard.png)](previews/dashboard.png) |

[收起状态](previews/initial.png) · [顶栏布局](previews/topbarSettings.png) · [网络](previews/wifi.png) · [第二主题](previews/english.png) · [小屏菜单](previews/small.png) · [小屏设置](previews/small-settings.png) · [小屏仪表盘](previews/compact.png)

| 区域 | 操作 |
| --- | --- |
| 顶栏 | 点击头像打开快速设置，查看网络和蓝牙状态、切换勿扰或音效、调整音量和亮度。面板展开时可直接点击其他顶栏入口。 |
| 设置 | 在外观页预览 osu! 与 in-falsus 两套主题。窄屏下左侧导航收成图标，开关和滑块支持键盘操作。 |
| Dock | 点左端图标搜索应用，点右端加号选择固定项。圆点表示运行中，长条标出焦点。固定项超出宽度时在图标区滚动。 |
| 启动器 | 输入名称或关键词筛选，按 Enter 启动选中项，按 Esc 退出。网格按可用宽度调整列数。 |
| 仪表盘 | 从底部展开工作区、文件、命令和壁纸工具。应用占据屏幕时可用 `toggleDashboardOverlay` 临时覆盖。 |

<a id="run"></a>

## 安装与启动

需要支持 layer-shell 的 Wayland 会话、Rust 2024 edition 工具链、Cargo、Qt 6 和 Quickshell（本机测试版本 0.3.2）。确认 `qs` 在 PATH 中，再从桌面终端运行。

```sh
git clone https://github.com/Wglly/osu-pop.git
cd osu-pop
./install.sh
./osu-pop
```

程序在前台运行。在另一个终端进入同一目录，执行以下命令控制这个实例。停止只针对本目录的 shell.qml。

```sh
./osu-pop ipc launcher
./osu-pop ipc settings
./osu-pop ipc toggleDashboardOverlay
./osu-pop ipc toggleMenu
./osu-pop stop
```

请使用 Rust 入口启动。它负责传入后端路径与动效预设。程序不修改自启动、不退出 Plasma，也不会自动关闭其他外壳。与 Plasma 面板或旧版 osu-pop 同时运行时，顶栏、独占区域、通知服务或全局快捷键可能冲突。点击中央标志展开菜单，右键收起，Esc 关闭弹层。在 KWin 上可把上述 IPC 命令的可执行文件换成绝对路径，用作 KDE 自定义快捷键。

配置保存在 `$XDG_CONFIG_HOME/osu-pop-rust/config.json`，默认位于 `~/.config/osu-pop-rust/config.json`。首次启动采用新默认值，不覆盖旧版设置。原有本地歌词目录 `~/.config/osu-pop/lyrics` 仍可读取。天气模块沿用原版 wttr.in 自动定位，媒体组件保留在线歌词查询。内置终端按条执行 Bash 命令，不支持交互式全屏 TUI。电源菜单包含真实系统操作，默认需要确认。没有会话 ID 时禁用注销。

### 按需安装

| 用途 | 依赖 |
| --- | --- |
| 图标和文字 | Material Symbols Rounded、中文字体，建议安装 Inter 和 JetBrainsMono Nerd Font |
| 音量、封面和频谱 | PipeWire、支持 MPRIS 的播放器、CAVA |
| 网络、蓝牙和背光 | NetworkManager 的 `nmcli`、`bluetoothctl`、`brightnessctl` |
| 在线服务、剪贴板和文件 | `curl`、`wl-copy`、`gio`、`xdg-open` |
| 防休眠和游戏 | `systemd-inhibit`、`osu-lazer` 或自定义游戏命令 |

更新时先在原目录停止正在运行的实例，再执行 `git pull --ff-only` 和 `./install.sh`，最后运行 `./osu-pop`。已有的 `topbarLayout` 将保留。新布局默认把媒体放在窗口标题旁，时钟居中，可在「设置 → 顶栏」调整位置或隐藏组件。

<a id="keys"></a>

## 快捷键和 IPC

在第二个终端中执行 `./osu-pop ipc quick` 即可打开快速设置。下表列出可以接在 `ipc` 后的参数，完整列表见 [shell.qml](shell.qml)。

| 入口 | 参数 |
| --- | --- |
| 菜单与应用 | `toggleMenu`、`toggleLauncher`、`closeOverlay` |
| 设置页 | `settings`、`topbarSettings`、`centerBarSettings`、`bottomBarSettings` |
| 顶栏弹层 | `quick`、`wifi`、`bluetooth`、`notifications`、`media`、`calendar`、`resources`、`weather` |
| 底部工具 | `toggleDashboardOverlay`、`dashboardTool files`、`dashboardTool terminal`、`dashboardTool wallpaper` |
| 硬件控制 | `volumeUp`、`volumeDown`、`toggleMute`、`brightnessUp`、`brightnessDown` |

安装脚本只在项目目录生成程序。将下方的 `/path/to/osu-pop/osu-pop` 换成本机绝对路径。KDE 可在系统设置的快捷键页面直接绑定同一条命令。合并到已有配置时，请先检查按键冲突。

### niri

```kdl
binds {
    Mod+Space { spawn "/path/to/osu-pop/osu-pop" "ipc" "toggleLauncher"; }
    Mod+D { spawn "/path/to/osu-pop/osu-pop" "ipc" "toggleDashboardOverlay"; }
}
```

### Hyprland

```conf
bind = SUPER, SPACE, exec, /path/to/osu-pop/osu-pop ipc toggleLauncher
bind = SUPER, D, exec, /path/to/osu-pop/osu-pop ipc toggleDashboardOverlay
```

<a id="center"></a>

## 中间栏手势

用 `./osu-pop ipc centerBarSettings` 打开设置。升级后短按标志仍可展开或收起菜单。默认开启滑条和投递环，唱片效果需要选用「唱片」或「沉浸」。

| Slider Launch · 滑条启动 | Vinyl Mode · 唱片 |
| --- | --- |
| ![长按并向上滑动](previews/slider.png) | ![沉浸模式](previews/vinyl.png) |
| **Drop Circle · 文件投递** | **中间栏设置** |
| ![拖动图片](previews/drop.png) | ![四个方向的工作流设置](previews/controls.png) |

### Slider Launch

按住标志约 370 毫秒，沿滑条移到高亮目标后松手。回到圆心或在目标外松手即可取消。默认上、右、下、左分别对应开发、办公、影音和游戏。

在中间栏设置里点方向键，再修改名称、图标、颜色、应用列表和工作区编号。例如 `com.microsoft.VSCode,Alacritty` 会启动两个应用。支持已安装应用的桌面 ID 或名称，`@game` 使用游戏设置，`@media` 打开媒体面板。已有窗口按应用标识匹配，未能匹配的应用可能会重复启动。

工作区 0 表示当前工作区。其他编号必须已经存在，确认切换后才会启动应用。已有窗口保持在原工作区。勾选「开启勿扰」后，勿扰会持续到手动关闭。

### Vinyl Mode

选择「唱片」或「沉浸」会同时开启专辑封面。可单独关闭封面或启用封面取色。沉浸模式显示当前歌词，没有歌词时显示曲名。减少动态效果会停用旋转和跳动。

- 双击中心播放或暂停。曲目支持定位时，从十二点方向顺时针拖动外环，松手跳转。
- 在环上右击两次设置相隔至少一秒的 A、B 点，也可以用 Shift + 左击。第三次右击、普通拖动定位或换曲会清除循环。[查看循环区间](previews/loop.png)

### Drop Circle

将单个本地文件、文件夹或短文本拖到桌面中央，移至目标松手，或先放到圆心再点选。18 秒内未选择会自动关闭。窗口挡住桌面时，可把 `/path/to/osu-pop/osu-pop ipc dropCircle` 绑定到全局快捷键，拖动中按下即可呼出投递环。Esc 关闭覆盖层。

| 拖入内容 | 可选操作 |
| --- | --- |
| 图片、文件夹 | 设为壁纸，或在文件夹中启动终端 |
| 音频、压缩包 | 播放、追加到本地 M3U8 歌单，或用 Ark 选择解压位置 |
| 文本 | 复制、追加到便签、选择网页搜索后发送至 DuckDuckGo |
| 已安装应用的 .desktop 文件 | 固定至 Dock 或加入当前选中的轨道，只使用系统已注册的应用 ID |
| 普通文件 | 使用默认程序打开、查看大小、复制路径 |

便签和歌单位于 `$XDG_DATA_HOME/osu-pop/`，默认是 `~/.local/share/osu-pop/notes.txt` 和 `playlist.m3u8`。壁纸引用原文件。复制需要 `wl-copy`，打开文件需要 `xdg-open`，终端依次尝试 xdg-terminal-exec、Konsole、Alacritty、Kitty 和 foot。

<a id="music"></a>

## 中间栏音乐可视化

打开 `./osu-pop ipc centerBarSettings` 或进入设置 → 中间栏。

- **音频可视化** 默认开启。MPRIS 报告正在播放且 CAVA 检测到声音时，低频推动图标缩放和上移，16 个频段映射到 64 根射线。暂停时立即收起射线，连续静音约 260 毫秒后也会收起。开启「减少动态效果」可停用中间栏的跳动和射线。
- **播放时显示专辑封面** 默认关闭，对应配置项 `centerAlbumArt`。打开后，播放时显示圆形封面，暂停、停止、无封面或加载失败时恢复主题图标。关闭频谱不影响封面。两套主题都支持该设置。
- **可视化灵敏度** 范围为 50% 到 250%。频谱来自 CAVA 采集的系统混音，播放期间其他声音也会影响它。没有 MPRIS 播放状态时，系统提示音不会单独触发中间栏。播放器需要提供封面地址才能显示图片。

[原图标与射线](previews/spectrum.png) · [圆形封面与射线](previews/album.png) · [中间栏设置](previews/music-settings.png)

可通过 `dbus-run-session -- bash tests/music.sh` 在隔离的 Sway 环境生成对照截图。测试使用模拟 MPRIS 播放器、合成频谱数据和项目内的樱花壁纸作为示例封面，不播放声音。需要 Python、dbus-python、PyGObject、Sway、grim 及 Mesa。

## Rust 模块

- src/main.rs 提供启动、停止、诊断、IPC 与常驻服务。core/Backend.qml 使用进程标准输入输出交换逐行 JSON。
- src/plasma.rs 订阅 KWin 的 Plasma 窗口与虚拟桌面协议。最小化窗口不阻挡菜单。多桌面共享窗口优先归入当前桌面。
- src/desktop.rs 通过 niri 与 Hyprland 的 Unix 套接字读取事件，并整合工作区和窗口快照。空闲时每 10 秒校准一次。其他合成器可显示界面，工作区感知和窗口控制受限。
- src/system.rs 直接采样 /proc，按 3 秒间隔计算 CPU、内存和进程占用，处理壁纸枚举和无覆盖的目录创建。第一次采样没有上一个进程快照，进程 CPU 从第二次开始有参考价值。
- src/network.rs 合并网络状态与 Wi-Fi 列表，优先保留已连接接入点，支持名称中含冒号的网络。
- src/search.rs 在应用列表变更时建立索引，优先完整名称和前缀，再查名称片段、类别、关键词和命令。界面用请求序号丢弃过期结果。

## Cinematic Glider

六组贝塞尔参数来自本机 Caelestia 的 assets/animations/cinematic.json（b404e7b），保存在 assets/cinematic.json，构建时嵌入 Rust 程序。更改该文件后需要重新构建。core/Motion.qml、Glide.qml 和 Tint.qml 统一选择曲线。

| 用途 | 快速 | 默认 | 慢速 |
| --- | ---: | ---: | ---: |
| 位移与缩放 | 420 ms | 620 ms | 820 ms |
| 淡入与颜色 | 180 ms | 260 ms | 380 ms |

底部抽屉默认 820 ms，可在设置中单独调节。减少动态效果会将上述过渡时长归零。持续呼吸、背景漂移与旋转使用独立循环节奏。小屏幕优先显示工作区和工具区，当抽屉高度低于 770 或屏幕宽度低于 1100 逻辑像素时隐藏最下方信息卡片。

<a id="help"></a>

## 常见问题

- **顶栏出现两次**　检查 Plasma 面板和旧版外壳是否同时运行。`./osu-pop stop` 只停止当前项目的实例。
- **工作区没有窗口信息**　运行 `./osu-pop check` 查看会话信息。KWin、niri 和 Hyprland 有专用后端，其他合成器可能只显示界面。
- **播放时没有射线**　先检查媒体面板能否识别播放状态，再检查 CAVA 是否收到默认输出、是否开启了减少动态效果。封面和频谱可以独立工作。
- **天气没有读数**　检查网络与城市设置后点击重试。自动定位依赖 wttr.in，位置可能有偏差。

## 构建和验证

```sh
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo build --release --locked
./target/release/osu-pop
```

可直接使用构建产物。更新根目录程序时，先停止运行中的实例，再执行 `install -m755 target/release/osu-pop ./osu-pop`。另有隔离界面测试 `dbus-run-session -- bash tests/smoke.sh`，需要 Sway、grim、wtype。该测试在临时 HOME 中运行，输出目录随测试打印，测试应用只创建标记文件。无头环境缺少 PipeWire 和完整桌面门户，不测试实际音频、真实网络连接或电源操作。

`dbus-run-session -- bash tests/center.sh` · 交互测试使用隔离的 Sway、虚拟指针、GTK 3 拖放源和模拟播放器。另需 C 编译器、Wayland 开发文件、wayland-scanner、wl-paste 和 wlr-virtual-pointer-unstable-v1.xml，可用 WLR_POINTER_XML 指定协议文件。

## 致谢与许可

这是非官方社区项目。壁纸、标志和音效来自 [ppy/osu-resources](https://github.com/ppy/osu-resources)，适用 [CC BY-NC 4.0](LICENSES/osu-resources-LICENCE.md)，仅限非商业用途。Arch Linux 标志归原项目所有。感谢 Quickshell、ppy 与 end-4 社区。界面截图来自隔离 Sway 环境，网络和蓝牙设备使用示例数据。

- [osu! pop · MIT](LICENSE) · [osu!lazer · MIT](LICENSES/osu-lazer-MIT.txt)
- [Nunito · SIL Open Font License](LICENSES/Nunito-OFL.txt)
- [Caelestia · Cinematic Glider](assets/cinematic.json) · [GPL-3.0](LICENSES/Caelestia-GPL-3.0.txt)
