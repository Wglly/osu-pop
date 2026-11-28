import QtQuick
import "../core"

Item {
    id: root

    property string title: ""
    property string description: ""
    property string icon: ""
    default property alias contentData: slot.data

    implicitHeight: Math.max(58, titleColumn.implicitHeight + 22)
    height: implicitHeight

    Row {
        id: titleColumn
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        width: Math.max(120, parent.width - slot.width - 36)

        IconBadge {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon.length > 0
            size: 38
            iconSize: 20
            icon: root.icon
            borderColor: Theme.line
            fillColor: "#08ffffff"
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            width: parent.width - (root.icon.length > 0 ? 50 : 0)

            Text {
                text: root.title
                color: Theme.text
                font.family: Theme.fontDisplay
                font.pixelSize: 16
                font.weight: Font.Bold
            }

            Text {
                visible: root.description.length > 0
                text: root.description
                color: Theme.textMuted
                font.family: Theme.fontBody
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                width: parent.width
            }
        }
    }

    Item {
        id: slot
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: childrenRect.width
        height: childrenRect.height
    }
}
