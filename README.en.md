<h1 align="center">osu! pop</h1>
<p align="center"><b>A rhythm-inspired desktop shell for Wayland</b></p>
<p align="center">
  <img alt="Rust 2024" src="https://img.shields.io/badge/Rust-2024-ff6699?style=flat-square&amp;labelColor=302637">
  <img alt="Quickshell Qt 6" src="https://img.shields.io/badge/Quickshell-Qt%206-aa91ee?style=flat-square&amp;labelColor=302637">
  <img alt="Wayland KWin · niri · Hyprland" src="https://img.shields.io/badge/Wayland-KWin%20·%20niri%20·%20Hyprland-6888ff?style=flat-square&amp;labelColor=302637">
  <img alt="Motion Cinematic Glider" src="https://img.shields.io/badge/Motion-Cinematic%20Glider-ff6699?style=flat-square&amp;labelColor=302637">
  <img alt="Code MIT" src="https://img.shields.io/badge/Code-MIT-9981c7?style=flat-square&amp;labelColor=302637">
</p>
<p align="center"><a href="README.md">简体中文</a> · English · <a href="#tour">Tour</a> · <a href="#run">Install</a> · <a href="#keys">Shortcuts</a> · <a href="#center">Center gestures</a> · <a href="#music">Music</a> · <a href="#help">Help</a></p>

Click the logo on an empty workspace to open a game, file manager or terminal. While an app is in focus, control playback from the top bar or summon the dashboard above your windows. Rust handles desktop events, search and system metrics. Quickshell and Qt Quick render the shell.

![Main menu](previews/showMenu.png)

<a id="tour"></a>

## Desktop tour

| Quick settings | Appearance and motion |
| --- | --- |
| [![Quick settings](previews/quick.png)](previews/quick.png) | [![Appearance and motion](previews/settings.png)](previews/settings.png) |

| App launcher | Dashboard |
| --- | --- |
| [![App launcher](previews/launcher.png)](previews/launcher.png) | [![Dashboard](previews/dashboard.png)](previews/dashboard.png) |

[Collapsed menu](previews/initial.png) · [Top bar layout](previews/topbarSettings.png) · [Networks](previews/wifi.png) · [in-falsus](previews/english.png) · [Compact menu](previews/small.png) · [Compact settings](previews/small-settings.png) · [Compact dashboard](previews/compact.png)

| Area | How to use it |
| --- | --- |
| Top bar | Click your profile for Wi-Fi, Bluetooth, Do Not Disturb, sound effects, volume and brightness. Click another top bar control to switch panels directly. |
| Settings | Preview osu! and in-falsus side by side. The navigation rail collapses to icons on narrow screens. Use Space on a focused switch and arrow keys on a slider. |
| Dock | The left button opens search. Use + to pin apps and scroll the icon strip when it fills up. Running apps have dots and the focused app has a longer indicator. |
| Launcher | Search by name or keyword. Press Enter to open the selection and Esc to dismiss. The grid fits up to six columns. |
| Dashboard | Browse workspaces, files and wallpapers or run a command. Use `toggleDashboardOverlay` to bring the dashboard over an app. |

<a id="run"></a>

## Install and run

Use a Wayland session with layer-shell support, a Rust 2024 edition toolchain, Cargo, Qt 6 and Quickshell (`qs` on PATH, tested with 0.3.2). Run these commands from a desktop terminal.

```sh
git clone https://github.com/Wglly/osu-pop.git
cd osu-pop
./install.sh
./osu-pop
```

The installer builds the launcher beside `shell.qml`. Start through the Rust executable so the UI gets the backend path and motion preset. It stays in the foreground and leaves autostart and Plasma untouched. Use `./osu-pop stop` in another terminal in this checkout to stop its instance. To update a Git checkout, stop it first, run `git pull --ff-only` and `./install.sh`, then start it again.

| Optional feature | Requirements |
| --- | --- |
| Icons and text | Material Symbols Rounded, CJK fonts, Inter and JetBrainsMono Nerd Font |
| Volume, artwork and spectrum | PipeWire, an MPRIS player and CAVA |
| Networking, Bluetooth and backlight | NetworkManager with `nmcli`, `bluetoothctl`, `brightnessctl` |
| Online services, clipboard and files | `curl`, `wl-copy`, `gio`, `xdg-open` |
| Stay awake and launch a game | `systemd-inhibit`, `osu-lazer` or a custom game command |

<a id="keys"></a>

## Shortcuts and IPC

Run `./osu-pop ipc quick` from a second terminal. Other arguments follow the same pattern. See [shell.qml](shell.qml) for the full list.

| Area | Arguments after `ipc` |
| --- | --- |
| Menu and apps | `toggleMenu`, `toggleLauncher`, `closeOverlay` |
| Settings | `settings`, `topbarSettings`, `centerBarSettings`, `bottomBarSettings` |
| Panels | `quick`, `wifi`, `bluetooth`, `notifications`, `media`, `calendar`, `resources`, `weather` |
| Dashboard | `toggleDashboardOverlay`, `dashboardTool files`, `dashboardTool terminal`, `dashboardTool wallpaper` |
| Hardware | `volumeUp`, `volumeDown`, `toggleMute`, `brightnessUp`, `brightnessDown` |

