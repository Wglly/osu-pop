import QtQuick
import "../core"

Item {
    id: root

    anchors.fill: parent

    readonly property bool open: UIState.bottomDrawerOpen
    readonly property string activeTool: UIState.bottomDrawerTool
    readonly property bool canShow: !Compositor.focusedWorkspaceHasWindows && Compositor.focusedWindow === null

    property alias handle: handle
    property alias modalCatcher: modalCatcher
    readonly property bool handleActive: handle.visible

    focus: open

    onOpenChanged: {
        if (open) {
            Qt.callLater(root.forceActiveFocus);
            Qt.callLater(root.focusActiveTool);
        }
    }

    Connections {
        target: Compositor
        function onFocusedWorkspaceHasWindowsChanged() {
            if (root.open && !root.canShow)
                UIState.closeBottomDrawer();
        }
        function onFocusedWindowChanged() {
            if (root.open && !root.canShow)
                UIState.closeBottomDrawer();
        }
    }

    Connections {
        target: Settings
        function onBottomDrawerEnabledChanged() {
            if (!Settings.bottomDrawerEnabled)
                UIState.closeBottomDrawer();
        }
    }

    function focusActiveTool() {
        if (activeTool === "terminal")
            Qt.callLater(terminalTool.focusInput);
    }

    Connections {
        target: UIState
        function onBottomDrawerToolChanged() {
            if (root.open)
                root.focusActiveTool();
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape && root.open) {
            UIState.closeBottomDrawer();
            event.accepted = true;
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.open
        onActivated: UIState.closeBottomDrawer()
    }

    // ---------------------------------------------------------------- collapsed handle
    Rectangle {
        id: handle
        visible: !root.open && UIState.overlay === "" && root.canShow
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 74
        width: 258
        height: 34
        radius: Theme.corner(17)
        color: handleMouse.containsMouse ? "#f0282030" : "#e61a1520"
        border.width: 1
        border.color: handleMouse.containsMouse ? "#66ff66aa" : "#30ffffff"
        Behavior on color { ColorAnimation { duration: 140 } }

        Row {
            anchors.centerIn: parent
            spacing: 7
            Symbol {
                anchors.verticalCenter: parent.verticalCenter
                name: "keyboard_arrow_up"
                size: 18
                color: Theme.pinkLight
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("展开仪表盘")
                color: Theme.textSoft
                font.family: Theme.fontDisplay
                font.pixelSize: 10
                font.weight: Font.Bold
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "DASHBOARD"
                color: Theme.textFaint
                font.family: Theme.fontDisplay
                font.pixelSize: 6
                font.letterSpacing: 0.8
            }
        }

        MouseArea {
            id: handleMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: UIState.openBottomDrawer()
        }
    }

    // ---------------------------------------------------------------- modal catcher
    Item {
        id: modalCatcher
        anchors.fill: parent
        visible: root.open
        z: 1

        MouseArea {
            anchors.fill: parent
            onClicked: UIState.closeBottomDrawer()
        }
    }

    // ---------------------------------------------------------------- drawer
    Item {
        id: reveal
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: root.open ? panel.height : 0
        clip: true
        z: 2
        Behavior on height { NumberAnimation { duration: Settings.bottomDrawerAnimationMs; easing.type: Easing.OutQuint } }

        Rectangle {
        id: panel
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Math.min(Math.max(620, Settings.bottomDrawerHeight), root.height - Theme.barHeight - 20)
        radius: Theme.corner(24)
        color: "#ff15101b"
        border.width: 1
        border.color: "#35ffffff"
        clip: true
        opacity: root.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 260; easing.type: Easing.OutQuad } }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#16ffffff" }
                GradientStop { position: 0.35; color: "#00ffffff" }
                GradientStop { position: 1.0; color: "#08000000" }
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: {}
        }

        InverseCorner {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            flipBottom: true
        }
        InverseCorner {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            flipRight: true
            flipBottom: true
        }

        // ------------------------------------------------------------ header
        Item {
            id: header
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 62

            Image {
                id: headerLogo
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 30
                source: Theme.logo
                fillMode: Image.PreserveAspectFit
            }

            Column {
                anchors.left: headerLogo.right
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0
                Text {
                    text: I18n.t("仪表盘")
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 21
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: "DASHBOARD  /  OSU! POP"
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 7
                    font.letterSpacing: 1.1
                }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                width: 52
                height: 4
                radius: Theme.corner(2)
                color: "#35ffffff"
            }

            BarButton {
                anchors.right: closeButton.left
                anchors.rightMargin: 40
                anchors.verticalCenter: parent.verticalCenter
                icon: "settings"
                tooltip: I18n.t("底部栏设置")
                buttonSize: 34
                iconSize: 18
                onClicked: {
                    UIState.settingsSection = 5;
                    UIState.openOverlay("settings");
                }
            }

            BarButton {
                anchors.right: closeButton.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                icon: MprisController.playing ? "pause" : "play_arrow"
                tooltip: MprisController.playing ? "暂停媒体" : "播放媒体"
                buttonSize: 34
                iconSize: 18
                onClicked: MprisController.toggle()
            }

            BarButton {
                id: closeButton
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                icon: "keyboard_arrow_down"
                tooltip: I18n.t("收起仪表盘")
                buttonSize: 36
                iconSize: 22
                onClicked: UIState.closeBottomDrawer()
            }
        }

        // ------------------------------------------------------------ tool tabs
        Row {
            id: toolTabs
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            height: 64
            spacing: 10

            Repeater {
                model: [
                    { "id": "files", "name": "文件管理器", "sub": "FILES", "icon": "folder_open", "desc": "浏览、打开与管理文件" },
                    { "id": "terminal", "name": "终端", "sub": "TERMINAL", "icon": "terminal", "desc": "直接执行 shell 命令" },
                    { "id": "wallpaper", "name": "壁纸管理器", "sub": "WALLPAPER", "icon": "wallpaper", "desc": "切换壁纸与自动轮播" }
                ]

                delegate: Rectangle {
                    id: toolTab
                    required property var modelData

                    width: (toolTabs.width - 20) / 3
                    height: 64
                    radius: Theme.corner(12)
                    color: root.activeTool === modelData.id ? "#24ff66aa" : (tabMouse.containsMouse ? "#12ffffff" : "#0bffffff")
                    border.width: root.activeTool === modelData.id ? 1 : 0
                    border.color: "#66ff66aa"
                    Behavior on color { ColorAnimation { duration: 150 } }

                    Symbol {
                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        name: toolTab.modelData.icon
                        size: 22
                        color: root.activeTool === toolTab.modelData.id ? Theme.pinkLight : Theme.textMuted
                    }
                    Column {
                        anchors.left: parent.left
                        anchors.leftMargin: 50
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1
                        Row {
                            spacing: 8
                            Text {
                                text: I18n.t(toolTab.modelData.name)
                                color: "#ffffffff"
                                font.family: Theme.fontDisplay
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: toolTab.modelData.sub
                                color: Theme.textFaint
                                font.family: Theme.fontDisplay
                                font.pixelSize: 6
                                font.letterSpacing: 0.8
                            }
                        }
                        Text {
                            text: I18n.t(toolTab.modelData.desc)
                            color: Theme.textFaint
                            font.family: Theme.fontBody
                            font.pixelSize: 8
                        }
                    }

                    MouseArea {
                        id: tabMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Sound.select();
                            UIState.bottomDrawerTool = toolTab.modelData.id;
                            root.focusActiveTool();
                        }
                    }
                }
            }
        }

        // ------------------------------------------------------------ tool stage
        Rectangle {
            id: stage
            anchors.top: toolTabs.bottom
            anchors.topMargin: 10
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            height: Math.max(210, panel.height - 62 - 64 - 10 - 240 - 22)
            radius: Theme.corner(14)
            color: "#0bffffff"
            border.width: 1
            border.color: "#20ffffff"

            FileManagerTool {
                id: fileTool
                anchors.fill: parent
                anchors.margins: 14
                visible: root.activeTool === "files"
            }
            TerminalTool {
                id: terminalTool
                anchors.fill: parent
                anchors.margins: 14
                visible: root.activeTool === "terminal"
            }
            WallpaperTool {
                id: wallpaperTool
                anchors.fill: parent
                anchors.margins: 14
                visible: root.activeTool === "wallpaper"
            }
        }

        // ------------------------------------------------------------ dashboard
        Dashboard {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            anchors.bottomMargin: 14
            height: 236
        }
    }
    }
}
