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

    Rectangle {
        id: panel
        x: Math.max(14, Math.min(parent.width - width - 14,
              UIState.overlayAnchorX >= 0 ? UIState.overlayAnchorX - width / 2 : parent.width / 2 - width / 2))
        y: Theme.barHeight
        width: 640
        height: Math.min(480, Math.max(300, Settings.mediaPanelHeight))
        // The media panel hangs directly from the top bar: square upper
        // corners, rounded lower corners.
        radius: 0
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Theme.corner(26)
        bottomRightRadius: Theme.corner(26)
        opacity: root.visible ? 1 : 0
        transform: Translate {
            y: root.visible ? 0 : -28
            Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }
        }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        color: "#f51a1523"
        border.width: 1
        border.color: "#2effffff"

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            z: -1
            onClicked: {}
        }

        Image {
            anchors.fill: parent
            source: MprisController.artUrl
            fillMode: Image.PreserveAspectCrop
            opacity: 0.16
            asynchronous: true
        }
        Rectangle {
            anchors.fill: parent
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: parent.bottomLeftRadius
            bottomRightRadius: parent.bottomRightRadius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00120e17" }
                GradientStop { position: 1.0; color: "#e6120e17" }
            }
        }

        Image {
            id: cover
            anchors.left: parent.left
            anchors.leftMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            readonly property real coverSize: Math.max(130, Math.min(210, panel.height - 160))
            width: coverSize
            height: coverSize
            source: MprisController.artUrl
            fillMode: Image.PreserveAspectCrop
            asynchronous: true

            Rectangle {
                anchors.fill: parent
                color: "#00000000"
                border.width: 1
                border.color: "#33ffffff"
            }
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
            height: 72
            color: "#0bffffff"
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
                    color: Theme.textFaint
                    font.family: Theme.fontBody
                    font.pixelSize: 9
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
            anchors.topMargin: 40
            spacing: 5

            Text {
                text: "NOW PLAYING"
                color: Theme.pinkLight
                font.family: Theme.fontDisplay
                font.pixelSize: 9
                font.letterSpacing: 1.6
            }
            Text {
                width: parent.width
                text: MprisController.title
                color: "#ffffffff"
                font.family: Theme.fontDisplay
                font.pixelSize: 22
                font.weight: Font.ExtraBold
                wrapMode: Text.WordWrap
                maximumLineCount: 2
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
                color: Theme.textFaint
                font.family: Theme.fontBody
                font.pixelSize: 8
                elide: Text.ElideRight
            }

            Item { width: 1; height: 16 }

            OsuSlider {
                width: parent.width
                value: MprisController.progress
                from: 0
                to: 1
                onMoved: value => MprisController.seek(value)
            }

            Row {
                width: parent.width
                Text {
                    text: MprisController.formatTime(MprisController.position)
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 9
                }
                Item { width: parent.width - 80; height: 1 }
                Text {
                    text: MprisController.formatTime(MprisController.length)
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 9
                }
            }

            Item { width: 1; height: 4 }

            Row {
                spacing: 8
                BarButton { icon: "skip_previous"; buttonSize: 34; iconSize: 19; onClicked: MprisController.previous() }
                BarButton { icon: MprisController.playing ? "pause" : "play_arrow"; buttonSize: 42; iconSize: 23; onClicked: MprisController.toggle() }
                BarButton { icon: "skip_next"; buttonSize: 34; iconSize: 19; onClicked: MprisController.next() }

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
