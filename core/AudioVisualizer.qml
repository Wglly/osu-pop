pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string configPath: {
        var url = Qt.resolvedUrl("../assets/cava-osu.conf").toString();
        if (url.indexOf("file://") === 0)
            url = url.substring(7);
        return decodeURIComponent(url);
    }

    readonly property var silence: Array(16).fill(0)
    property var levels: silence
    property real beat: 0
    property real bassFloor: 0
    property bool active: false
    readonly property bool musicActive: Settings.audioVisualizer && !Settings.reduceMotion
        && MprisController.playing && active

    function reset() {
        levels = silence
        beat = bassFloor = 0
        active = false
        stale.stop()
    }

    function parseLine(line) {
        const parts = line.trim().split(";")
        if (parts.length < 16 || !Settings.audioVisualizer) return
        const gain = Math.max(0.5, Math.min(2.5, Settings.audioSensitivity))
        const next = []
        let bass = 0, power = 0, peak = 0
        for (let i = 0; i < 16; ++i) {
            const sample = Number(parts[i])
            if (!isFinite(sample)) return
            const v = Math.max(0, Math.min(1, sample * gain / 100))
            peak = Math.max(peak, v)
            next.push(Math.max(v, levels[i] * 0.81))
            if (i < 4) bass += v / 4
            power += v / 16
        }
        if (peak < 0.015 && !active) return
        levels = next
        if (peak >= 0.015) {
            active = true
            stale.restart()
        }
        // Emphasize bass transients with a fast attack and slower release.
        bassFloor += (bass - bassFloor) * 0.055
        const attack = Math.max(0, bass - bassFloor)
        const target = Math.min(1, bass * 0.52 + power * 0.20 + attack * 1.15)
        beat += (target - beat) * (target > beat ? 0.72 : 0.17)
    }

    Timer {
        id: stale
        interval: 260
        onTriggered: root.reset()
    }

    Process {
        id: cava
        command: ["cava", "-p", root.configPath]
        stdout: SplitParser { onRead: line => root.parseLine(line) }
        onExited: {
            root.reset()
            if (Settings.audioVisualizer) restartTimer.restart()
        }
    }

    Component.onCompleted: cava.running = Settings.audioVisualizer
    Connections {
        target: Settings
        function onAudioVisualizerChanged() {
            restartTimer.stop()
            cava.running = Settings.audioVisualizer
            if (!Settings.audioVisualizer) root.reset()
        }
    }

    Timer {
        id: restartTimer
        interval: 2500
        onTriggered: if (Settings.audioVisualizer && !cava.running) cava.running = true
    }
}
