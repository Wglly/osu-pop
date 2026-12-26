import QtQuick
import "../core"

Item {
    id: root
    property bool checked: false
    property color accent: Theme.pink
    signal toggled(bool value)
    width: 50
    height: 30
    activeFocusOnTab: true
    function flip() {
        Sound.select()
        toggled(!checked)
    }
    Keys.onSpacePressed: flip()
    Rectangle {
        anchors.fill: parent
        radius: Theme.corner(15)
        color: root.checked ? root.accent : Theme.inkSoft
        border.width: root.activeFocus || !root.checked ? 2 : 0
        border.color: root.activeFocus ? Theme.text : Theme.lineStrong
        Behavior on color { Tint {} }
    }
    Rectangle {
        width: pointer.pressed ? 24 : root.checked ? 22 : 16
        height: width
        radius: Theme.corner(width / 2)
        anchors.verticalCenter: parent.verticalCenter
        x: (root.checked ? root.width - 15 : 15) - width / 2
        color: root.checked || pointer.containsMouse ? Theme.text : Theme.textMuted
        Behavior on width { Glide { profile: "FastSpatial" } }
        Behavior on x { Glide { profile: "FastSpatial" } }
        Symbol {
            visible: root.checked
            anchors.centerIn: parent
            name: "check"
            size: 16
            color: Theme.ink
        }
    }
    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.flip()
    }
}
