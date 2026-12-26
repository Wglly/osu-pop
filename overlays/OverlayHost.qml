import QtQuick
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    visible: UIState.overlay !== ""
    opacity: visible ? 1 : 0
    focus: visible
    Behavior on opacity { Glide { profile: "FastEffects" } }

    function focusOverlay() {
        if (UIState.overlay === "launcher") launcher.forceActiveFocus();
        else if (UIState.overlay === "settings") settings.forceActiveFocus();
        else if (UIState.overlay === "quick") quick.forceActiveFocus();
        else if (UIState.overlay === "notifications") notifications.forceActiveFocus();
        else if (UIState.overlay === "calendar") calendar.forceActiveFocus();
        else if (UIState.overlay === "media") media.forceActiveFocus();
        else if (UIState.overlay === "wifi") wifi.forceActiveFocus();
        else if (UIState.overlay === "resources") resources.forceActiveFocus();
        else if (UIState.overlay === "weather") weather.forceActiveFocus();
        else if (UIState.overlay === "bluetooth") bluetooth.forceActiveFocus();
        else if (UIState.overlay === "exit") exitConfirm.forceActiveFocus();
        else if (UIState.overlay === "power") powerMenu.forceActiveFocus();
    }

    Connections {
        target: UIState
        function onOverlayChanged() {
            if (UIState.overlay !== "")
                Qt.callLater(root.focusOverlay);
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: UIState.closeOverlay()
    }

    Shortcut {
        sequence: "Escape"
        onActivated: UIState.closeOverlay()
    }

    DropCircle { overlay: true; anchors.fill: parent; visible: UIState.overlay === "drop"; z: 10 }
    Launcher {
        id: launcher
        visible: UIState.overlay === "launcher"
        z: 10
    }
    SettingsPanel {
        id: settings
        visible: UIState.overlay === "settings"
        z: 10
    }
    QuickSettings {
        id: quick
        visible: UIState.overlay === "quick"
        z: 10
    }
    NotificationCenter {
        id: notifications
        visible: UIState.overlay === "notifications"
        z: 10
    }
    CalendarPanel {
        id: calendar
        visible: UIState.overlay === "calendar"
        z: 10
    }
    WifiPanel {
        id: wifi
        visible: UIState.overlay === "wifi"
        z: 10
    }
    ResourcesPanel {
        id: resources
        visible: UIState.overlay === "resources"
        z: 10
    }
    WeatherPanel {
        id: weather
        visible: UIState.overlay === "weather"
        z: 10
    }
    BluetoothPanel {
        id: bluetooth
        visible: UIState.overlay === "bluetooth"
        z: 10
    }
    MediaPanel {
        id: media
        visible: UIState.overlay === "media"
        z: 10
    }
    ExitConfirm {
        id: exitConfirm
        visible: UIState.overlay === "exit"
        z: 10
    }
    PowerMenu {
        id: powerMenu
        visible: UIState.overlay === "power"
        z: 10
    }
}
