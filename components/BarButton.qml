import QtQuick
import "../core"

Item {
    id: root

    property string icon: "star"
    property string tooltip: ""
    property int badge: 0
    property bool active: false
    property color accent: Theme.pink
    property int buttonSize: 36
    property int iconSize: 21

    signal clicked()

    width: buttonSize
    height: buttonSize

    Rectangle {
        anchors.fill: parent
        radius: Theme.corner(mouse.pressed ? 10 : height / 2)
        color: root.active ? Theme.alpha(root.accent, mouse.containsMouse ? 0.36 : 0.22)
                           : mouse.containsMouse ? "#22ffffff" : root.icon === "close" ? "#10ffffff" : "transparent"
        Behavior on radius { Glide { profile: "FastSpatial" } }
        Behavior on color { Tint {} }
    }

    Symbol {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.active ? Theme.pinkLight : Theme.text
        scale: mouse.pressed ? 0.88 : 1
        Behavior on scale { Glide { profile: "FastSpatial" } }
    }

    Rectangle {
        visible: root.badge > 0
        width: 15
        height: 15
        radius: Theme.corner(8)
        color: Theme.pink
        border.width: 1.5
        border.color: "#ff2a2333"
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: -1
        anchors.topMargin: -1

        Text {
            anchors.centerIn: parent
            text: root.badge > 9 ? "9+" : String(root.badge)
            color: "#ffffffff"
            font.family: Theme.fontDisplay
            font.pixelSize: 8
            font.weight: Font.ExtraBold
        }
    }

    Rectangle {
        id: tip
        visible: mouse.containsMouse && root.tooltip.length > 0 && root.icon !== "close"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 9
        width: tipText.implicitWidth + 20
        height: 28
        radius: Theme.corner(14)
        color: "#f018131b"
        border.width: 1
        border.color: "#33ffffff"
        z: 200

        Text {
            id: tipText
            anchors.centerIn: parent
            text: root.tooltip
            color: Theme.textSoft
            font.family: Theme.fontBody
            font.pixelSize: 10
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: Sound.hover()
        onClicked: root.clicked()
    }
}