Replace `/path/to/osu-pop/osu-pop` with the absolute path to the executable. In KDE, bind the same commands in System Settings → Shortcuts. Check for collisions before merging these examples.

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

## Menu actions

| Area | Action |
| --- | --- |
| Centered osu! logo | Expand / collapse the menu |
| Settings (grey, left) | Open the left settings panel |
| Game (blue) | Launch `osu-lazer` |
| Files (gold) | Open the file manager |
| Terminal (green) | Open a terminal |
| Collapse (pink, right) | Collapse the center bar |
| Right-click empty menu area | Return to the osu! logo |
| Desktop wheel | Adjust master volume and show the circular OSD |

The menu only appears when the current workspace has no windows. The top bar and Dock stay as shell chrome.

## Configuration

```text
~/.config/osu-pop-rust/config.json
```

The file lives under `$XDG_CONFIG_HOME/osu-pop-rust` when that variable is set. Saved layouts are preserved. Fresh profiles place media beside the window title and center the clock. Use Settings → Top bar to move or hide widgets.

Common options

- `language`: `zh_CN` or `en_US`
- `backgroundIndex` / `backgroundRotation` / `backgroundDim`
- `cornerScale`: global corner radius (0 = square, 1 = default, 2 = double)
- `mediaStyle`: `cover` or `icon`
- `showDock` / `showNowPlaying` / `showTips`
- `topbarHeight`: top bar height
- `topbarScale`: top bar content scale
- `topbarDisabled`: comma-separated hidden top bar widget IDs
- `topbarLayout`: e.g. `logo:L,workspaces:L,window:L,media:L,clock:C,status:R,wifi:R,bluetooth:R,resources:R,brightness:R,weather:R,keepawake:R,visualizer:R,bell:R,profile:R`
- `centerBarEnabled` / `centerBarScale` / `centerBarShear`
- `showCenterSettings` / `showCenterGame` / `showCenterFiles` / `showCenterTerminal` / `showCenterCollapse`
- `bottomDrawerEnabled` / `bottomDrawerHeight` / `bottomDrawerAnimationMs`
- `uiTheme`: `osu` or `in-falsus`
- `inFalsusBackgroundIndex`: independent in-falsus wallpaper index
- `wallpaperDir`: custom wallpaper folder
- `powerShowLock` / `powerShowLogout` / `powerShowSuspend` / `powerShowReboot` / `powerShowShutdown`: power menu action toggles
- `powerConfirm`: confirm before executing
- `powerQuickButton`: Quick Settings power button
- `statusBarRadius` / `bottomDrawerRadius` / `settingsPanelRadius` / `notificationRadius`: per-panel corner radii
- `userName` / `avatarPath` / `userTag`
- `weatherLocation`: weather city, default `auto`
- `gameCommand` (default `osu-lazer`)
- `dnd`

Lyrics are looked up in `~/.config/osu-pop/lyrics/*.lrc` first, then LRCLIB.

<a id="center"></a>

## Center gestures

Open `./osu-pop ipc centerBarSettings`. A short click still toggles the menu. Slider Launch and Drop Circle start enabled. The default music preset is Classic.

| Slider Launch | Vinyl Mode |
| --- | --- |
| ![Slide up](previews/slider.png) | ![Immersive](previews/vinyl.png) |
| **Drop Circle** | **Center settings** |
| ![Image drop](previews/drop.png) | ![Workflow editor](previews/english-controls.png) |

### Slider Launch

Hold the logo for 370 ms and release on a highlighted endpoint. Return to the hub or release outside the targets to cancel. Up, right, down and left start as Develop, Work, Media and Game.

Select a direction in settings to edit its label, icon, color, apps and workspace. Enter comma-separated desktop IDs or app names such as `com.microsoft.VSCode,Alacritty`. Use `@game` for the configured game and `@media` for the media panel. Window matching depends on reported application IDs. Unmatched apps may launch twice.

Workspace 0 means the current workspace. Other targets must exist. Launch waits for the switch and leaves existing windows in place. The optional Do Not Disturb action stays on until manually disabled.

### Vinyl Mode

Vinyl and Immersive enable cover art. You can turn artwork off separately or sample its colors for the ring and spectrum. Immersive shows the current lyric or track title. Reduced motion disables rotation and bounce.

- Double-click to play or pause. For seekable tracks, drag the ring clockwise from twelve o’clock and release to seek.
- Right-click or Shift-click two points at least one second apart to [loop a section](previews/loop.png). A third mark, a normal seek on the ring or a track change clears the loop.

### Drop Circle

