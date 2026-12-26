# osu! pop

<p align="center">
  <img src="https://img.shields.io/badge/Quickshell-0.3.2-ff66aa?style=flat-square&logo=qt&logoColor=white" alt="Quickshell 0.3.2" />
  <img src="https://img.shields.io/badge/niri-ready-ff66aa?style=flat-square" alt="niri" />
  <img src="https://img.shields.io/badge/Hyprland-supported-6644cc?style=flat-square" alt="Hyprland" />
  <img src="https://img.shields.io/badge/Wayland-layer--shell-6644cc?style=flat-square" alt="Wayland" />
  <img src="https://img.shields.io/badge/QML-Qt%206-41cd52?style=flat-square&logo=qt&logoColor=white" alt="Qt 6" />
  <img src="https://img.shields.io/badge/License-MIT-eeaa00?style=flat-square" alt="MIT" />
  <img src="https://img.shields.io/badge/GitHub-Wglly%2Fosu--pop-181717?style=flat-square&logo=github" alt="GitHub" />
  <img src="https://img.shields.io/badge/Language-English%20%7C%20中文-ff66aa?style=flat-square" alt="English / 中文" />
</p>

<p align="center">
  <a href="README.md">简体中文</a> · <b>English</b>
</p>

A Wayland desktop shell inspired by the **osu!lazer main menu**, built with **Rust, Quickshell and Qt Quick**.
The osu! menu becomes a desktop: a centered osu! logo, angled colored buttons, a media-enabled bar, a Dock, and a bottom dashboard.

> Not an official osu! client. Not affiliated with ppy or the osu! team.

![Main menu](previews/showMenu.png)

## Features

- **osu!lazer-inspired menu**: centered logo, pulse/rays, angled buttons and a dark menu strip.
- **Desktop actions**: grey `Settings`, blue `Game`, gold `Files`, green `Terminal`, pink `Collapse`.
- **Center bar settings**: enable/disable, size, button angle and per-button toggles.
- **No window obstruction**: the menu only maps on an empty workspace; widgets hide when applications are focused.
- **Bottom dashboard**: a handle at the bottom reveals a large panel with an upward animation.
  - Built-in file manager, terminal and wallpaper manager
  - Dashboard cards for media, system, performance, user and Arch × osu news
  - Only shown on an empty workspace; auto-collapses when an app is focused
  - Settings → Bottom bar controls enable, height and animation duration
