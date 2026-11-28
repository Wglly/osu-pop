import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 76
    implicitHeight: 44

    Row {
        anchors.centerIn: parent
        spacing: 4
        Symbol {
            anchors.verticalCenter: parent.verticalCenter
            name: WeatherService.icon
            size: 20
            color: "#ffffffe6"
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: WeatherService.temperature
            color: Theme.textSoft
            font.family: Theme.fontDisplay
            font.pixelSize: 10
            font.weight: Font.Bold
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: Sound.hover()
        onClicked: UIState.openOverlayAt("weather", root)
    }

    Rectangle {
        visible: mouse.containsMouse
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 8
        width: tip.implicitWidth + 20
        height: 28
        radius: Theme.corner(14)
        color: "#f018131b"
        border.width: 1
        border.color: "#33ffffff"
        z: 200

        Text {
            id: tip
            anchors.centerIn: parent
            text: (WeatherService.city.length > 0 ? WeatherService.city + " · " : "")
                + WeatherService.conditionLabel
                + (WeatherService.status === "ready" ? "  " + WeatherService.temp + "°C" : "")
            color: Theme.textSoft
            font.family: Theme.fontBody
            font.pixelSize: 10
        }
    }
}
