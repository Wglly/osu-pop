import QtQuick
import "../core"

Item {
    id: root

    visible: Compositor.focusedWindow !== null
    implicitWidth: visible ? 230 : 0
    implicitHeight: 44

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 34
        radius: Theme.corner(17)
        color: "#12ffffff"
        border.width: 1
        border.color: "#1affffff"

        Symbol {
            id: appIcon
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            name: "window"
            size: 15
            color: Theme.textMuted
        }
        Text {
            id: titleText
            anchors.left: appIcon.right
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: Compositor.focusedWindow ? Compositor.focusedWindow.title : ""
            color: Theme.textSoft
            font.family: Theme.fontBody
            font.pixelSize: 11
            elide: Text.ElideRight
        }
    }
}
