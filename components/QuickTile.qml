import QtQuick
import "../core"

Rectangle {
    id: root
    required property string icon
    required property string label
    required property string detail
    property bool selected: false
    property bool opensPanel: false
    signal triggered()
    height: 68
    radius: Theme.corner(selected ? 24 : 18)
    color: selected ? Theme.mix(Theme.panelFlat, Theme.pink, pointer.containsMouse ? 0.38 : 0.24)
                    : pointer.containsMouse ? Theme.mix(Theme.panelFlat, Theme.text, 0.08) : Theme.panelFlat
    Behavior on color { Tint {} }
    Behavior on radius { Glide { profile: "FastSpatial" } }
    scale: pointer.pressed ? 0.97 : 1
    Behavior on scale { Glide { profile: "FastSpatial" } }
    Symbol {
        anchors.left: parent.left
        anchors.leftMargin: 15
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: 23
        color: root.selected ? Theme.pinkLight : Theme.textSoft
    }
    Column {
        x: 48
        width: parent.width - x - 30
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        Text {
            width: parent.width
            text: root.label
            font.family: Theme.fontDisplay
            font.pixelSize: 13
            font.weight: Font.ExtraBold
            color: Theme.text
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: root.detail
            textFormat: Text.PlainText
            font.family: Theme.fontBody
            font.pixelSize: 11
            color: root.selected ? Theme.textSoft : Theme.textMuted
            elide: Text.ElideRight
        }
    }
    Symbol {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        name: root.opensPanel ? "chevron_right" : root.selected ? "check_circle" : "radio_button_unchecked"
        size: 16
        color: root.selected ? Theme.pinkLight : Theme.textMuted
    }
    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: { Sound.select(); root.triggered() }
    }
}
