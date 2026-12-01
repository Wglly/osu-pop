import QtQuick
import Quickshell.Wayland
import Quickshell.Widgets
import "../core"

ClippingRectangle {
    id: root

    property var captureSource: null
    property string title: ""
    property bool showTitle: true
    property real cornerRadius: Theme.corner(8)
    property color cardColor: "#101a1420"
    property color cardBorderColor: root.captureSource ? "#33ffffff" : "#22ffffff"

    radius: root.cornerRadius
    color: root.cardColor
    border.width: 1
    border.color: root.cardBorderColor

    ScreencopyView {
        anchors.fill: parent
        captureSource: root.captureSource
        live: false
        paintCursor: false
    }

    Image {
        anchors.centerIn: parent
        width: 28
        height: 28
        source: Theme.logo
        visible: !root.captureSource
        fillMode: Image.PreserveAspectFit
        opacity: 0.55
    }

    Rectangle {
        visible: root.showTitle
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 22
        color: "#d90e0a12"
        Text {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            text: root.title
            color: "#ffffffff"
            font.family: Theme.fontBody
            font.pixelSize: 8
            elide: Text.ElideRight
        }
    }
}
