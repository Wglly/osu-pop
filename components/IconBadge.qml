import QtQuick
import "../core"

Item {
    id: root

    property string icon: "star"
    property int size: 52
    property int iconSize: 26
    property color iconColor: "#ffffff"
    property color borderColor: "#ffffff"
    property real borderWidth: 1.5
    property color fillColor: "transparent"
    property bool bare: false

    width: size
    height: size

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: root.fillColor
        border.width: root.bare ? 0 : root.borderWidth
        border.color: root.borderColor
        antialiasing: true
    }

    Symbol {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.iconColor
    }
}
