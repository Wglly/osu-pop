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

            // The center bar is a desktop component, not a shell overlay:
            // it lives on the wallpaper layer and is naturally covered by
            // application windows without stealing input from them.
            MainMenu {
                id: mainMenu
                anchors.fill: parent
            }

            MenuTip { }
            DropCircle {
                anchors.fill: parent
                triggerX: mainMenu.logoX
                visible: Settings.dropCircle && Settings.centerBarEnabled && !UIState.overlay && !UIState.bottomDrawerOpen
                z: 120
            }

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

            property bool dockRevealed: false
            readonly property bool dockShouldShow: Settings.showDock
                && (Compositor.centerBarAvailable || dockRevealed)

            visible: Settings.showDock
            anchors { bottom: true; left: true; right: true }
            implicitHeight: 126
            color: "transparent"
            exclusiveZone: 0
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "osu-pop-dock"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            mask: Region {
                item: !Settings.showDock
                    ? null
                    : (bottomWindow.dockShouldShow ? dock.pill : dockHotZone)
            }

            Timer {
                id: dockHideTimer
                interval: 380
                repeat: false
                onTriggered: {
                    if (!dock.hovered)
                        bottomWindow.dockRevealed = false;
                }
            }

            Connections {
                target: dock
                function onHoveredChanged() {
                    if (dock.hovered) {
                        bottomWindow.dockRevealed = true;
                        dockHideTimer.stop();
                    } else {
                        dockHideTimer.restart();
                    }
                }
            }

            Dock {
                id: dock
                z: 2
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 18

                enabled: bottomWindow.dockShouldShow
                opacity: bottomWindow.dockShouldShow ? 1 : 0
                scale: bottomWindow.dockShouldShow ? 1 : 0.94
                transformOrigin: Item.BottomLeft
                transform: Translate {
                    y: bottomWindow.dockShouldShow ? 0 : 14
                    Behavior on y { Glide { profile: "FastSpatial" } }
                }
                Behavior on opacity { Glide { profile: "FastEffects" } }
                Behavior on scale { Glide { profile: "FastSpatial" } }
            }

            MouseArea {
                id: dockHotZone
                z: 1
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                width: Math.max(360, dock.pill.width + 48)
                height: 72
                visible: !bottomWindow.dockShouldShow
                enabled: visible
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: bottomWindow.dockRevealed = true
                onExited: dockHideTimer.restart()
            }
        }
    }

    // ------------------------------------------------------------------ bottom dashboard
    PanelWindow {
        id: bottomDrawerWindow
        visible: Settings.bottomDrawerEnabled
            && (Compositor.centerBarAvailable || UIState.bottomDrawerForced)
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

        mask: Region {
            x: 0
            y: ["quick", "wifi", "bluetooth", "calendar", "resources", "media", "weather", "notifications"].includes(UIState.overlay) ? Theme.barHeight : 0
            width: overlayWindow.width
            height: overlayWindow.height - y
        }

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
                onPressed: UIState.openLauncher(false)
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
                name: "osu-dashboard"
                description: "Toggle osu! pop dashboard"
                onPressed: UIState.toggleDashboardOverlay()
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
        function launcher(): void { UIState.openLauncher(false); }
        function toggleLauncher(): void { UIState.openLauncher(false); }
        function settings(): void { UIState.openOverlay("settings"); }
        function settingsTab(index: int): void {
            UIState.settingsSection = Math.max(0, Math.min(8, index));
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
        function dropCircle(): void { if (Settings.dropCircle && Settings.centerBarEnabled) UIState.toggleOverlay("drop") }
        function quick(): void { UIState.openOverlay("quick"); }
        function notifications(): void { Notifications.markRead(); UIState.openOverlay("notifications"); }
        function calendar(): void { UIState.openOverlay("calendar"); }
        function media(): void { UIState.openOverlay("media"); }
        function wifi(): void { UIState.openOverlay("wifi"); }
        function bluetooth(): void { UIState.openOverlay("bluetooth"); }
        function resources(): void { UIState.openOverlay("resources"); }
        function weather(): void { UIState.openOverlay("weather"); }
        function toggleKeepAwake(): void { KeepAwake.toggle(); }
        function dashboard(): void { UIState.openBottomDrawer(); }
        function toggleDashboard(): void { UIState.toggleBottomDrawer(); }
        function toggleDashboardOverlay(): void { UIState.toggleDashboardOverlay(); }
        function closeDashboard(): void { UIState.closeBottomDrawer(); }
        function dashboardTool(tool: string): void {
            if (!["terminal", "files", "wallpaper"].includes(tool)) return;
            UIState.bottomDrawerTool = tool;
            UIState.openBottomDrawer();
        }
        function exitConfirm(): void { UIState.openOverlay("exit"); }
        function power(): void { UIState.openOverlay("power"); }
        function closeOverlay(): void { UIState.closeOverlay(); }
        function wallpaper(): void { Settings.nextBackground(); }
        function volumeUp(): void { Audio.adjust(0.03); }
        function volumeDown(): void { Audio.adjust(-0.03); }
        function toggleMute(): void { Audio.toggleMute(); }
        function brightnessUp(): void { SystemStatus.adjustBrightness(0.05); }
        function brightnessDown(): void { SystemStatus.adjustBrightness(-0.05); }
    }
}
