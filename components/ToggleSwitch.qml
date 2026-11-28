import QtQuick
import "../core"

Item {
    id: root

    property bool checked: false
    property color accent: Theme.pink

    signal toggled(bool value)

    width: 48
    height: 26

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? root.accent : "#20ffffff"
        border.width: 1
        border.color: root.checked ? "#40ffffff" : "#28ffffff"
        Behavior on color { ColorAnimation { duration: 180 } }
    }

    Rectangle {
        id: knob
        width: 20
        height: 20
        radius: Theme.corner(10)
        y: 3
        x: root.checked ? root.width - width - 3 : 3
        color: "#ffffff"
        Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.checked = !root.checked;
            Sound.select();
            root.toggled(root.checked);
        }
    }
}