Drag one local file, folder or short text selection to the desktop center. Release on an action, or drop in the hub and click a choice within 18 seconds. To reach the hub above another window, bind `/path/to/osu-pop/osu-pop ipc dropCircle` to a global shortcut and press it during a drag. Esc closes the overlay.

| Input | Actions |
| --- | --- |
| Images and folders | Set wallpaper or open a terminal in the folder |
| Audio and archives | Play, append to a local M3U8 playlist or choose an extraction destination with Ark |
| Text | Copy, save a note or explicitly search the web via DuckDuckGo |
| Installed .desktop entries | Pin to the Dock or add to the selected track using the registered application ID |
| Other files | Open with the default app, show size or copy the path |

Notes and playlists live under `$XDG_DATA_HOME/osu-pop/`, normally `~/.local/share/osu-pop/notes.txt` and `playlist.m3u8`. Wallpaper references the original file. Copy requires `wl-copy` and opening requires `xdg-open`. Terminal lookup tries xdg-terminal-exec, Konsole, Alacritty, Kitty and foot.

<a id="music"></a>

## Music on the center bar

Open Settings → Center bar or run `./osu-pop ipc centerBarSettings`.

- **Audio visualization** is enabled by default. When MPRIS reports playback and CAVA detects audio, bass lifts and scales the icon. Sixteen frequency bands drive 64 rays. They disappear on pause or after about 260 ms of silence. Reduced motion disables the bounce and rays.
- **Album art during playback** is opt-in (`centerAlbumArt`). Both themes restore their own icon on pause, stop, missing art or a failed image load. Artwork works independently of the spectrum.
- **Sensitivity** ranges from 50% to 250%. The spectrum follows the system mix, so other sounds can influence it while a player is active.

[Icon](previews/spectrum.png) · [Artwork](previews/album.png) · [Settings](previews/music-settings.png)

## Cinematic Glider

The [six curves](assets/cinematic.json) come from Caelestia revision `b404e7b`. Rebuild after editing the preset embedded in the Rust binary.

| Transition | Fast | Standard | Slow |
| --- | ---: | ---: | ---: |
| Move and scale | 420 ms | 620 ms | 820 ms |
| Fade and tint | 180 ms | 260 ms | 380 ms |

The dashboard has its own duration, initially 820 ms. Reduced motion sets transition times to zero. The dashboard hides the lowest cards below 770 logical pixels of drawer height or 1100 pixels of screen width.

<a id="help"></a>

## Troubleshooting

- **Two panels or missing notifications** — Check for another shell, Plasma panel or notification daemon competing for the same role.
- **Missing workspace information** — Run `./osu-pop check`. KWin, niri and Hyprland have dedicated integrations. Other compositors may have limited window control.
- **No rays** — Check player status in the media panel, the default output in CAVA and the reduced motion setting. The player must supply artwork for a cover to appear.
- **No weather data** — Check connectivity and city settings, then retry. Automatic location from wttr.in is approximate.
- **Interactive commands** — The dashboard runs individual Bash commands. Open a terminal emulator for interactive programs. Power actions affect the real session and request confirmation by default.

## Development

[main.rs](src/main.rs) exchanges newline-delimited JSON with [Backend.qml](core/Backend.qml). [plasma.rs](src/plasma.rs) tracks KWin windows and desktops. [desktop.rs](src/desktop.rs) reads niri and Hyprland events. [system.rs](src/system.rs) samples `/proc` every three seconds, [network.rs](src/network.rs) merges Wi-Fi entries and [search.rs](src/search.rs) ranks application matches.

```sh
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo build --release --locked
dbus-run-session -- bash tests/smoke.sh
dbus-run-session -- bash tests/music.sh
```

The headless tests use Sway, grim and Mesa. The smoke test uses wtype, sample network and Bluetooth devices, and a launcher fixture that writes a marker. The music test also needs Python, dbus-python and PyGObject. It supplies simulated MPRIS state and spectrum values without playing audio. Screenshots are saved in temporary directories.

`dbus-run-session -- bash tests/center.sh` · The gesture test uses a virtual pointer in isolated Sway, a GTK 3 drag source and a mock player. It also needs a C compiler, Wayland headers, wayland-scanner, wl-paste and wlr-virtual-pointer-unstable-v1.xml. Set WLR_POINTER_XML to override protocol lookup.

## Credits and licenses

Unofficial community project. Wallpapers, logos and sounds from [ppy/osu-resources](https://github.com/ppy/osu-resources) are for non-commercial use under [CC BY-NC 4.0](LICENSES/osu-resources-LICENCE.md). The Arch Linux logo belongs to the Arch Linux project. Thanks to Quickshell, ppy and the end-4 community.

- [osu! pop · MIT](LICENSE) · [osu!lazer · MIT](LICENSES/osu-lazer-MIT.txt)
- [Nunito · SIL Open Font License](LICENSES/Nunito-OFL.txt)
- [Caelestia · Cinematic Glider](assets/cinematic.json) · [GPL-3.0](LICENSES/Caelestia-GPL-3.0.txt)
