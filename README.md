# osu! pop · Rust + Quickshell

[English](README.en.md)

面向 CachyOS / Wayland 的桌面外壳。Rust 管理合成器、应用搜索和部分系统服务，Quickshell 与 Qt Quick 负责图层窗口、渲染、媒体、通知及其他界面交互。保留原项目的中英双语、第二主题、Dock、底部工具和 osu IPC 目标。

![展开主菜单](previews/showMenu.png)

[初始界面](previews/initial.png) · [设置](previews/settings.png) · [仪表盘](previews/dashboard.png) · [小屏主菜单](previews/small.png) · [小屏仪表盘](previews/compact.png)

## 启动

安装 Rust、Cargo 和 Quickshell 后，在 Wayland 桌面终端中执行。安装脚本在项目目录中编译并生成启动程序。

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

## 构建和验证

需要 Rust 2024 edition 工具链、Cargo、可用的 qs（本机 Quickshell 0.3.2）、Qt 6 和支持 layer-shell 的 Wayland 合成器。图标使用 Material Symbols Rounded，建议安装中文字体、Inter 和 JetBrainsMono Nerd Font。按需提供 PipeWire、CAVA、NetworkManager 的 nmcli、bluetoothctl、brightnessctl、curl、wl-copy、gio、xdg-open、systemd-inhibit 和 osu-lazer。

```sh
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo build --release --locked
./target/release/osu-pop
```

可直接使用构建产物。更新根目录程序时，先停止运行中的实例，再执行 `install -m755 target/release/osu-pop ./osu-pop`。另有隔离界面测试 `dbus-run-session -- bash tests/smoke.sh`，需要 Sway、grim、wtype。该测试在临时 HOME 中运行，输出目录随测试打印，测试应用只创建标记文件。无头环境缺少 PipeWire 和完整桌面门户，不测试实际音频、真实网络连接或电源操作。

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

## 归属

保留原项目 LICENSE 以及 LICENSES 里的字体、osu! 与资源许可。Caelestia 预设附带原项目的 GPL-3.0 许可文本。非 osu! 官方项目。截图来自本机隔离的 Sway 软件渲染测试，显示内容随系统服务和应用变化。
