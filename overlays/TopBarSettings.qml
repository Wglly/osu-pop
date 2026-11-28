import QtQuick
import "../core"
import "../components"

Item {
    id: root

    width: parent ? parent.width : 600
    height: settingsColumn.implicitHeight
    implicitHeight: settingsColumn.implicitHeight


    property bool dragActive: false
    property string draggingId: ""
    property string draggingName: ""
    property string draggingIcon: ""

    Column {
        id: settingsColumn
        width: parent.width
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
            text: I18n.t("拖动任意组件到左、中、右区域即可更换位置；开关控制组件是否显示。修改会立即保存并生效。")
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
            id: board
            width: parent.width
            spacing: 12

            readonly property real columnWidth: (width - 24) / 3

            Repeater {
                model: [["L", "左侧"], ["C", "中间"], ["R", "右侧"]]
                delegate: Rectangle {
                    id: sectionBox
                    required property var modelData
                    readonly property string section: modelData[0]
                    width: board.columnWidth
                    height: Math.max(66, 46 + chips.implicitHeight)
                    radius: Theme.corner(12)
                    color: "#0cffffff"
                    border.width: 1
                    border.color: "#1effffff"

                    DropArea {
                        anchors.fill: parent
                        keys: ["topbar-widget"]

                        property real lastDragY: 0
                        onPositionChanged: lastDragY = drag.y
                        onEntered: lastDragY = drag.y

                        onDropped: drop => {
                            var source = drag.source;
                            if (!source || !source.widgetId)
                                return;
                            var y = Number(drag.y);
                            if (!isFinite(y) || y <= 0)
                                y = lastDragY;
                            if (!isFinite(y) || y <= 0)
                                y = Number(drop.y);
                            var count = TopBarLayout.sectionIds(sectionBox.section).length;
                            var at = Math.round((y - 36) / 57);
                            at = Math.max(0, Math.min(count, at));
                            TopBarLayout.moveTo(source.widgetId, sectionBox.section, at);
                        }
                    }

                    Text {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.margins: 10
                        text: I18n.t(sectionBox.modelData[1])
                        color: Theme.textFaint
                        font.family: Theme.fontDisplay
                        font.pixelSize: 9
                        font.weight: Font.Bold
                        font.letterSpacing: 0.8
                    }

                    Column {
                        id: chips
                        anchors.top: parent.top
                        anchors.topMargin: 36
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 6
                        anchors.rightMargin: 6
                        spacing: 5

                        Repeater {
                            model: TopBarLayout.sectionIds(sectionBox.section)
                            delegate: Rectangle {
                                id: chip
                                required property string modelData
                                readonly property var def: TopBarLayout.defFor(chip.modelData)

                                width: chips.width
                                height: 52
                                radius: Theme.corner(9)
                                color: TopBarLayout.isEnabled(chip.modelData) ? "#16ffffff" : "#07ffffff"
                                border.width: 1
                                border.color: TopBarLayout.isEnabled(chip.modelData) ? "#28ffffff" : "#12ffffff"
                                opacity: TopBarLayout.isEnabled(chip.modelData) ? 1.0 : 0.55


                                IconBadge {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    size: 28
                                    iconSize: 15
                                    icon: chip.def ? chip.def.icon : "widgets"
                                    borderColor: "#26ffffff"
                                    fillColor: "#10ffffff"
                                }

                                Text {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 44
                                    anchors.right: handle.left
                                    anchors.rightMargin: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: chip.def ? I18n.t(chip.def.name) : chip.modelData
                                    color: Theme.text
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                    elide: Text.ElideRight
                                }

                                Symbol {
                                    id: handle
                                    anchors.right: toggle.left
                                    anchors.rightMargin: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "drag_indicator"
                                    size: 15
                                    color: "#66ffffff"
                                }

                                ToggleSwitch {
                                    id: toggle
                                    anchors.right: parent.right
                                    anchors.rightMargin: 7
                                    anchors.verticalCenter: parent.verticalCenter
                                    checked: TopBarLayout.isEnabled(chip.modelData)
                                    onToggled: value => TopBarLayout.setEnabled(chip.modelData, value)
                                }

                                MouseArea {
                                    id: chipMouse
                                    anchors.fill: parent
                                    anchors.rightMargin: 58
                                    z: 2
                                    preventStealing: true
                                    acceptedButtons: Qt.LeftButton
                                    drag.target: dragProxy
                                    drag.axis: Drag.XAndYAxis
                                    cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                                    onPressed: {
                                        var p = chipMouse.mapToItem(root, chipMouse.mouseX, chipMouse.mouseY);
                                        dragProxy.x = p.x - dragProxy.width / 2;
                                        dragProxy.y = p.y - dragProxy.height / 2;
                                        var def = TopBarLayout.defFor(chip.modelData);
                                        root.draggingId = chip.modelData;
                                        root.draggingName = def ? I18n.t(def.name) : chip.modelData;
                                        root.draggingIcon = def ? def.icon : "drag_indicator";
                                        dragProxy.widgetId = chip.modelData;
                                    }
                                    onPositionChanged: {
                                        if (drag.active)
                                            root.dragActive = true;
                                    }
                                    onReleased: root.dragActive = false
                                    onCanceled: root.dragActive = false
                                }
                            }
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
                text: I18n.t("拖动排序 · 开关控制显示")
                color: Theme.textFaint
                font.family: Theme.fontBody
                font.pixelSize: 9
            }
        }
    }


    Rectangle {
        id: dragProxy
        visible: root.dragActive
        z: 100
        width: 220
        height: 50
        radius: Theme.corner(10)
        color: Theme.panel
        border.width: 1
        border.color: Theme.pink
        opacity: 0.96

        property string widgetId: ""

        Drag.active: root.dragActive
        Drag.source: dragProxy
        Drag.keys: ["topbar-widget"]
        Drag.hotSpot: Qt.point(width / 2, height / 2)

        IconBadge {
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            size: 28
            iconSize: 15
            icon: root.draggingIcon
            borderColor: Theme.line
            fillColor: "#10ffffff"
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 44
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.draggingName
            color: Theme.text
            elide: Text.ElideRight
            font.family: Theme.fontDisplay
            font.pixelSize: 11
            font.weight: Font.Bold
        }
    }

}
