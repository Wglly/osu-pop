import QtQuick
import "../core"
import "../components"

Column {
    id: root

    width: parent ? parent.width : 600
    spacing: 12

    Text {
        text: I18n.t("顶栏组件布局")
        color: Theme.text
        font.family: Theme.fontDisplay
        font.pixelSize: 22
        font.weight: Font.ExtraBold
    }

    Text {
        width: parent.width
        text: I18n.t("把组件放到左侧、中间或右侧，并用箭头调整同一区域里的顺序。修改会立即保存并生效。")
        color: Theme.textMuted
        font.family: Theme.fontBody
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    SettingRow {
        width: parent.width
        icon: "height"
        title: I18n.t("顶栏高度")
        description: I18n.t("调整顶栏占用高度与窗口预留区域。")
        Row {
            spacing: 12
            OsuSlider {
                width: 200
                value: Settings.topbarHeight
                from: 48
                to: 100
                onMoved: value => Settings.topbarHeight = Math.round(value)
            }
            Text {
                width: 46
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Settings.topbarHeight) + " px"
                color: Theme.textSoft
                font.family: Theme.fontDisplay
                font.pixelSize: 11
                font.weight: Font.Bold
                horizontalAlignment: Text.AlignRight
            }
        }
    }

    SettingRow {
        width: parent.width
        icon: "zoom_out_map"
        title: I18n.t("顶栏缩放")
        description: I18n.t("整体缩放顶栏图标、文字与组件尺寸。")
        Row {
            spacing: 12
            OsuSlider {
                width: 200
                value: Settings.topbarScale
                from: 0.7
                to: 1.4
                onMoved: value => Settings.topbarScale = Math.round(value * 100) / 100
            }
            Text {
                width: 46
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Settings.topbarScale * 100) + "%"
                color: Theme.textSoft
                font.family: Theme.fontDisplay
                font.pixelSize: 11
                font.weight: Font.Bold
                horizontalAlignment: Text.AlignRight
            }
        }
    }

    Row {
        id: preview
        width: parent.width
        spacing: 8

        readonly property int maxItems: Math.max(
            TopBarLayout.sectionIds("L").length,
            TopBarLayout.sectionIds("C").length,
            TopBarLayout.sectionIds("R").length)

        Repeater {
            model: [["L", "左侧"], ["C", "中间"], ["R", "右侧"]]
            delegate: Rectangle {
                id: previewCol
                required property var modelData
                width: (preview.width - 16) / 3
                height: 44 + preview.maxItems * 16
                radius: Theme.corner(12)
                color: "#12ffffff"
                border.width: 1
                border.color: "#1effffff"

                Text {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 10
                    text: I18n.t(previewCol.modelData[1])
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 8
                    font.weight: Font.Bold
                    font.letterSpacing: 0.8
                }

                Column {
                    anchors.top: parent.top
                    anchors.topMargin: 28
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 10
                    spacing: 3

                    Repeater {
                        model: TopBarLayout.sectionIds(previewCol.modelData[0])
                        delegate: Text {
                            required property string modelData
                            width: parent.width
                            text: "· " + I18n.t(TopBarLayout.defFor(modelData) ? TopBarLayout.defFor(modelData).name : modelData)
                            color: "#ffffffe0"
                            font.family: Theme.fontDisplay
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: 6

        Repeater {
            model: TopBarLayout.widgets
            delegate: Rectangle {
                id: widgetRow
                required property var modelData

                width: parent.width
                height: 52
                radius: Theme.corner(12)
                color: "#0cffffff"
                border.width: 1
                border.color: "#16ffffff"

                IconBadge {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    size: 30
                    iconSize: 16
                    icon: widgetRow.modelData.icon
                    borderColor: "#26ffffff"
                    fillColor: "#10ffffff"
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 50
                    anchors.verticalCenter: parent.verticalCenter
                    width: 150
                    text: I18n.t(widgetRow.modelData.name)
                    color: Theme.text
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.weight: Font.Bold
                }

                Row {
                    id: sectionPicker
                    anchors.right: arrows.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Repeater {
                        model: [["L", "左"], ["C", "中"], ["R", "右"]]
                        delegate: Rectangle {
                            id: sectionButton
                            required property var modelData
                            width: 38
                            height: 26
                            radius: Theme.corner(8)
                            color: TopBarLayout.sectionOf(widgetRow.modelData.id) === sectionButton.modelData[0] ? Theme.pink : "#14ffffff"
                            border.width: 1
                            border.color: TopBarLayout.sectionOf(widgetRow.modelData.id) === sectionButton.modelData[0] ? "#55ffffff" : "#18ffffff"
                            Text {
                                anchors.centerIn: parent
                                text: I18n.t(sectionButton.modelData[1])
                                color: TopBarLayout.sectionOf(widgetRow.modelData.id) === sectionButton.modelData[0] ? "#ff1a1420" : Theme.textSoft
                                font.family: Theme.fontDisplay
                                font.pixelSize: 10
                                font.weight: Font.Bold
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Sound.select();
                                    TopBarLayout.setSection(widgetRow.modelData.id, sectionButton.modelData[0]);
                                }
                            }
                        }
                    }
                }

                Row {
                    id: arrows
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    BarButton {
                        icon: "keyboard_arrow_up"
                        buttonSize: 28
                        iconSize: 17
                        tooltip: I18n.t("上移")
                        onClicked: TopBarLayout.move(widgetRow.modelData.id, -1)
                    }
                    BarButton {
                        icon: "keyboard_arrow_down"
                        buttonSize: 28
                        iconSize: 17
                        tooltip: I18n.t("下移")
                        onClicked: TopBarLayout.move(widgetRow.modelData.id, 1)
                    }
                }
            }
        }
    }

    Row {
        spacing: 10
        OsuButton {
            text: I18n.t("恢复默认布局")
            icon: "restart_alt"
            outlined: true
            onClicked: TopBarLayout.reset()
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("默认：标志 / 工作区 / 窗口标题  ·  时钟  ·  媒体 / 状态 / Wi-Fi / 蓝牙 / 资源 / 亮度 / 通知 / 用户")
            color: Theme.textFaint
            font.family: Theme.fontBody
            font.pixelSize: 9
        }
    }
}
