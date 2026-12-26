import QtQuick
import "../core"

Item {
    id: root

    property string text: "Button"
    property string icon: ""
    property color accent: Theme.pink
    property color textColor: "#ffffff"
    property bool outlined: false
    property bool enabledButton: true
    property int horizontalPadding: 20
    property int iconSize: 20
    property int fontSize: 15
    property real radiusValue: Theme.corner(height / 2)
    property bool bold: true

    signal clicked()

    width: Math.max(96, row.implicitWidth + horizontalPadding * 2)
    height: 44
    opacity: enabledButton ? 1 : 0.4

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: root.radiusValue
        color: root.outlined ? (mouse.containsMouse ? "#14ffffff" : "#09ffffff") : root.accent
        border.width: root.outlined ? 1.2 : 0
        border.color: root.outlined ? Theme.lineStrong : "transparent"
        antialiasing: true
        scale: mouse.containsMouse && root.enabledButton ? 1.03 : 1
        Behavior on scale { Glide { profile: "FastSpatial" } }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: "#ffffff"
            opacity: mouse.containsMouse && !root.outlined && root.enabledButton ? 0.10 : 0
            Behavior on opacity { Glide { profile: "FastEffects" } }
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: root.icon.length > 0 ? 8 : 0

        Symbol {
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: root.iconSize
            color: root.textColor
            visible: root.icon.length > 0
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: root.textColor
            font.family: Theme.fontDisplay
            font.pixelSize: root.fontSize
            font.weight: root.bold ? Font.Bold : Font.Medium
            font.letterSpacing: 0.3
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabledButton
        cursorShape: Qt.PointingHandCursor
        onEntered: Sound.hover()
        onClicked: {
            Sound.select();
            root.clicked();
        }
    }
}