- **Top bar**: media (cover / music-icon style), clock, workspaces, system, Wi-Fi, Bluetooth, CPU/RAM, brightness, notifications and user.
- **Media panel height**: adjust the details panel from `300–480px` in Settings → Desktop; default `340px`, with the cover scaling to fit.
- **Media-aware lyrics**: reads the MPRIS player identity and media file URL, prefers a sidecar/same-name `.lrc`, then app-specific directories and title/artist matches, and finally LRCLIB with album and duration; the media panel shows the player and file name.
- **Music visualization** uses CAVA and MPRIS. During playback, the logo pulses with the bass and 64 rays follow 16 frequency bands. Settings → Center bar lets you adjust sensitivity or [show album art](previews/album.png). Pausing or losing the artwork restores the theme logo.
- **Cinematic Glider** supplies six motion curves and durations for movement and color effects.
- **Top-bar layout editor**: move each widget left/center/right and reorder it.
- **Anchored popovers**: volume/battery/user → quick settings; Wi-Fi → Wi-Fi panel; Bluetooth → Bluetooth panel; clock → calendar; media → player.
- **Flush notifications**: notification center slides in from the screen's top-right edge, square on the outside and rounded on the inside.
- **Wi-Fi panel**: radio toggle, scan, network list, saved/open networks and password input (`nmcli`).
- **Bluetooth panel**: adapter toggle, scan, paired/connected state, connect/disconnect (`bluetoothctl`).
- **Resource details**: CPU/RAM widget opens a dedicated panel with uptime and top processes.
- **Lyrics**: local `.lrc` first, then LRCLIB; current line in the top bar, player and dashboard.
- **Localization**: switch between 简体中文 and English in Settings → Appearance; menu, bar, settings, panels, notifications, dashboard and built-in tools follow.
- **Wallpaper transition**: switching wallpapers uses a 380 ms cross-fade that starts only after the incoming image is ready, avoiding flashes.
- **Global corner radius**: one slider scales every corner. Settings/notification panels keep rounded inner junctions where they meet the top bar, while the outer side touching the screen stays square; the bottom dashboard follows the same rule.
- **Weather**: current condition and temperature in the top bar, a weather panel, a dashboard card with a 3-day forecast, and `Settings → Desktop → Weather city` (`auto` uses network geolocation).
- **User avatar**: Settings → Desktop → User avatar accepts a local path, image URL or file picker, with reset; the top bar, quick settings and dashboard user card update together.
- **Media expansion**: opening the media panel keeps both the center bar and its spectrum rays visible; the panel height is adjustable and top-bar popovers shrink to their content.
- **Top-bar spectrum**: an optional live audio visualizer widget lives in the top bar.
- **Dock pinning**: use the `+` button to open the launcher in pin mode; hover an app and click `×` to remove it. Dock entries prefer real app icons and fall back to simplified symbols.
- **Overview window previews**: compositors with toplevel capture show window screenshots clipped to rounded corners with `ClippingRectangle`; environments such as niri without toplevel capture fall back to app-icon previews.
- **Rounded window previews**: overview window captures are clipped to rounded corners with `ClippingRectangle`; drag a preview onto another desktop card to move the window.
- **Desktop overview**: per-workspace window thumbnails in the dashboard; drag a thumbnail to any workspace card to move the window. The dashboard minimum height is `780px`. The overview can fill horizontally or stack vertically on the right; horizontal defaults to 5 desktops and vertical to 3, both adjustable in Settings → Bottom bar.
- **Bottom tools**: the center-bar Files and Terminal buttons open the dashboard file manager / built-in terminal instead of launching external apps.
- **Keep awake**: a coffee button in the top bar blocks idle/sleep via `systemd-inhibit`; toggle it anytime and move it with the top-bar layout editor.
- **Clickable workspaces**: workspace dots in the top bar switch workspaces on click, supporting both the new Hyprland Lua dispatcher and older dispatch commands.
- **Rounded top bar**: the top-bar background follows the global corner radius; its bottom corners are rounded while the screen-side top edge stays square.
- **Coordinated icon hover**: hovering a center-bar option enlarges its icon and shrinks the others, while the leftmost grey Settings icon keeps its size.
- **News in the dashboard**: Arch Linux / CachyOS / osu! digest; previous/next controls.
- **Application launcher**: search, icon grid, keyboard navigation and desktop entries.
- **Notifications & media**: NotificationServer, toasts, notification center, DND and MPRIS.
- **KWin, niri and Hyprland** use native Plasma Wayland protocols or compositor IPC sockets.
- **Power menu** can log out, suspend, reboot or shut down the system. Confirmation is enabled by default.

## Preview

| Bottom dashboard | File manager |
| --- | --- |
| ![Bottom dashboard](screenshots/dashboard.png) | ![File manager](screenshots/dashboard-files.png) |
| **Terminal** | **Wallpaper manager** |
| ![Terminal](screenshots/dashboard-terminal.png) | ![Wallpaper manager](screenshots/dashboard-wallpaper.png) |
| **Notifications** | **Resources** |
| ![Notifications](screenshots/notifications.png) | ![Resources](screenshots/resources.png) |
| **Media & lyrics** | **Wi-Fi** |
| ![Media & lyrics](screenshots/media.png) | ![Wi-Fi](screenshots/wifi.png) |
| **Bluetooth** | **Bottom bar settings** |
| ![Bluetooth](screenshots/bluetooth.png) | ![Bottom bar settings](screenshots/bottombar.png) |
| **Center bar** | **Top bar** |
| ![Center bar](screenshots/centerbar.png) | ![Top bar](screenshots/topbar.png) |
| **Quick settings** | **Volume OSD** |
| ![Quick settings](screenshots/quick.png) | ![Volume OSD](screenshots/osd.png) |
| **Launcher** | **Settings** |
| ![Launcher](screenshots/launcher.png) | ![Settings](screenshots/settings.png) |
| **Desktop overview** | **Vertical overview** |
| ![Desktop overview](screenshots/desktop-overview.png) | ![Vertical overview](screenshots/desktop-overview-vertical.png) |

| **English dashboard** | **English settings** |
| ![English dashboard](screenshots/dashboard-en.png) | ![English settings](screenshots/settings-en.png) |
| **Weather panel** | **Weather card** |
| ![Weather panel](screenshots/weather.png) | ![Weather card](screenshots/dashboard.png) |

## Run

Install Rust with Cargo (2024 edition), Quickshell 0.3.2, Qt 6 and PipeWire. For optional features install CAVA, `brightnessctl`, `nmcli`, `bluetoothctl`, `curl` and an MPRIS player. From the repository root, build and launch with the Rust entry point.

