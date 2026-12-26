pragma ComponentBehavior: Bound
import QtQuick
import "../core"
import "../components"

FocusScope {
    id: root
    anchors.fill: parent
    focus: true

    PanelSurface {
        id: panel
        preferredWidth: 454
        height: Math.min(content.implicitHeight + 36, root.height - y - 12)

        Flickable {
            anchors.fill: parent
            anchors.margins: 18
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentHeight: content.implicitHeight
            interactive: contentHeight > height

            Column {
                id: content
                width: parent.width
                spacing: 12

                Item {
                    width: parent.width
                    height: 56
                    Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 46
                        height: width
                        source: Settings.avatarSource
                        fillMode: Image.PreserveAspectCrop
                    }
                    Column {
                        x: 58
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - x - 124
                        Text {
                            width: parent.width
                            text: Settings.userName
                            color: Theme.text
                            font.family: Theme.fontDisplay
                            font.pixelSize: 19
                            font.weight: Font.ExtraBold
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: Settings.userTag + "  ·  " + Compositor.label
                            color: Theme.pinkLight
                            font.family: Theme.fontDisplay
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }
                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4
                            Symbol { name: SystemStatus.batteryIcon; size: 19; color: Theme.textSoft }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: SystemStatus.hasBattery ? SystemStatus.batteryPercent + "%" : "AC"
                                color: Theme.textSoft
                                font.family: Theme.fontDisplay
                                font.pixelSize: 13
                                font.bold: true
                            }
                        }
                        BarButton { icon: "close"; onClicked: UIState.closeOverlay() }
                    }
                }

                Grid {
                    id: tiles
                    width: parent.width
                    columns: 2
                    spacing: 8
                    readonly property real tileWidth: (width - spacing) / 2
                    QuickTile {
                        width: tiles.tileWidth
                        icon: SystemStatus.networkIcon
                        label: SystemStatus.networkType === "wired" ? I18n.t("有线网络") : "Wi-Fi"
                        detail: SystemStatus.networkName || WifiService.summary
                        selected: SystemStatus.online
                        opensPanel: true
                        onTriggered: UIState.toggleOverlay("wifi")
                    }
                    QuickTile {
                        width: tiles.tileWidth
                        icon: BluetoothService.icon
                        label: I18n.t("蓝牙")
                        detail: BluetoothService.summary
                        selected: BluetoothService.powered
                        opensPanel: true
                        onTriggered: UIState.toggleOverlay("bluetooth")
                    }
                    QuickTile {
                        width: tiles.tileWidth
                        icon: Settings.dnd ? "notifications_off" : "notifications"
                        label: I18n.t("勿扰模式")
                        detail: I18n.t(selected ? "已开启" : "已关闭")
                        selected: Settings.dnd
                        onTriggered: Settings.dnd = !Settings.dnd
                    }
                    QuickTile {
                        width: tiles.tileWidth
                        icon: Settings.uiSounds ? "graphic_eq" : "volume_off"
                        label: I18n.t("界面音效")
                        detail: I18n.t(selected ? "已开启" : "已关闭")
                        selected: Settings.uiSounds
                        onTriggered: Settings.uiSounds = !Settings.uiSounds
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 108
                    color: Theme.panelFlat
                    radius: Theme.corner(22)
                    Column {
                        anchors.centerIn: parent
                        width: parent.width - 24
                        Repeater {
                            model: 2
                            delegate: Item {
                                id: control
                                required property int index
                                readonly property bool volume: index === 0
                                readonly property bool available: volume ? Audio.ready : SystemStatus.brightnessReady
                                height: 46
                                width: parent.width
                                BarButton {
                                    anchors.verticalCenter: parent.verticalCenter
                                    icon: control.volume ? (Audio.muted ? "volume_off" : "volume_up") : "brightness_6"
                                    active: control.volume && Audio.muted
                                    enabled: control.volume && control.available
                                    onClicked: Audio.toggleMute()
                                }
                                OsuSlider {
                                    id: level
                                    x: 48
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - x - 54
                                    from: control.volume ? 0 : 0.05
                                    value: control.available ? (control.volume ? Audio.volume : SystemStatus.brightness) : from
                                    enabledSlider: control.available
                                    accent: control.volume ? Theme.pink : Theme.gold
                                    onMoved: v => control.volume ? Audio.setVolume(v) : SystemStatus.setBrightness(v)
                                }
                                Text {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: control.available ? Math.round(level.value * 100) + "%" : "—"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 13
                                    font.bold: true
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 74
                    radius: Theme.corner(22)
                    color: Theme.panelFlat
                    Image {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        width: 44
                        height: width
                        source: MprisController.hasPlayer ? MprisController.artUrl : Theme.logo
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }
                    Column {
                        x: 70
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - x - 132
                        spacing: 3
                        Text {
                            width: parent.width
                            text: MprisController.title
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Theme.fontDisplay
                            font.pixelSize: 14
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: MprisController.hasPlayer ? MprisController.artist : I18n.t("点击打开播放器")
                            color: Theme.textMuted
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.rightMargin: 124
                        cursorShape: Qt.PointingHandCursor
                        onClicked: UIState.toggleOverlay("media")
                    }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        enabled: MprisController.hasPlayer
                        opacity: enabled ? 1 : 0.55
                        BarButton { icon: "skip_previous"; onClicked: MprisController.previous() }
                        BarButton { icon: MprisController.playing ? "pause" : "play_arrow"; active: true; onClicked: MprisController.toggle() }
                        BarButton { icon: "skip_next"; onClicked: MprisController.next() }
                    }
                }

                Row {
                    width: parent.width
                    spacing: 6
                    Repeater {
                        model: Settings.powerQuickButton ? 5 : 4
                        delegate: Rectangle {
                            id: action
                            required property int index
                            width: (content.width - parent.spacing * (Settings.powerQuickButton ? 4 : 3)) / (Settings.powerQuickButton ? 5 : 4)
                            height: 62
                            radius: Theme.corner(18)
                            color: click.containsMouse ? Theme.alpha(Theme.pink, 0.20) : Theme.alpha(Theme.text, 0.045)
                            Behavior on color { Tint {} }
                            Column {
                                anchors.centerIn: parent
                                spacing: 3
                                Symbol {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    size: 22
                                    name: ["apps", "settings", "notifications", "wallpaper", "power_settings_new"][action.index]
                                    color: action.index === 4 ? Theme.pinkLight : Theme.text
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: action.width - 6
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    text: I18n.t(["启动器", "设置", "通知", "壁纸", "电源"][action.index])
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    color: Theme.textSoft
                                }
                            }
                            MouseArea {
                                id: click
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Sound.select()
                                    if (action.index === 0) UIState.openLauncher(false)
                                    else if (action.index === 3) Settings.nextBackground()
                                    else UIState.openOverlay(["", "settings", "notifications", "", "power"][action.index])
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
