import QtQuick
import "../core"
import "../components"

Item {
    id: root

    width: parent ? parent.width : 600
    height: settingsColumn.implicitHeight
    implicitHeight: settingsColumn.implicitHeight

    property string draggingId: ""
    property string draggingName: ""
    property string draggingIcon: ""
    property real lastGlobalX: 0
    property real lastGlobalY: 0

    function setScrollLocked(locked) {
        var p = root.parent;
        while (p) {
            if (p.flickableDirection !== undefined) {
                p.interactive = !locked;
                return;
            }
            p = p.parent;
        }
    }

    function beginDrag(id, mouse) {
        setScrollLocked(true);
        var def = TopBarLayout.defFor(id);
        root.draggingId = id;
        root.draggingName = def ? I18n.t(def.name) : id;
        root.draggingIcon = def ? def.icon : "drag_indicator";
        dragGhost.visible = true;
        updateDrag(mouse);
    }

    function updateDrag(mouse) {
        if (!dragGhost.visible) return;
        var pt = mouse.mapToItem(root, mouse.x, mouse.y);
        root.lastGlobalX = pt.x;
        root.lastGlobalY = pt.y;
        dragGhost.x = Math.max(0, Math.min(root.width - dragGhost.width, pt.x - dragGhost.width / 2));
        dragGhost.y = Math.max(0, Math.min(root.height - dragGhost.height, pt.y - dragGhost.height / 2));
    }

    function finishDrag(mouse) {
        if (!root.draggingId) return;
        var pt = root.mapToItem(board, root.lastGlobalX, root.lastGlobalY);
        if (pt.x >= 0 && pt.y >= 0 && pt.x <= board.width && pt.y <= board.height) {
            var slot = Math.max(0, Math.min(2, Math.floor(pt.x / (board.width / 3))));
            var target = ["L", "C", "R"][slot];
            var count = TopBarLayout.sectionIds(target).length;
            var at = Math.floor((pt.y - 36) / 57);
            at = Math.max(0, Math.min(count, at));
            TopBarLayout.moveTo(root.draggingId, target, at);
        }
        root.draggingId = "";
        dragGhost.visible = false;
        setScrollLocked(false);
    }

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
                    color: root.draggingId.length > 0 ? "#16ffffff" : "#0cffffff"
                    border.width: 1
                    border.color: "#1effffff"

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
                                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                                    onPressed: mouse => {
                                        mouse.accepted = true;
                                        root.beginDrag(chip.modelData, chipMouse);
                                    }
                                    onPositionChanged: {
                                        if (pressed)
                                            root.updateDrag(chipMouse);
                                    }
                                    onReleased: root.finishDrag(chipMouse)
                                    onCanceled: {
                                        root.draggingId = "";
                                        dragGhost.visible = false;
                                        root.setScrollLocked(false);
                                    }
                                }

                                MouseArea {
                                    id: handleMouse
                                    anchors.fill: handle
                                    anchors.margins: -6
                                    z: 3
                                    preventStealing: true
                                    acceptedButtons: Qt.LeftButton
                                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                                    onPressed: mouse => {
                                        mouse.accepted = true;
                                        root.beginDrag(chip.modelData, handleMouse);
                                    }
                                    onPositionChanged: {
                                        if (pressed)
                                            root.updateDrag(handleMouse);
                                    }
                                    onReleased: root.finishDrag(handleMouse)
                                    onCanceled: {
                                        root.draggingId = "";
                                        dragGhost.visible = false;
                                        root.setScrollLocked(false);
                                    }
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
        id: dragGhost
        visible: false
        z: 100
        width: 220
        height: 50
        radius: Theme.corner(10)
        color: Theme.panel
        border.width: 1
        border.color: Theme.pink
        opacity: 0.96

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
