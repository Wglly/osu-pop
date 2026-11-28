import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 62
    implicitHeight: 44

    Column {
        anchors.centerIn: parent
        spacing: 2

        Row {
            spacing: 4
            Text {
                text: "C"
                color: Theme.textFaint
                font.family: Theme.fontDisplay
                font.pixelSize: 7
                font.weight: Font.Bold
            }
            Rectangle {
                width: 30
                height: 3
                radius: Theme.corner(2)
                color: "#22ffffff"
                Rectangle {
                    width: parent.width * Math.min(1, ResourcesService.cpu / 100)
                    height: parent.height
                    radius: Theme.corner(2)
                    color: ResourcesService.cpu > 80 ? Theme.exitPink : Theme.pink
                }
            }
            Text {
                text: ResourcesService.cpu + "%"
                color: Theme.textSoft
                font.family: Theme.fontDisplay
                font.pixelSize: 7
            }
        }

        Row {
            spacing: 4
            Text {
                text: "M"
                color: Theme.textFaint
                font.family: Theme.fontDisplay
                font.pixelSize: 7
                font.weight: Font.Bold
            }
            Rectangle {
                width: 30
                height: 3
                radius: Theme.corner(2)
                color: "#22ffffff"
                Rectangle {
                    width: parent.width * Math.min(1, ResourcesService.mem / 100)
                    height: parent.height
                    radius: Theme.corner(2)
                    color: ResourcesService.mem > 85 ? Theme.gold : Theme.purple
                }
            }
            Text {
                text: ResourcesService.mem + "%"
                color: Theme.textSoft
                font.family: Theme.fontDisplay
                font.pixelSize: 7
            }
        }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: UIState.openOverlayAt("resources", root)
    }

    Rectangle {
        visible: hover.containsMouse
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 8
        width: 160
        height: 28
        radius: Theme.corner(14)
        color: "#f018131b"
        border.width: 1
        border.color: "#33ffffff"
        z: 200

        Text {
            anchors.centerIn: parent
            text: "CPU " + ResourcesService.cpu + "%  ·  " + I18n.t("内存") + " " + ResourcesService.mem + "%"
            color: Theme.textSoft
            font.family: Theme.fontBody
            font.pixelSize: 9
        }
    }
}
