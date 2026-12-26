import QtQuick
import Quickshell.Widgets
import "../core"

ClippingRectangle {
    id: disc
    anchors.centerIn: parent
    height: width
    radius: width / 2
    color: Theme.panelOpaque
    readonly property bool spinning: Vinyl.live && Settings.centerAlbumArt
    property string retained: ""
    readonly property string current: Settings.centerAlbumArt && MprisController.playing ? MprisController.coverUrl : ""
    onCurrentChanged: if (current) retained = current
    opacity: current && cover.status === Image.Ready ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { enabled: Vinyl.enabled && !Settings.reduceMotion; Glide { profile: "SlowEffects" } }
    RotationAnimator on rotation {
        from: 0; to: 360; duration: 26000
        loops: Animation.Infinite
        running: disc.visible && disc.spinning && !Settings.reduceMotion
    }
    Image {
        id: cover
        anchors.fill: parent
        source: disc.current || (disc.visible ? disc.retained : "")
        asynchronous: true
        sourceSize: Qt.size(768, 768)
        fillMode: Image.PreserveAspectCrop
        smooth: true
        mipmap: true
    }
    Repeater {
        model: Vinyl.live ? 6 : 0
        Rectangle {
            required property int index
            anchors.centerIn: parent
            width: disc.width - 7 - index * 6; height: width; radius: width/2
            color: "transparent"; border.color: "#42ffffff"
        }
    }
    Rectangle {
        visible: Vinyl.live
        anchors.centerIn: parent
        width: disc.width * 0.085; height: width; radius: width/2
        color: Theme.ink; border.width: 4; border.color: Vinyl.accent
    }
}
