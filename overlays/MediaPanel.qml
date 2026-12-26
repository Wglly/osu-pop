import QtQuick
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    focus: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            UIState.closeOverlay();
            event.accepted = true;
        }
    }

    PanelSurface {
        id: panel
        preferredWidth: 640
        height: Math.min(480, Math.max(300, Settings.mediaPanelHeight))
        centered: true

        Image {
            id: cover
            anchors.left: parent.left
            anchors.leftMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -34
            readonly property real coverSize: Math.max(130, Math.min(210, panel.height - 160))
            width: coverSize
            height: coverSize
            source: MprisController.hasPlayer ? MprisController.artUrl : Theme.logo
            fillMode: Image.PreserveAspectCrop
            asynchronous: true

        }

        BarButton {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: 16
            anchors.rightMargin: 16
            icon: "close"
            tooltip: I18n.t("关闭")
            onClicked: UIState.closeOverlay()
        }

        Rectangle {
            id: lyricStrip
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 60
            anchors.margins: 12
            radius: Theme.corner(18)
            color: Theme.panelFlat
            border.width: 1
            border.color: "#18ffffff"

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.right: parent.right
                anchors.rightMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text {
                    width: parent.width
                    text: !MprisController.hasPlayer
                        ? I18n.t("播放音乐后显示歌词")
                        : (LyricsService.currentLine.length > 0
                            ? LyricsService.currentLine
                            : (LyricsService.status === "empty" ? "暂无歌词 · 将 .lrc 放入 ~/.config/osu-pop/lyrics" : "歌词载入中…"))
                    color: LyricsService.currentLine.length > 0 ? Theme.pinkLight : Theme.textMuted
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: LyricsService.nextLine.length > 0 ? LyricsService.nextLine : (LyricsService.source.length > 0 ? "歌词来源：" + LyricsService.source : "")
                    color: Theme.textMuted
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
        }

        Column {
            anchors.left: cover.right
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.top: parent.top
            anchors.topMargin: Math.max(12, (panel.height - 272) / 2)
            spacing: 3

            Text {
                text: MprisController.playing ? "NOW PLAYING" : "MEDIA"
                color: Theme.pinkLight
                font.family: Theme.fontDisplay
                font.pixelSize: 11
                font.letterSpacing: 1.6
            }
            Text {
                width: parent.width
                text: MprisController.title
                rightPadding: 34
                color: "#ffffffff"
                font.family: Theme.fontDisplay
                font.pixelSize: 22
                font.weight: Font.ExtraBold
                wrapMode: Text.WordWrap
                maximumLineCount: 1
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: MprisController.artist + (MprisController.album.length > 0 ? "  ·  " + MprisController.album : "")
                color: Theme.textMuted
                font.family: Theme.fontBody
                font.pixelSize: 10
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                visible: MprisController.mediaApp.length > 0 || MprisController.mediaFileName.length > 0
                text: (MprisController.mediaApp.length > 0 ? MprisController.mediaApp : I18n.t("未知媒体"))
                    + (MprisController.mediaFileName.length > 0 ? "  ·  " + MprisController.mediaFileName : "")
                color: Theme.textMuted
                font.family: Theme.fontBody
                font.pixelSize: 10
                elide: Text.ElideRight
            }

            Item { width: 1; height: 3 }

            OsuSlider {
                width: parent.width
                enabledSlider: !!MprisController.player && MprisController.player.canSeek
                value: MprisController.progress
                from: 0
                to: 1
                onMoved: value => MprisController.seek(value)
            }

            Row {
                width: parent.width
                Text {
                    id: elapsed
                    text: MprisController.formatTime(MprisController.position)
                    color: Theme.textMuted
                    font.family: Theme.fontDisplay
                    font.pixelSize: 11
                }
                Item { width: parent.width - elapsed.width - total.width; height: 1 }
                Text {
                    id: total
                    text: MprisController.formatTime(MprisController.length)
                    color: Theme.textMuted
                    font.family: Theme.fontDisplay
                    font.pixelSize: 11
                }
            }

            Item { width: 1; height: 4 }

            Row {
                spacing: 8
                enabled: MprisController.hasPlayer
                opacity: enabled ? 1 : 0.55
                BarButton { anchors.verticalCenter: parent.verticalCenter; icon: "skip_previous"; buttonSize: 34; iconSize: 19; onClicked: MprisController.previous() }
                BarButton { icon: MprisController.playing ? "pause" : "play_arrow"; buttonSize: 42; iconSize: 23; active: true; onClicked: MprisController.toggle() }
                BarButton { anchors.verticalCenter: parent.verticalCenter; icon: "skip_next"; buttonSize: 34; iconSize: 19; onClicked: MprisController.next() }

                Item { width: 8; height: 1 }

                OsuSlider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 120
                    value: MprisController.volume
                    onMoved: value => MprisController.setVolume(value)
                }
                Symbol {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "volume_up"
                    size: 16
                    color: Theme.textMuted
                }
            }
        }
    }
}
