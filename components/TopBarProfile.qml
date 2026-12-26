import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 140
    implicitHeight: 44

    Rectangle {
        anchors.fill: parent
        radius: Theme.corner(22)
        color: pointer.containsMouse || UIState.overlay === "quick" ? Theme.alpha(Theme.pink, 0.26) : Theme.alpha(Theme.pink, 0.12)
        Behavior on color { Tint {} }
    }

    Row {
        x: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Rectangle {
            width: 34
            height: 34
            radius: Theme.corner(17)
            color: "#ff2a2333"
            border.width: 1.5
            border.color: "#66ff66aa"
            Image {
                anchors.fill: parent
                anchors.margins: 2
                source: Settings.avatarSource
                fillMode: Image.PreserveAspectCrop
                cache: false
                layer.enabled: true
                layer.smooth: true
            }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Text {
                width: 83
                elide: Text.ElideRight
                text: Settings.userName
                color: "#ffffffff"
                font.family: Theme.fontDisplay
                font.pixelSize: 12
                font.weight: Font.Bold
            }
            Text {
                width: 83
                elide: Text.ElideRight
                text: Settings.userTag
                color: Theme.pinkLight
                font.family: Theme.fontDisplay
                font.pixelSize: 9
                font.letterSpacing: 0.9
            }
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: Sound.hover()
        onClicked: {
            Sound.select();
            UIState.openOverlayAt("quick", root);
        }
    }
}