```bash
./install.sh
./osu-pop
```

The launcher supplies the backend path and animation preset to Quickshell. Use `./osu-pop ipc settings` and `./osu-pop stop` in another terminal. Use the absolute path to the executable in shortcuts if the checkout is outside your PATH.

Stop other Quickshell shells first to avoid duplicate notification servers, bars or Docks.

## Shortcuts and compositor integration

### niri

```kdl
binds {
    Mod+Q { close-window; }
    Mod+Space { spawn "osu-pop" "ipc" "toggleLauncher"; }
    Mod+Shift+S { spawn "osu-pop" "ipc" "settings"; }
    Mod+Shift+N { spawn "osu-pop" "ipc" "notifications"; }
    XF86AudioRaiseVolume { spawn "osu-pop" "ipc" "volumeUp"; }
    XF86AudioLowerVolume { spawn "osu-pop" "ipc" "volumeDown"; }
}
```

If `Mod+Q` was previously bound to `spawn "inir" "close-window"`, it will fail while osu-pop is running because the inir IPC is not available. Use the native `close-window;` action instead, which works regardless of the active shell.

### Hyprland

```conf
bind = SUPER, SPACE, global, quickshell:osu-launcher
bind = SUPER SHIFT, S, global, quickshell:osu-settings
bind = SUPER SHIFT, N, global, quickshell:osu-notifications
bind = SUPER, M, global, quickshell:osu-menu
bind = SUPER SHIFT, D, global, quickshell:osu-dashboard
```

IPC examples:

```conf
bind = SUPER, SPACE, exec, osu-pop ipc toggleLauncher
bind = SUPER, D, exec, osu-pop ipc toggleDashboardOverlay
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

Common options:

- `language`: `zh_CN` or `en_US`
- `backgroundIndex` / `backgroundRotation` / `backgroundDim`
- `cornerScale`: global corner radius (0 = square, 1 = default, 2 = double)
- `mediaStyle`: `cover` or `icon`
- `showDock` / `showNowPlaying` / `showTips`
- `topbarHeight`: top bar height
- `topbarScale`: top bar content scale
- `topbarDisabled`: comma-separated hidden top bar widget IDs
- `topbarLayout`: e.g. `logo:L,workspaces:L,window:L,clock:C,media:R,status:R,wifi:R,bluetooth:R,resources:R,brightness:R,weather:R,keepawake:R,bell:R,profile:R`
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

## Structure

```text
src/                       Rust launcher, compositor integration, search and system services
shell.qml                  Entry: layers, IPC, persistent windows
core/                      Theme, Settings, UIState, Compositor, Audio, MPRIS, Wifi/Bluetooth, I18n, NewsFeed…
components/                Logo, menu, top-bar widgets, Dock, Dashboard, BottomDrawer, tools, OSD, toasts…
overlays/                  Launcher, Settings, TopBarSettings, QuickSettings, WifiPanel, BluetoothPanel, ResourcesPanel…
assets/                    Logos, wallpapers, avatar, sounds, Nunito fonts
LICENSES/                  osu-resources and Nunito licenses
install.sh                 Builds ./osu-pop alongside shell.qml
```

## Credits & licenses

- Cinematic Glider preset from Caelestia. See [the included license](LICENSES/Caelestia-GPL-3.0.txt).

- Code: MIT (see `LICENSE`).
- Menu layout, colors and sounds inspired by **osu!lazer** (MIT).
- Wallpapers, logo and sounds from [ppy/osu-resources](https://github.com/ppy/osu-resources), **CC BY-NC 4.0** (see `LICENSES/osu-resources-LICENCE.md`). Non-commercial use only.
- Font **Nunito**, SIL Open Font License 1.1.
- Arch Linux logo belongs to the Arch Linux project.
- Thanks to Quickshell, osu!lazer, ppy/osu-resources, and the end-4 / illogical-impulse community.

## Known limitations

- The menu only shows on an empty workspace.
- No beatmap database / Song Select; Game launches the local osu!lazer.
- The built-in terminal is a command runner, not a PTY; use a real terminal for vim/htop.
- The audio visualizer uses `cava` to capture the default output spectrum.
- Wi-Fi uses `nmcli`, Bluetooth uses `bluetoothctl`, lyrics use LRCLIB/curl.
- The bottom dashboard is hidden while an application is focused.
- Weather uses `wttr.in` and requires network access; location data is approximate.
- `Mod+D` (niri) or `Super+D` (Hyprland) opens the bottom dashboard above applications; press again or Esc to close.
