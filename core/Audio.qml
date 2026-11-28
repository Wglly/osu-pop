pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property bool ready: Pipewire.ready && sink !== null && audio !== null
    readonly property real volume: audio ? Math.max(0, Math.min(1, audio.volume)) : 0
    readonly property bool muted: audio ? audio.muted : false
    readonly property string deviceName: sink ? (sink.nickname || sink.description || "Default output") : "No output"

    property bool initialized: false
    property real lastAnnounced: -1

    function setVolume(value) {
        if (!audio) return;
        var v = Math.max(0, Math.min(1, value));
        audio.volume = v;
        UIState.flashVolume("master");
    }

    function adjust(delta) {
        setVolume(root.volume + delta);
    }

    function toggleMute() {
        if (!audio) return;
        audio.muted = !audio.muted;
        UIState.flashVolume("master");
    }

    function mute() {
        if (audio) audio.muted = true;
    }

    onVolumeChanged: {
        if (!initialized || !audio) return;
        if (Math.abs(root.volume - lastAnnounced) < 0.002) return;
        lastAnnounced = root.volume;
        if (!UIState.suppressOsd)
            UIState.flashVolume("master");
    }

    onMutedChanged: {
        if (initialized && !UIState.suppressOsd)
            UIState.flashVolume("master");
    }

    Component.onCompleted: initTimer.start()

    Timer {
        id: initTimer
        interval: 900
        running: true
        repeat: false
        onTriggered: {
            root.initialized = true;
            root.lastAnnounced = root.volume;
        }
    }

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }
}
