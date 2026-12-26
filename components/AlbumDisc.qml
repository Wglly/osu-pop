import QtQuick
import Quickshell.Widgets
import "../core"

ClippingRectangle {
    id: disc
    anchors.centerIn: parent
    height: width
    radius: width / 2
    color: Theme.panelOpaque
    visible: cover.status === Image.Ready && cover.source.toString().length > 0
    Image {
        id: cover
        anchors.fill: parent
        source: Settings.centerAlbumArt && MprisController.playing ? MprisController.coverUrl : ""
        asynchronous: true
        sourceSize: Qt.size(768, 768)
        fillMode: Image.PreserveAspectCrop
        smooth: true
        mipmap: true
    }
}
