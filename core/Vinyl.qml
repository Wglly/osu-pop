pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    readonly property bool enabled: Settings.vinylMode > 0 && Settings.centerBarEnabled
    readonly property bool live: enabled && MprisController.playing
    readonly property bool seekable: !!MprisController.player?.canSeek && MprisController.length > 0
    readonly property string track: [MprisController.identity, MprisController.player?.metadata?.["mpris:trackid"], MprisController.title, MprisController.mediaFileUrl].join("|")
    readonly property color accent: palette.colors.length ? Theme.mix(palette.colors[0], Theme.pinkLight, 0.4) : Theme.pinkLight
    ColorQuantizer {
        id: palette
        source: root.live && Settings.vinylTint && Settings.centerAlbumArt ? MprisController.coverUrl : ""
        depth: 2
    }
    property real a: -1
    property real b: -1
    onTrackChanged: clear()
    onEnabledChanged: if (!enabled) clear()
    onSeekableChanged: if (!seekable) clear()
    function clear() { a = -1; b = -1 }
    function mark(fraction) {
        if (!seekable) return
        if (b >= 0) { clear(); return }
        if (a < 0) { a = fraction; return }
        if (Math.abs(fraction-a) * MprisController.length < 1) return
        b = Math.max(a, fraction)
        a = Math.min(a, fraction)
        MprisController.seek(a)
    }
    Timer {
        interval: 100; repeat: true
        running: root.live && root.seekable && root.b > root.a && root.a >= 0
        onTriggered: {
            const pos = MprisController.player.position / MprisController.length
            if (pos >= root.b || pos < root.a - 0.005) MprisController.seek(root.a)
        }
    }
}
