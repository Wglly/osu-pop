import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 140
    implicitHeight: 44

    Row {
        anchors.centerIn: parent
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
                text: Settings.userName
                color: "#ffffffff"
                font.family: Theme.fontDisplay
                font.pixelSize: 12
                font.weight: Font.Bold
            }
            Text {
                text: Settings.userTag
                color: Theme.textMuted
                font.family: Theme.fontDisplay
                font.pixelSize: 8
                font.letterSpacing: 0.9
            }
        }
    }

    MouseArea {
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
