import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 82
    implicitHeight: 44

    Rectangle {
        anchors.fill: parent
        radius: Theme.corner(16)
        color: hover.containsMouse || UIState.overlay === "resources" ? Theme.alpha(Theme.pink, 0.15) : "transparent"
    }

    Column {
        anchors.centerIn: parent
        spacing: 2

        Row {
            spacing: 4
            Text {
                text: "C"
                width: 10
                color: Theme.textMuted
                font.family: Theme.fontDisplay
                font.pixelSize: 10
                font.weight: Font.Bold
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 4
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
                font.pixelSize: 10
            }
        }

        Row {
            spacing: 4
            Text {
                text: "M"
                width: 10
                color: Theme.textMuted
                font.family: Theme.fontDisplay
                font.pixelSize: 10
                font.weight: Font.Bold
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 4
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
                font.pixelSize: 10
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
