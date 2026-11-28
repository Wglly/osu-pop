import QtQuick
import Quickshell
import "../core"

Item {
    id: root

    property var now: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Row {
        anchors.fill: parent
        spacing: 10

        // ---------------------------------------------------------------- media
        Rectangle {
            width: Math.floor((parent.width - 50) * 0.28)
            height: parent.height
            radius: Theme.corner(13)
            color: "#0fffffff"
            border.width: 1
            border.color: "#1effffff"
            clip: true

            Image {
                anchors.fill: parent
                source: MprisController.artUrl
                fillMode: Image.PreserveAspectCrop
                opacity: 0.12
                asynchronous: true
            }
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#00130f1a" }
                    GradientStop { position: 1.0; color: "#cc130f1a" }
                }
            }

            Column {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 6

                Row {
                    width: parent.width
                    spacing: 8
                    Text {
                        text: "MEDIA"
                        color: Theme.pinkLight
                        font.family: Theme.fontDisplay
                        font.pixelSize: 8
                        font.weight: Font.ExtraBold
                        font.letterSpacing: 1.4
                    }
                    Text {
                        text: MprisController.hasPlayer ? "NOW PLAYING" : "NO PLAYER"
                        color: Theme.textFaint
                        font.family: Theme.fontDisplay
                        font.pixelSize: 7
                        font.letterSpacing: 0.7
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row {
                    width: parent.width
                    spacing: 12
                    Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 70
                        height: 70
                        source: MprisController.artUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 82
                        spacing: 3
                        Text {
                            width: parent.width
                            text: MprisController.title
                            color: "#ffffffff"
                            font.family: Theme.fontDisplay
                            font.pixelSize: 16
                            font.weight: Font.ExtraBold
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: LyricsService.currentLine.length > 0
                                ? LyricsService.currentLine
                                : MprisController.artist + (MprisController.album.length > 0 ? "  ·  " + MprisController.album : "")
                            color: LyricsService.currentLine.length > 0 ? "#aaff9ac8" : Theme.textMuted
                            font.family: Theme.fontBody
                            font.pixelSize: 9
                            elide: Text.ElideRight
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 3
                    radius: Theme.corner(2)
                    color: "#25ffffff"
                    Rectangle {
                        width: parent.width * MprisController.progress
                        height: parent.height
                        radius: Theme.corner(2)
                        color: Theme.pink
                    }
                }

                Row {
                    width: parent.width
                    height: 32
                    spacing: 5
                    BarButton { icon: "skip_previous"; buttonSize: 30; iconSize: 17; onClicked: MprisController.previous() }
                    BarButton { icon: MprisController.playing ? "pause" : "play_arrow"; buttonSize: 34; iconSize: 20; onClicked: MprisController.toggle() }
                    BarButton { icon: "skip_next"; buttonSize: 30; iconSize: 17; onClicked: MprisController.next() }
                    Item { width: 6; height: 1 }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: MprisController.formatTime(MprisController.position) + " / " + MprisController.formatTime(MprisController.length)
                        color: Theme.textFaint
                        font.family: Theme.fontMono
                        font.pixelSize: 8
                    }
                }
            }
        }

        // ---------------------------------------------------------------- system
        Rectangle {
            width: Math.floor((parent.width - 50) * 0.15)
            height: parent.height
            radius: Theme.corner(13)
            color: "#0fffffff"
            border.width: 1
            border.color: "#1effffff"

            Column {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 7

                Text {
                    text: "SYSTEM"
                    color: Theme.pinkLight
                    font.family: Theme.fontDisplay
                    font.pixelSize: 8
                    font.weight: Font.ExtraBold
                    font.letterSpacing: 1.4
                }
                Text {
                    text: Compositor.label + "  ·  Wayland"
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 14
                    font.weight: Font.Bold
                }
                Rectangle { width: parent.width; height: 1; color: "#18ffffff" }

                Repeater {
                    model: [
                        ["显示器", Quickshell.screens.length > 0 ? (Quickshell.screens[0].width + "×" + Quickshell.screens[0].height) : "—"],
                        ["运行", ResourcesService.uptime],
                        ["网络", WifiService.summary],
                        ["蓝牙", BluetoothService.summary],
                        ["电池", SystemStatus.hasBattery ? SystemStatus.batteryPercent + "%" : "AC"]
                    ]
                    delegate: Row {
                        required property var modelData
                        width: parent.width
                        height: 19
                        Text {
                            width: parent.width * 0.35
                            text: I18n.t(modelData[0])
                            color: Theme.textFaint
                            font.family: Theme.fontBody
                            font.pixelSize: 8
                        }
                        Text {
                            width: parent.width * 0.65
                            text: modelData[1]
                            color: Theme.textSoft
                            font.family: Theme.fontBody
                            font.pixelSize: 8
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }

        // ---------------------------------------------------------------- performance
        Rectangle {
            width: Math.floor((parent.width - 50) * 0.15)
            height: parent.height
            radius: Theme.corner(13)
            color: "#0fffffff"
            border.width: 1
            border.color: "#1effffff"

            Column {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 8

                Text {
                    text: "PERFORMANCE"
                    color: Theme.pinkLight
                    font.family: Theme.fontDisplay
                    font.pixelSize: 8
                    font.weight: Font.ExtraBold
                    font.letterSpacing: 1.4
                }
                Text {
                    text: I18n.t("实时占用")
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 14
                    font.weight: Font.Bold
                }
                Rectangle { width: parent.width; height: 1; color: "#18ffffff" }

                Column {
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "CPU  " + ResourcesService.cpu + "%"
                        color: Theme.textSoft
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                    }
                    Rectangle {
                        width: parent.width
                        height: 8
                        radius: Theme.corner(4)
                        color: "#20ffffff"
                        Rectangle {
                            width: parent.width * Math.min(1, ResourcesService.cpu / 100)
                            height: parent.height
                            radius: Theme.corner(4)
                            color: Theme.pink
                        }
                    }

                    Text {
                        text: I18n.t("内存") + "  " + ResourcesService.mem + "%"
                        color: Theme.textSoft
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                    }
                    Rectangle {
                        width: parent.width
                        height: 8
                        radius: Theme.corner(4)
                        color: "#20ffffff"
                        Rectangle {
                            width: parent.width * Math.min(1, ResourcesService.mem / 100)
                            height: parent.height
                            radius: Theme.corner(4)
                            color: Theme.purple
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: I18n.t("采样间隔 3.5 秒\n数据来自 /proc 与 top")
                    color: Theme.textFaint
                    font.family: Theme.fontBody
                    font.pixelSize: 7
                    lineHeight: 1.25
                }
            }
        }

        // ---------------------------------------------------------------- user
        Rectangle {
            width: Math.floor((parent.width - 50) * 0.15)
            height: parent.height
            radius: Theme.corner(13)
            color: "#0fffffff"
            border.width: 1
            border.color: "#1effffff"

            Column {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 7

                Text {
                    text: "LOCAL PLAYER"
                    color: Theme.pinkLight
                    font.family: Theme.fontDisplay
                    font.pixelSize: 8
                    font.weight: Font.ExtraBold
                    font.letterSpacing: 1.4
                }

                Row {
                    width: parent.width
                    spacing: 10
                    Image {
                        width: 56
                        height: 56
                        source: Settings.avatarSource
                        fillMode: Image.PreserveAspectCrop
                        cache: false
                        layer.enabled: true
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text {
                            text: Settings.userName
                            color: "#ffffffff"
                            font.family: Theme.fontDisplay
                            font.pixelSize: 18
                            font.weight: Font.ExtraBold
                        }
                        Text {
                            text: Settings.userTag
                            color: Theme.textFaint
                            font.family: Theme.fontDisplay
                            font.pixelSize: 7
                            font.letterSpacing: 0.8
                        }
                    }
                }

                Text {
                    text: Qt.formatDateTime(root.now, "HH:mm") + "  ·  " + Qt.formatDateTime(root.now, "MMMM d")
                    color: Theme.textMuted
                    font.family: Theme.fontBody
                    font.pixelSize: 9
                }

                Row {
                    spacing: 6
                    OsuButton {
                        text: I18n.t("设置")
                        icon: "settings"
                        height: 28
                        horizontalPadding: 9
                        fontSize: 9
                        onClicked: {
                            UIState.settingsSection = 0;
                            UIState.openOverlay("settings");
                        }
                    }
                    OsuButton {
                        text: I18n.t("通知")
                        icon: "notifications"
                        height: 28
                        horizontalPadding: 9
                        fontSize: 9
                        outlined: true
                        onClicked: UIState.openOverlay("notifications")
                    }
                }
            }
        }

        // ---------------------------------------------------------------- weather
        Rectangle {
            width: Math.floor((parent.width - 50) * 0.14)
            height: parent.height
            radius: Theme.corner(13)
            color: "#0fffffff"
            border.width: 1
            border.color: "#1effffff"

            Column {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 5

                Row {
                    width: parent.width
                    spacing: 6
                    Text {
                        text: "WEATHER"
                        color: Theme.pinkLight
                        font.family: Theme.fontDisplay
                        font.pixelSize: 8
                        font.weight: Font.ExtraBold
                        font.letterSpacing: 1.4
                    }
                    Text {
                        text: WeatherService.city
                        color: Theme.textFaint
                        font.family: Theme.fontBody
                        font.pixelSize: 8
                        elide: Text.ElideRight
                        width: parent.width - 70
                    }
                }

                Row {
                    width: parent.width
                    spacing: 8
                    Symbol {
                        anchors.verticalCenter: parent.verticalCenter
                        name: WeatherService.icon
                        size: 38
                        color: Theme.pinkLight
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 0
                        Text {
                            text: WeatherService.temperature
                            color: "#ffffffff"
                            font.family: Theme.fontDisplay
                            font.pixelSize: 28
                            font.weight: Font.ExtraBold
                        }
                        Text {
                            text: WeatherService.status === "ready" ? WeatherService.conditionLabel : I18n.t("天气不可用")
                            color: Theme.textMuted
                            font.family: Theme.fontBody
                            font.pixelSize: 8
                        }
                    }
                }

                Row {
                    width: parent.width
                    spacing: 12
                    Text {
                        text: I18n.t("体感") + " " + WeatherService.feelsLike + "°"
                        color: Theme.textFaint
                        font.family: Theme.fontBody
                        font.pixelSize: 8
                    }
                    Text {
                        text: I18n.t("湿度") + " " + WeatherService.humidity + "%"
                        color: Theme.textFaint
                        font.family: Theme.fontBody
                        font.pixelSize: 8
                    }
                }

                Rectangle { width: parent.width; height: 1; color: "#18ffffff" }

                Row {
                    width: parent.width
                    spacing: 4
                    Repeater {
                        model: WeatherService.forecast
                        delegate: Column {
                            required property var modelData
                            required property int index
                            width: (parent.width - 8) / 3
                            spacing: 1
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: index === 0 ? I18n.t("今天") : (index === 1 ? I18n.t("明天") : I18n.t("后天"))
                                color: Theme.textFaint
                                font.family: Theme.fontBody
                                font.pixelSize: 7
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.max + "°/" + modelData.min + "°"
                                color: Theme.textSoft
                                font.family: Theme.fontDisplay
                                font.pixelSize: 8
                                font.weight: Font.Bold
                            }
                        }
                    }
                }
            }
        }

        // ---------------------------------------------------------------- news
        Rectangle {
            width: Math.floor((parent.width - 50) * 0.13)
            height: parent.height
            radius: Theme.corner(13)
            color: "#0fffffff"
            border.width: 1
            border.color: "#1effffff"

            Column {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 6

                Row {
                    width: parent.width
                    spacing: 6
                    Text {
                        text: "NEWS"
                        color: Theme.pinkLight
                        font.family: Theme.fontDisplay
                        font.pixelSize: 8
                        font.weight: Font.ExtraBold
                        font.letterSpacing: 1.4
                    }
                    Text {
                        text: "LOCAL DIGEST"
                        color: Theme.textFaint
                        font.family: Theme.fontDisplay
                        font.pixelSize: 7
                        font.letterSpacing: 0.8
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row {
                    width: parent.width
                    spacing: 8
                    Image {
                        width: 28
                        height: 28
                        source: NewsFeed.current.kind === "arch" ? Theme.archIcon : Theme.logo
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }
                    Text {
                        width: parent.width - 36
                        text: NewsFeed.current.source
                        color: "#aaff9ac8"
                        font.family: Theme.fontDisplay
                        font.pixelSize: 8
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                }

                Text {
                    width: parent.width
                    text: NewsFeed.currentTitle
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.weight: Font.ExtraBold
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: NewsFeed.currentDetail
                    color: Theme.textMuted
                    font.family: Theme.fontBody
                    font.pixelSize: 8
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                Item { width: 1; height: 1 }

                Row {
                    width: parent.width
                    height: 22

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: NewsFeed.currentTime
                        color: Theme.textFaint
                        font.family: Theme.fontBody
                        font.pixelSize: 8
                    }
                    Item { width: parent.width - 124; height: 1 }
                    BarButton {
                        icon: "chevron_left"
                        buttonSize: 22
                        iconSize: 15
                        onClicked: NewsFeed.previous()
                    }
                    BarButton {
                        icon: "chevron_right"
                        buttonSize: 22
                        iconSize: 15
                        onClicked: NewsFeed.next()
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(NewsFeed.index + 1).padStart(2, "0") + "/" + String(NewsFeed.items.length).padStart(2, "0")
                        color: Theme.textFaint
                        font.family: Theme.fontDisplay
                        font.pixelSize: 7
                    }
                }
            }
        }
    }
}
