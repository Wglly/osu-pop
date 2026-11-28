//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "core"
import "components"
import "overlays"

ShellRoot {
    id: shell

    Binding {
        target: Theme
        property: "cornerScale"
        value: Settings.cornerScale
    }

    Binding {
        target: I18n
        property: "language"
        value: Settings.language
    }

    FontLoader { source: "assets/fonts/Nunito-400.ttf" }
    FontLoader { source: "assets/fonts/Nunito-600.ttf" }
    FontLoader { source: "assets/fonts/Nunito-700.ttf" }
    FontLoader { source: "assets/fonts/Nunito-800.ttf" }

    readonly property var targetScreen: Quickshell.screens.find(s => s.name === Compositor.focusedMonitor) ?? Quickshell.screens[0] ?? null

    // ------------------------------------------------------------------ desktop
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: backgroundWindow
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true; bottom: true }
            color: "transparent"
            exclusiveZone: -1
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "osu-pop-desktop"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            OsuBackground { anchors.fill: parent }
            MenuTip { }

        }
    }

    // The menu lives on the top layer so it can receive pointer input even
    // though the wallpaper sits on the bottom layer. It is only mapped while
    // the focused workspace is empty, which keeps the desktop menu out of the
    // way of normal windows.
    PanelWindow {
        id: menuWindow
        visible: UIState.menuVisible && Settings.centerBarEnabled && !Compositor.focusedWorkspaceHasWindows && Compositor.focusedWindow === null
        screen: shell.targetScreen
        anchors { top: true; left: true; right: true; bottom: true }
        color: "transparent"
        exclusiveZone: -1
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "osu-pop-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        mask: Region {
            x: 0
            y: Theme.barHeight
            width: menuWindow.width
            height: Math.max(0, menuWindow.height - Theme.barHeight - 104)
        }

        MainMenu {
            id: mainMenu
            anchors.fill: parent
        }
    }

    // ------------------------------------------------------------------ top bar
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: barWindow
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: Theme.barHeight
            color: "transparent"
            // Reserve the bar height so tiled windows start below the bar on
            // both niri and Hyprland instead of being overlaid by it.
            exclusiveZone: Theme.barHeight
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "osu-pop-bar"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            TopBar { anchors.fill: parent }
        }
    }

    // ------------------------------------------------------------------ dock + now playing
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bottomWindow
            required property var modelData
            screen: modelData
            visible: Settings.showDock
            anchors { bottom: true; left: true; right: true }
            implicitHeight: 104
            color: "transparent"
            exclusiveZone: 0
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "osu-pop-dock"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            mask: Region { item: Settings.showDock ? dock.pill : null }

            Dock {
                id: dock
                visible: Settings.showDock
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 18
            }

        }
    }

    // ------------------------------------------------------------------ bottom dashboard
    PanelWindow {
        id: bottomDrawerWindow
        visible: Settings.bottomDrawerEnabled && !Compositor.focusedWorkspaceHasWindows && Compositor.focusedWindow === null
        screen: shell.targetScreen
        anchors { top: true; left: true; right: true; bottom: true }
        color: "transparent"
        exclusiveZone: -1
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "osu-pop-dashboard"
        WlrLayershell.keyboardFocus: UIState.bottomDrawerOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        focusable: UIState.bottomDrawerOpen

        mask: Region {
            item: UIState.bottomDrawerOpen
                ? bottomDrawer.modalCatcher
                : (bottomDrawer.handleActive ? bottomDrawer.handle : null)
        }

        BottomDrawer {
            id: bottomDrawer
            anchors.fill: parent
        }
    }

    // ------------------------------------------------------------------ modal overlay
    PanelWindow {
        id: overlayWindow
        visible: UIState.overlay !== ""
        screen: shell.targetScreen
        anchors { top: true; left: true; right: true; bottom: true }
        color: "transparent"
        exclusiveZone: -1
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "osu-pop-overlay"
        WlrLayershell.keyboardFocus: UIState.overlay !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        focusable: UIState.overlay !== ""

        OverlayHost { anchors.fill: parent }
    }

    // ------------------------------------------------------------------ volume / brightness OSD
    PanelWindow {
        id: osdWindow
        visible: UIState.osdVisible
        screen: shell.targetScreen
        anchors { top: true; left: true; right: true; bottom: true }
        color: "transparent"
        exclusiveZone: -1
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "osu-pop-osd"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region { }

        VolumeOsd { anchors.fill: parent }
    }

    // ------------------------------------------------------------------ notification toasts
    PanelWindow {
        id: toastWindow
        visible: Notifications.toasts.length > 0
        screen: shell.targetScreen
        anchors { top: true; left: true; right: true; bottom: true }
        color: "transparent"
        exclusiveZone: -1
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "osu-pop-toasts"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        mask: Region { item: toastStack }

        ToastStack {
            id: toastStack
            x: parent.width - width - 20
            y: Theme.barHeight + 12
            width: 392
        }
    }

    // ------------------------------------------------------------------ Hyprland global shortcuts
    Loader {
        active: Compositor.isHyprland
        sourceComponent: Component {
            GlobalShortcut {
                name: "osu-launcher"
                description: "Toggle osu! pop launcher"
                onPressed: UIState.openOverlay("launcher")
            }
        }
    }
    Loader {
        active: Compositor.isHyprland
        sourceComponent: Component {
            GlobalShortcut {
                name: "osu-menu"
                description: "Toggle osu! pop main menu"
                onPressed: UIState.toggleMainMenu()
            }
        }
    }
    Loader {
        active: Compositor.isHyprland
        sourceComponent: Component {
            GlobalShortcut {
                name: "osu-settings"
                description: "Open osu! pop settings"
                onPressed: UIState.openOverlay("settings")
            }
        }
    }
    Loader {
        active: Compositor.isHyprland
        sourceComponent: Component {
            GlobalShortcut {
                name: "osu-notifications"
                description: "Open osu! pop notifications"
                onPressed: UIState.openOverlay("notifications")
            }
        }
    }

    // ------------------------------------------------------------------ IPC for niri / scripts
    IpcHandler {
        target: "osu"

        function showMenu(): void { UIState.openMenu(false); UIState.menuState = "top"; }
        function hideMenu(): void { UIState.hideMenu(); }
        function initial(): void { UIState.openMenu(true); }
        function top(): void { UIState.openMenu(false); UIState.menuState = "top"; }
        function play(): void { UIState.openMenu(false); UIState.menuState = "top"; }
        function edit(): void { UIState.openMenu(false); UIState.menuState = "top"; }
        function toggleMenu(): void { UIState.toggleMainMenu(); }
        function launcher(): void { UIState.openOverlay("launcher"); }
        function toggleLauncher(): void { UIState.openOverlay("launcher"); }
        function settings(): void { UIState.openOverlay("settings"); }
        function settingsTab(index: int): void {
            UIState.settingsSection = index;
            UIState.overlay = "settings";
        }
        function appearanceSettings(): void {
            UIState.settingsSection = 0;
            UIState.overlay = "settings";
        }
        function centerBarSettings(): void {
            UIState.settingsSection = 4;
            UIState.overlay = "settings";
        }
        function bottomBarSettings(): void {
            UIState.settingsSection = 5;
            UIState.overlay = "settings";
        }
        function topbarSettings(): void {
            UIState.settingsSection = 6;
            UIState.overlay = "settings";
        }
        function quick(): void { UIState.openOverlay("quick"); }
        function notifications(): void { Notifications.markRead(); UIState.openOverlay("notifications"); }
        function calendar(): void { UIState.openOverlay("calendar"); }
        function media(): void { UIState.openOverlay("media"); }
        function wifi(): void { UIState.openOverlay("wifi"); }
        function bluetooth(): void { UIState.openOverlay("bluetooth"); }
        function resources(): void { UIState.openOverlay("resources"); }
        function weather(): void { UIState.openOverlay("weather"); }
        function dashboard(): void { UIState.openBottomDrawer(); }
        function toggleDashboard(): void { UIState.toggleBottomDrawer(); }
        function closeDashboard(): void { UIState.closeBottomDrawer(); }
        function dashboardTool(tool: string): void {
            UIState.bottomDrawerTool = tool;
            UIState.openBottomDrawer();
        }
        function exitConfirm(): void { UIState.openOverlay("exit"); }
        function closeOverlay(): void { UIState.closeOverlay(); }
        function wallpaper(): void { Settings.nextBackground(); }
        function volumeUp(): void { Audio.adjust(0.03); }
        function volumeDown(): void { Audio.adjust(-0.03); }
        function toggleMute(): void { Audio.toggleMute(); }
        function brightnessUp(): void { SystemStatus.adjustBrightness(0.05); }
        function brightnessDown(): void { SystemStatus.adjustBrightness(-0.05); }
    }
}
