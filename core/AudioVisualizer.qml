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

    property var levels: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    property real energy: 0
    property real bass: 0
    property real mid: 0
    property real treble: 0
    property bool active: false
    property bool enabled: Settings.audioVisualizer

    function parseLine(line) {
        var parts = line.trim().split(";");
        if (parts.length < 8)
            return;
        var out = [];
        var b = 0, m = 0, t = 0;
        var gain = Math.max(0.25, Math.min(3.0, Number(Settings.audioSensitivity) || 1.0));
        for (var i = 0; i < 16; ++i) {
            var v = i < parts.length ? parseFloat(parts[i]) : 0;
            if (!isFinite(v)) v = 0;
            v = Math.max(0, Math.min(1, (v / 100) * gain));
            out.push(v);
            if (i < 4) b += v;
            else if (i < 10) m += v;
            else t += v;
        }
        levels = out;
        bass = Math.min(1, b / 4);
        mid = Math.min(1, m / 6);
        treble = Math.min(1, t / 6);
        energy = Math.min(1, bass * 0.55 + mid * 0.30 + treble * 0.15);
        active = energy > 0.015;
    }

    Process {
        id: cava
        command: ["cava", "-p", root.configPath]
        running: root.enabled
        stdout: SplitParser {
            onRead: line => root.parseLine(line)
        }
        onExited: function(exitCode, exitStatus) {
            root.levels = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
            root.energy = 0;
            root.bass = 0;
            root.mid = 0;
            root.treble = 0;
            root.active = false;
            if (Settings.audioVisualizer)
                restartTimer.restart();
        }
    }

    Connections {
        target: Settings
        function onAudioVisualizerChanged() {
            root.enabled = Settings.audioVisualizer;
            if (!Settings.audioVisualizer)
                root.active = false;
        }
    }

    Timer {
        id: restartTimer
        interval: 2500
        repeat: false
        onTriggered: {
            if (Settings.audioVisualizer && !cava.running)
                root.enabled = true;
        }
    }
}
