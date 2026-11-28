import QtQuick
import "../core"

Item {
    id: root

    Column {
        anchors.fill: parent
        spacing: 8

        Row {
            width: parent.width
            height: 28
            spacing: 10

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "WALLPAPER"
                color: Theme.pinkLight
                font.family: Theme.fontDisplay
                font.pixelSize: 8
                font.weight: Font.ExtraBold
                font.letterSpacing: 1.4
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("选择桌面壁纸，立即生效")
                color: Theme.textFaint
                font.family: Theme.fontBody
                font.pixelSize: 9
            }
            Item { width: Math.max(0, parent.width - 500); height: 1 }
            ToggleSwitch {
                anchors.verticalCenter: parent.verticalCenter
                checked: Settings.backgroundRotation
                onToggled: value => Settings.backgroundRotation = value
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("自动轮播")
                color: Theme.textSoft
                font.family: Theme.fontBody
                font.pixelSize: 9
            }
            OsuButton {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("下一张")
                icon: "skip_next"
                height: 28
                horizontalPadding: 10
                fontSize: 10
                onClicked: Settings.nextBackground()
            }
        }

        Flickable {
            id: wallpaperFlick
            width: parent.width
            height: parent.height - 38
            clip: true
            contentHeight: wallpaperFlow.height
            boundsBehavior: Flickable.StopAtBounds

            Flow {
                id: wallpaperFlow
                width: wallpaperFlick.width
                spacing: 12

                Repeater {
                    model: Theme.backgrounds

                    delegate: Rectangle {
                        id: wallpaperCard
                        required property var modelData
                        required property int index

                        width: (wallpaperFlick.width - 36) / 4
                        height: width * 0.62
                        radius: Theme.corner(12)
                        color: "#0fffffff"
                        border.width: Settings.activeBackgroundIndex === index ? 2 : 1
                        border.color: Settings.activeBackgroundIndex === index ? Theme.pink : "#22ffffff"
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: wallpaperCard.modelData.src
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            opacity: 0.8
                        }
                        Rectangle {
                            anchors.fill: parent
                            color: "#22000000"
                        }
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 46
                            color: "#d9120e17"
                            Column {
                                anchors.left: parent.left
                                anchors.leftMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 1
                                Text {
                                    width: parent.width - 24
                                    text: I18n.english ? wallpaperCard.modelData.name_en : wallpaperCard.modelData.name
                                    color: "#ffffffff"
                                    elide: Text.ElideMiddle
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                }
                                Text {
                                    text: wallpaperCard.modelData.sub
                                    color: Theme.textFaint
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 7
                                    font.letterSpacing: 0.8
                                }
                            }
                        }
                        Rectangle {
                            visible: Settings.activeBackgroundIndex === index
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 8
                            width: 56
                            height: 20
                            radius: Theme.corner(10)
                            color: Theme.pink
                            Text {
                                anchors.centerIn: parent
                                text: I18n.t("使用中")
                                color: "#ff1a1420"
                                font.family: Theme.fontDisplay
                                font.pixelSize: 8
                                font.weight: Font.ExtraBold
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Settings.switchBackground(wallpaperCard.index)
                        }
                    }
                }
            }
        }
    }
}
