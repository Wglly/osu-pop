import QtQuick
import Quickshell.Widgets
import "../core"

Rectangle {
    id: root
    required property string themeName
    readonly property bool selected: Settings.uiTheme === themeName
    readonly property bool standard: themeName === "osu"
    readonly property color ink: standard ? "#ff66aa" : "#72f2ff"
    height: 90
    radius: Theme.corner(20)
    color: Theme.panelFlat
    border.width: selected ? 2 : 1
    border.color: selected ? Theme.pink : Theme.line
    ClippingRectangle {
        anchors.fill: parent
        anchors.margins: 3
        radius: Math.max(0, root.radius - 3)
        color: Theme.panelFlat
        Image {
            anchors.fill: parent
            source: root.standard ? Theme.osuBackgrounds[0].src : Theme.inFalsusBackgrounds[0].src
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(512, 288)
            opacity: pointer.containsMouse ? 0.6 : 0.35
            Behavior on opacity { Glide { profile: "FastEffects" } }
        }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#de17131c" }
                GradientStop { position: 1.0; color: "#3317131c" }
            }
        }
    }
    Image {
        anchors.left: parent.left
        anchors.leftMargin: 17
        anchors.verticalCenter: parent.verticalCenter
        width: 51
        height: width
        source: root.standard ? Theme.assetUrl("images/osu-logo.png") : Theme.inFalsusLogo
        fillMode: Image.PreserveAspectFit
    }
    Text {
        x: 80
        anchors.verticalCenter: parent.verticalCenter
        text: root.standard ? "osu!" : "in-falsus"
        color: Theme.text
        font.family: Theme.fontDisplay
        font.pixelSize: 20
        font.weight: Font.ExtraBold
    }
    Symbol {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        name: root.selected ? "check_circle" : "radio_button_unchecked"
        size: 24
        color: root.selected ? root.ink : Theme.textSoft
    }
    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: { Sound.select(); Settings.uiTheme = root.themeName }
    }
}
