import QtQuick
import "../core"

Item {
    id: root

    readonly property bool iconStyle: Settings.mediaStyle === "icon"

    visible: Settings.showNowPlaying
    implicitWidth: visible ? (iconStyle ? 42 : 210) : 0
    implicitHeight: 44

    Item {
        anchors.fill: parent
        visible: !root.iconStyle

        Rectangle {
            id: pill
            anchors.verticalCenter: parent.verticalCenter
            width: 210
            height: 40
            radius: Theme.corner(20)
            color: MprisController.playing || UIState.overlay === "media" ? Theme.alpha(Theme.pink, 0.15) : Theme.panelFlat
            border.width: 1
            border.color: "#1effffff"

            Image {
                id: art
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 28
                height: 28
                source: MprisController.hasPlayer ? MprisController.artUrl : Theme.logo
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                layer.enabled: true
                layer.smooth: true
            }

            Column {
                anchors.left: art.right
                anchors.leftMargin: 8
                anchors.right: playButton.left
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0

                Text {
                    width: parent.width
                    text: MprisController.hasPlayer ? MprisController.title : I18n.t("未在播放")
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: LyricsService.currentLine.length > 0
                        ? LyricsService.currentLine
                        : (MprisController.hasPlayer ? MprisController.artist : I18n.t("点击打开播放器"))
                    color: LyricsService.currentLine.length > 0 ? "#aaff9ac8" : Theme.textMuted
                    font.family: Theme.fontBody
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }

            BarButton {
                id: playButton
                anchors.right: parent.right
                anchors.rightMargin: 3
                anchors.verticalCenter: parent.verticalCenter
                icon: MprisController.playing ? "pause" : "play_arrow"
                buttonSize: 28
                iconSize: 17
                onClicked: MprisController.toggle()
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: 38
                anchors.rightMargin: 38
                anchors.bottomMargin: 2
                height: 1.5
                radius: Theme.corner(1)
                color: "#1affffff"

                Rectangle {
                    width: parent.width * MprisController.progress
                    height: parent.height
                    radius: Theme.corner(1)
                    color: Theme.pink
                }
            }

            MouseArea {
                anchors.fill: parent
                anchors.rightMargin: 34
                acceptedButtons: Qt.LeftButton
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: UIState.openOverlayAt("media", pill)
            }
        }
    }

    Item {
        anchors.fill: parent
        visible: root.iconStyle

        BarButton {
            id: musicButton
            anchors.centerIn: parent
            icon: "music_note"
            tooltip: MprisController.hasPlayer ? MprisController.title : I18n.t("媒体控制")
            active: MprisController.playing
            iconSize: 22
            onClicked: UIState.openOverlayAt("media", musicButton)
        }

        Rectangle {
            visible: MprisController.playing
            width: 5
            height: 5
            radius: Theme.corner(3)
            color: Theme.pink
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.top: parent.top
            anchors.topMargin: 8
        }
    }
}
