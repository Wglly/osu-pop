import QtQuick
import "../core"

Rectangle {
    id: root
    property string title: ""
    property string description: ""
    property string icon: ""
    default property alias contentData: slot.data
    readonly property bool stacked: width - slot.width < 262
    implicitHeight: stacked ? labels.height + slot.height + 38 : Math.max(74, Math.max(labels.height, slot.height) + 24)
    height: implicitHeight
    radius: Theme.corner(18)
    color: hover.hovered ? Theme.mix(Theme.panelFlat, Theme.text, 0.045) : Theme.panelFlat
    Behavior on color { Tint {} }
    HoverHandler { id: hover }

    Symbol {
        x: 17
        y: labels.y + (labels.height - height) / 2
        visible: root.icon.length > 0
        name: root.icon
        size: 23
        color: Theme.pinkLight
    }
    Column {
        id: labels
        x: root.icon.length ? 54 : 16
        y: root.stacked ? 14 : (parent.height - height) / 2
        width: Math.max(1, parent.width - x - 18 - (root.stacked ? 0 : slot.width + 16))
        spacing: 4
        Text {
            text: root.title
            width: parent.width
            wrapMode: Text.Wrap
            color: Theme.text
            font.family: Theme.fontDisplay
            font.pixelSize: 15
            font.weight: Font.Bold
        }
        Text {
            visible: root.description.length > 0
            text: root.description
            color: Theme.textMuted
            font.family: Theme.fontBody
            font.pixelSize: 12
            wrapMode: Text.Wrap
            width: parent.width
        }
    }
    Item {
        id: slot
        width: childrenRect.width
        height: childrenRect.height
        anchors.right: parent.right
        anchors.rightMargin: 17
        y: root.stacked ? labels.y + labels.height + 10 : (root.height - height) / 2
    }
}
