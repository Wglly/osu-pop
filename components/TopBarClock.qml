import QtQuick
import "../core"

Item {
    id: root

    property var now: new Date()

    implicitWidth: clockRow.implicitWidth + 28
    implicitHeight: 44

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    Rectangle {
        anchors.centerIn: parent
        width: parent.width
        height: 38
        radius: Theme.corner(19)
        color: clockMouse.containsMouse || UIState.overlay === "calendar" ? Theme.alpha(Theme.pink, 0.20) : Theme.panelFlat
        Behavior on color { Tint {} }
    }

    Row {
        id: clockRow
        anchors.centerIn: parent
        spacing: 9

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: {
                if (Settings.use24h) {
                    if (Settings.showSeconds) return Qt.formatDateTime(root.now, "HH:mm:ss");
                    return Qt.formatDateTime(root.now, "HH:mm");
                }
                if (Settings.showSeconds) return Qt.formatDateTime(root.now, "hh:mm:ss AP");
                return Qt.formatDateTime(root.now, "hh:mm AP");
            }
            color: "#ffffffff"
            font.family: Theme.fontDisplay
            font.pixelSize: 20
            font.weight: Font.ExtraBold
            font.letterSpacing: 0.6
        }

        Rectangle {
            width: 1
            height: 17
            color: "#26ffffff"
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.english
                ? Qt.formatDateTime(root.now, "MMM d") + "  " + I18n.weekdayName(root.now.getDay())
                : Qt.formatDateTime(root.now, "M月d日") + "  " + I18n.t(["周日", "周一", "周二", "周三", "周四", "周五", "周六"][root.now.getDay()])
            color: Theme.textSoft
            font.family: Theme.fontDisplay
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
    }

    MouseArea {
        id: clockMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            Sound.select();
            UIState.openOverlayAt("calendar", clockMouse);
        }
    }
}
