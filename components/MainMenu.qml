import QtQuick
import Quickshell
import "../core"

Item {
    id: root

    property bool active: Settings.centerBarEnabled

    anchors.fill: parent
    visible: active
    opacity: active ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 320 } }

    readonly property string state: UIState.menuState
    property alias rowItem: row
    property alias logoItem: osuLogoComponent
    property int hoveredSlot: -1

    function openMenuRow() {
        return state !== "initial";
    }

    onActiveChanged: {
        if (!active)
            hoveredSlot = -1;
    }
    onStateChanged: {
        if (state === "initial")
            hoveredSlot = -1;
    }

    function slotEnabled(index) {
        var enabled = [
            Settings.showCenterGame,
            Settings.showCenterFiles,
            Settings.showCenterTerminal,
            Settings.showCenterCollapse
        ];
        return enabled[index] === true;
    }

    function launchApp(name, fallback) {
        Sound.select();
        var entry = DesktopEntries.heuristicLookup(name);
        if (entry) {
            entry.execute();
            UIState.showToast(entry.name, "正在启动…", "rocket_launch");
        } else {
            Quickshell.execDetached([fallback]);
            UIState.showToast(name, "正在启动…", "rocket_launch");
        }
    }

    function activateSlot(index) {
        Sound.select(index === 0 ? "play" : "select");
        if (index === 0) {
            Game.launch();
        } else if (index === 1) {
            // Keep the desktop menu's actions inside the dashboard: the file
            // button opens the built-in file manager tool.
            UIState.menuState = "initial";
            UIState.bottomDrawerTool = "files";
            UIState.openBottomDrawer();
        } else if (index === 2) {
            // The terminal button opens the built-in terminal in the bottom
            // dashboard instead of spawning an external terminal window.
            UIState.menuState = "initial";
            UIState.bottomDrawerTool = "terminal";
            UIState.openBottomDrawer();
        } else if (index === 3) {
            Sound.back();
            UIState.menuState = "initial";
        }
    }

    function slotLabel(index) {
        return I18n.t(["游戏", "文件", "终端", "收起"][index] || "");
    }

    function slotIcon(index) {
        return ["sports_esports", "folder_open", "terminal", "keyboard_arrow_down"][index] || "apps";
    }

    function slotAccent(index) {
        return [Theme.purple, Theme.gold, Theme.lime, Theme.exitPink][index] || Theme.purple;
    }

    function slotHint(index) {
        return I18n.t(["启动 osu!lazer", "打开底部文件管理器", "打开底部终端面板", "收起中间栏，回到 osu! 标志"][index] || "");
    }

    WheelHandler {
        onWheel: event => {
            Audio.adjust(event.angleDelta.y > 0 ? 0.03 : -0.03);
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        z: -1
        onWheel: wheel => {
            Audio.adjust(wheel.angleDelta.y > 0 ? 0.03 : -0.03);
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        z: -2
        onClicked: {
            if (UIState.menuState !== "initial") {
                Sound.back();
                UIState.menuState = "initial";
            }
        }
    }

    Rectangle {
        id: strip
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 16
        width: parent.width
        height: Theme.menuStripHeight * Settings.centerBarScale
        color: Theme.inFalsus ? "#e6080d1a" : "#e638333d"
        Behavior on height { NumberAnimation { duration: 280; easing.type: Easing.OutQuint } }
        opacity: root.state === "initial" ? 0 : 1
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutQuint } }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#0bffffff" }
                GradientStop { position: 0.5; color: "#00ffffff" }
                GradientStop { position: 1.0; color: "#20000000" }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 1
            color: "#16ffffff"
        }
    }

    Row {
        id: row
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -24
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 16
        spacing: 0
        z: 5
        scale: Settings.centerBarScale
        transformOrigin: Item.Center
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }

        MenuButton {
            open: root.openMenuRow() && Settings.showCenterSettings
            expandedWidth: 200
            label: I18n.t("设置")
            mode: "settings"
            icon: "settings"
            accent: Theme.settingsGrey
            hint: "打开 shell 设置"
            shear: Theme.inFalsus ? 0 : Settings.centerBarShear
            onClicked: {
                Sound.select();
                UIState.settingsSection = 0;
                UIState.openOverlay("settings");
            }
        }

        Item {
            id: logoSlot
            width: Theme.logoSize
            height: Theme.menuStripHeight

            OsuLogo {
                id: osuLogoComponent
                visible: !Theme.inFalsus
                anchors.centerIn: parent
                logoSize: Theme.logoSize
                scale: UIState.menuState === "initial" ? 1.18 : 1.0
                Behavior on scale { NumberAnimation { duration: 620; easing.type: Easing.OutQuint } }
                onActivated: {
                    if (UIState.menuState === "initial")
                        UIState.menuState = "top";
                    else
                        UIState.menuState = "initial";
                }
            }
            InFalsusLogo {
                visible: Theme.inFalsus
                anchors.centerIn: parent
                logoSize: Theme.logoSize
                scale: UIState.menuState === "initial" ? 1.08 : 0.94
                Behavior on scale { NumberAnimation { duration: 620; easing.type: Easing.OutQuint } }
                onActivated: {
                    if (UIState.menuState === "initial")
                        UIState.menuState = "top";
                    else
                        UIState.menuState = "initial";
                }
            }
        }

        Repeater {
            model: 4
            delegate: MenuButton {
                required property int index
                open: root.openMenuRow() && root.slotEnabled(index)
                expandedWidth: Theme.buttonWidth
                shear: Theme.inFalsus ? 0 : Settings.centerBarShear
                iconScale: root.hoveredSlot === index
                    ? 1.30
                    : (root.hoveredSlot >= 0 ? 0.86 : -1)
                onHoveredChanged: {
                    if (hovered)
                        root.hoveredSlot = index;
                    else if (root.hoveredSlot === index)
                        root.hoveredSlot = -1;
                }
                label: root.slotLabel(index)
                icon: root.slotIcon(index)
                accent: root.slotAccent(index)
                mode: "normal"
                hint: root.slotHint(index)
                onClicked: root.activateSlot(index)
            }
        }
    }
}
