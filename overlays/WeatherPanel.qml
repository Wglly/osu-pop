import QtQuick
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    focus: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            UIState.closeOverlay();
            event.accepted = true;
        }
    }

    PanelSurface {
        id: panel
        preferredWidth: 440
        readonly property bool ready: WeatherService.status === "ready"
        height: ready ? 360 : 232
        Behavior on height { Glide { profile: "FastSpatial" } }

        Item {
            id: head
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 72

            Symbol {
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                name: WeatherService.icon
                size: 30
                color: Theme.pinkLight
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 64
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Text {
                    text: I18n.t("天气")
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 18
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: (WeatherService.city.length > 0 ? WeatherService.city : I18n.t("自动定位"))
                        + (WeatherService.updated.length > 0 ? "  ·  " + WeatherService.updated : "")
                    color: Theme.textMuted
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                }
            }
            BarButton {
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                icon: "close"
                tooltip: I18n.t("关闭")
                buttonSize: 32
                iconSize: 18
                onClicked: UIState.closeOverlay()
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            anchors.top: head.bottom
            height: 1
            color: "#1affffff"
        }

        Column {
            anchors.top: head.bottom
            anchors.topMargin: 24
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !panel.ready
            spacing: 14
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t(WeatherService.status === "loading" ? "正在获取天气…" : "天气不可用")
                font.family: Theme.fontDisplay
                font.pixelSize: 17
                font.bold: true
                color: Theme.text
            }
            Text {
                width: panel.width - 44
                horizontalAlignment: Text.AlignHCenter
                text: I18n.t("天气获取失败，请检查网络或城市名。")
                visible: WeatherService.status === "error"
                font.pixelSize: 12
                color: Theme.textMuted
                wrapMode: Text.Wrap
            }
            OsuButton {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: WeatherService.status === "error"
                text: I18n.t("刷新")
                icon: "refresh"
                height: 36
                onClicked: WeatherService.refresh()
            }
        }

        Row {
            id: current
            visible: panel.ready
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.top: head.bottom
            anchors.topMargin: 18
            spacing: 16

            Symbol {
                anchors.verticalCenter: parent.verticalCenter
                name: WeatherService.icon
                size: 62
                color: Theme.pinkLight
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0
                Text {
                    text: WeatherService.temperature
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 44
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: WeatherService.status === "ready" ? WeatherService.conditionLabel : I18n.t("天气不可用")
                    color: Theme.textSoft
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                }
            }
            Item { width: Math.max(0, current.width - 240 - readings.width); height: 1 }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                id: readings
                spacing: 3
                Text {
                    text: I18n.t("体感") + "  " + WeatherService.feelsLike + "°"
                    color: Theme.textMuted
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                }
                Text {
                    text: I18n.t("湿度") + "  " + WeatherService.humidity + "%"
                    color: Theme.textMuted
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                }
                Text {
                    text: I18n.t("风速") + "  " + WeatherService.wind + " km/h"
                    color: Theme.textMuted
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                }
                Text {
                    text: I18n.t("紫外线") + "  " + WeatherService.uv
                    color: Theme.textMuted
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            visible: panel.ready
            anchors.top: current.bottom
            anchors.topMargin: 18
            height: 1
            color: "#18ffffff"
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 22
            visible: panel.ready
            anchors.top: current.bottom
            anchors.topMargin: 28
            text: I18n.t("未来三天")
            color: Theme.pinkLight
            font.family: Theme.fontDisplay
            font.pixelSize: 10
            font.weight: Font.ExtraBold
            font.letterSpacing: 1.2
        }

        Row {
            id: forecast
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            visible: panel.ready
            anchors.top: current.bottom
            anchors.topMargin: 50
            height: 80
            spacing: 8

            Repeater {
                model: WeatherService.forecast
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: (forecast.width - 16) / 3
                    height: 80
                    radius: Theme.corner(12)
                    color: "#0fffffff"
                    border.width: 1
                    border.color: "#1effffff"

                    Column {
                        anchors.centerIn: parent
                        spacing: 2
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: index === 0 ? I18n.t("今天") : (index === 1 ? I18n.t("明天") : I18n.t("后天"))
                            color: Theme.textMuted
                            font.family: Theme.fontBody
                            font.pixelSize: 10
                        }
                        Symbol {
                            anchors.horizontalCenter: parent.horizontalCenter
                            name: modelData.icon
                            size: 22
                            color: Theme.pinkLight
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.max + "° / " + modelData.min + "°"
                            color: Theme.textSoft
                            font.family: Theme.fontDisplay
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                    }
                }
            }
        }

        Text {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            visible: panel.ready
            text: I18n.t("数据来源：wttr.in")
            color: Theme.textMuted
            font.family: Theme.fontBody
            font.pixelSize: 10
            elide: Text.ElideRight
        }
    }
}
