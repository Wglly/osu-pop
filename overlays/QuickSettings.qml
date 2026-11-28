import QtQuick
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    focus: true

    property var now: new Date()

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            UIState.closeOverlay();
            event.accepted = true;
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Rectangle {
        id: panel
        x: Math.max(14, Math.min(parent.width - width - 14,
              UIState.overlayAnchorX >= 0 ? UIState.overlayAnchorX - width / 2 : parent.width - width - 18))
        y: Theme.barHeight
        width: 390
        height: Math.min(640, profile.height + mainColumn.implicitHeight + 22)
        radius: Theme.corner(24)
        opacity: root.visible ? 1 : 0
        transform: Translate {
            y: root.visible ? 0 : -22
            Behavior on y { NumberAnimation { duration: 280; easing.type: Easing.OutQuint } }
        }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        color: Theme.panel
        border.width: 1
        border.color: "#2effffff"

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            z: -1
            onClicked: {}
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#12ffffff" }
                GradientStop { position: 0.45; color: "#00ffffff" }
                GradientStop { position: 1.0; color: "#08000000" }
            }
        }

        Item {
            id: profile
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 96

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.top: parent.top
                anchors.topMargin: 18
                width: 58
                height: 58
                radius: Theme.corner(29)
                color: "#ff2a2333"
                border.width: 2
                border.color: "#77ff66aa"
                Image {
                    anchors.fill: parent
                    anchors.margins: 2
                    source: Settings.avatarSource
                    fillMode: Image.PreserveAspectCrop
                    cache: false
                }
            }

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 92
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text {
                    text: Settings.userName
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 19
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: (SystemStatus.online ? "ONLINE" : "OFFLINE") + "  ·  " + Settings.userTag
                    color: "#88ff9ac8"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 7
                    font.letterSpacing: 1
                }
                Text {
                    text: Qt.formatDateTime(root.now, "HH:mm") + "  ·  " + Compositor.label
                    color: Theme.textFaint
                    font.family: Theme.fontBody
                    font.pixelSize: 9
                }
            }

            BarButton {
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.top: parent.top
                anchors.topMargin: 18
                icon: "close"
                tooltip: I18n.t("关闭")
                onClicked: UIState.closeOverlay()
            }
        }

        Column {
            id: mainColumn
            anchors.top: profile.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            spacing: 12

            Rectangle { width: parent.width; height: 1; color: "#1affffff" }

            Column {
                width: parent.width
                spacing: 6

                Row {
                    width: parent.width
                    Text {
                        text: I18n.t("音量")
                        color: Theme.textSoft
                        font.family: Theme.fontDisplay
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                    Item { width: parent.width - 220; height: 1 }
                    Text {
                        text: Audio.muted ? I18n.t("静音") : Math.round(Audio.volume * 100) + "%"
                        color: Theme.textMuted
                        font.family: Theme.fontDisplay
                        font.pixelSize: 10
                    }
                }
                OsuSlider {
                    width: parent.width
                    value: Audio.volume
                    onMoved: value => Audio.setVolume(value)
                }
            }

            Column {
                width: parent.width
                spacing: 6
                Row {
                    width: parent.width
                    Text {
                        text: I18n.t("屏幕亮度")
                        color: Theme.textSoft
                        font.family: Theme.fontDisplay
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                    Item { width: parent.width - 220; height: 1 }
                    Text {
                        text: Math.round(SystemStatus.brightness * 100) + "%"
                        color: Theme.textMuted
                        font.family: Theme.fontDisplay
                        font.pixelSize: 10
                    }
                }
                OsuSlider {
                    width: parent.width
                    value: SystemStatus.brightness
                    onMoved: value => SystemStatus.setBrightness(value)
                }
            }

            Row {
                width: parent.width
                spacing: 8

                Rectangle {
                    width: (parent.width - 16) / 2
                    height: 76
                    radius: Theme.corner(14)
                    color: "#14ffffff"
                    border.width: 1
                    border.color: "#1effffff"
                    Row {
                        anchors.centerIn: parent
                        spacing: 8
                        Symbol {
                            anchors.verticalCenter: parent.verticalCenter
                            name: SystemStatus.networkIcon
                            size: 21
                            color: SystemStatus.online ? Theme.pinkLight : Theme.textMuted
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            Text {
                                text: SystemStatus.online ? I18n.t("已连接") : I18n.t("离线")
                                color: "#ffffffff"
                                font.family: Theme.fontDisplay
                                font.pixelSize: 10
                                font.weight: Font.Bold
                            }
                            Text {
                                text: SystemStatus.networkName || "无网络"
                                color: Theme.textFaint
                                font.family: Theme.fontBody
                                font.pixelSize: 8
                                width: 90
                                elide: Text.ElideRight
                            }
                        }
                    }
                }

                Rectangle {
                    width: (parent.width - 16) / 2
                    height: 76
                    radius: Theme.corner(14)
                    color: "#14ffffff"
                    border.width: 1
                    border.color: "#1effffff"
                    Row {
                        anchors.centerIn: parent
                        spacing: 8
                        Symbol {
                            anchors.verticalCenter: parent.verticalCenter
                            name: SystemStatus.batteryIcon
                            size: 21
                            color: SystemStatus.batteryPercent < 15 ? Theme.exitPink : Theme.pinkLight
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            Text {
                                text: SystemStatus.hasBattery ? SystemStatus.batteryPercent + "%" : "AC"
                                color: "#ffffffff"
                                font.family: Theme.fontDisplay
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }
                            Text {
                                text: SystemStatus.charging ? "充电中" : "电池"
                                color: Theme.textFaint
                                font.family: Theme.fontBody
                                font.pixelSize: 8
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 72
                radius: Theme.corner(14)
                color: "#14ffffff"
                border.width: 1
                border.color: "#1effffff"

                Image {
                    id: mediaArt
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: 52
                    height: 52
                    source: MprisController.artUrl
                    fillMode: Image.PreserveAspectCrop
                }
                Column {
                    anchors.left: mediaArt.right
                    anchors.leftMargin: 10
                    anchors.right: mediaButtons.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Text {
                        width: parent.width
                        text: MprisController.hasPlayer ? MprisController.title : I18n.t("没有正在播放的音乐")
                        color: "#ffffffff"
                        font.family: Theme.fontDisplay
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        text: MprisController.hasPlayer ? MprisController.artist : "打开播放器查看"
                        color: Theme.textFaint
                        font.family: Theme.fontBody
                        font.pixelSize: 8
                        elide: Text.ElideRight
                    }
                }
                Row {
                    id: mediaButtons
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    BarButton { icon: "skip_previous"; buttonSize: 28; iconSize: 16; onClicked: MprisController.previous() }
                    BarButton { icon: MprisController.playing ? "pause" : "play_arrow"; buttonSize: 32; iconSize: 20; onClicked: MprisController.toggle() }
                    BarButton { icon: "skip_next"; buttonSize: 28; iconSize: 16; onClicked: MprisController.next() }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.NoButton
                    onClicked: UIState.openOverlay("media")
                }
            }

            Row {
                width: parent.width
                spacing: 8

                OsuButton {
                    text: I18n.t("启动器")
                    icon: "apps"
                    accent: Theme.purple
                    height: 38
                    horizontalPadding: 12
                    width: (parent.width - 8) / 2
                    onClicked: UIState.openLauncher(false)
                }
                OsuButton {
                    text: I18n.t("设置")
                    icon: "settings"
                    accent: Theme.settingsGrey
                    height: 38
                    horizontalPadding: 12
                    width: (parent.width - 8) / 2
                    onClicked: UIState.openOverlay("settings")
                }
            }

            Row {
                width: parent.width
                spacing: 8

                OsuButton {
                    text: I18n.t("通知")
                    icon: "notifications"
                    outlined: true
                    height: 38
                    horizontalPadding: 12
                    width: (parent.width - 8) / 2
                    onClicked: {
                        Notifications.markRead();
                        UIState.openOverlay("notifications");
                    }
                }
                OsuButton {
                    text: I18n.t("换壁纸")
                    icon: "wallpaper"
                    outlined: true
                    height: 38
                    horizontalPadding: 12
                    width: (parent.width - 8) / 2
                    onClicked: Settings.nextBackground()
                }
            }

            OsuButton {
                visible: Settings.powerQuickButton
                text: I18n.t("电源")
                icon: "power_settings_new"
                accent: Theme.exitPink
                textColor: "#ff1a1420"
                height: 38
                width: parent.width
                onClicked: UIState.openOverlay("power")
            }

            Row {
                width: parent.width
                spacing: 10

                ToggleSwitch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Settings.dnd
                    onToggled: value => Settings.dnd = value
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0
                    Text {
                        text: I18n.t("勿扰模式")
                        color: Theme.textSoft
                        font.family: Theme.fontDisplay
                        font.pixelSize: 10
                        font.weight: Font.Bold
                    }
                    Text {
                        text: I18n.t("暂停通知弹窗")
                        color: Theme.textFaint
                        font.family: Theme.fontBody
                        font.pixelSize: 8
                    }
                }
                Item { width: 10; height: 1 }
                ToggleSwitch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Settings.uiSounds
                    onToggled: value => Settings.uiSounds = value
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0
                    Text {
                        text: I18n.t("界面音效")
                        color: Theme.textSoft
                        font.family: Theme.fontDisplay
                        font.pixelSize: 10
                        font.weight: Font.Bold
                    }
                    Text {
                        text: I18n.t("osu! 按钮音")
                        color: Theme.textFaint
                        font.family: Theme.fontBody
                        font.pixelSize: 8
                    }
                }
            }
        }
    }
}
