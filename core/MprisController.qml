pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    property var player: null
    property string title: "未在播放"
    property string artist: "osu! desktop shell"
    property string album: ""
    property string artUrl: ""
    property string identity: ""
    property bool playing: false
    property real position: 0
    property real length: 0
    property real volume: Settings.musicVolume
    property bool volumeSupported: false
    property bool hasPlayer: false
    property real lastVolume: -1

    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    function refresh() {
        var values = Mpris.players.values;
        var chosen = null;
        for (var i = 0; i < values.length; ++i) {
            if (values[i].playbackState === MprisPlaybackState.Playing) {
                chosen = values[i];
                break;
            }
        }
        if (!chosen && values.length > 0)
            chosen = values[0];

        if (chosen !== root.player) {
            root.player = chosen;
            root.lastVolume = -1;
        }

        root.hasPlayer = chosen !== null;
        if (!chosen) {
            root.playing = false;
            root.title = I18n.t("未在播放");
            root.artist = "osu! desktop shell";
            root.album = "";
            root.artUrl = Theme.avatar;
            root.identity = "";
            root.position = 0;
            root.length = 0;
            root.volume = Settings.musicVolume;
            root.volumeSupported = false;
            return;
        }

        root.playing = chosen.playbackState === MprisPlaybackState.Playing;
        root.title = chosen.trackTitle || I18n.t("未知曲目");
        root.artist = chosen.trackArtist || chosen.identity || I18n.t("未知藝術家");
        root.album = chosen.trackAlbum || "";
        root.identity = chosen.identity || "";
        root.artUrl = chosen.trackArtUrl || Theme.avatar;
        root.position = chosen.position || 0;
        root.length = chosen.length || 0;
        root.volumeSupported = chosen.volumeSupported;
        if (chosen.volumeSupported) {
            var v = Math.max(0, Math.min(1, chosen.volume));
            root.volume = v;
            if (root.lastVolume >= 0 && Math.abs(v - root.lastVolume) > 0.015 && root.initialized)
                UIState.flashVolume("music");
            root.lastVolume = v;
        }
    }

    property bool initialized: false

    function toggle() {
        if (!player) return;
        player.togglePlaying();
        refreshSoon.restart();
    }

    function next() {
        if (!player || !player.canGoNext) return;
        player.next();
        refreshSoon.restart();
    }

    function previous() {
        if (!player || !player.canGoPrevious) return;
        player.previous();
        refreshSoon.restart();
    }

    function seek(fraction) {
        if (!player || !player.canSeek || length <= 0) return;
        player.position = Math.max(0, Math.min(1, fraction)) * length;
        root.position = player.position;
    }

    function setVolume(value) {
        var v = Math.max(0, Math.min(1, value));
        root.volume = v;
        if (player && player.volumeSupported)
            player.volume = v;
        else
            Settings.musicVolume = v;
        root.lastVolume = v;
        UIState.flashVolume("music");
    }

    function adjustVolume(delta) {
        setVolume(root.volume + delta);
    }

    function formatTime(seconds) {
        if (!isFinite(seconds) || seconds < 0) seconds = 0;
        var total = Math.floor(seconds);
        var m = Math.floor(total / 60);
        var s = total % 60;
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    Timer {
        interval: 900
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        id: refreshSoon
        interval: 150
        repeat: false
        onTriggered: root.refresh()
    }

    Timer {
        interval: 900
        running: true
        repeat: false
        onTriggered: root.initialized = true
    }
}
