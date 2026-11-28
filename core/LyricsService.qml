pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string status: "idle"       // idle | loading | ready | empty | error
    property var lines: []
    property int currentIndex: -1
    property string currentLine: ""
    property string nextLine: ""
    property string source: ""
    property string lastQuery: ""

    readonly property bool hasLyrics: lines.length > 0

    function schedule() {
        if (!MprisController.hasPlayer || MprisController.title === "未在播放") {
            clear();
            return;
        }
        debounce.restart();
    }

    function clear() {
        status = "idle";
        lines = [];
        currentIndex = -1;
        currentLine = "";
        nextLine = "";
        source = "";
        lastQuery = "";
    }

    function fetch() {
        if (!MprisController.hasPlayer) return;
        var title = MprisController.title || "";
        var artist = MprisController.artist || "";
        var key = artist + "|" + title;
        if (key === lastQuery && (status === "loading" || status === "ready" || status === "empty"))
            return;
        lastQuery = key;
        status = "loading";
        source = "local";
        localProc.command = ["bash", "-c",
            "title=\"$1\"; artist=\"$2\"; dir=\"$HOME/.config/osu-pop/lyrics\"; [ -d \"$dir\" ] || exit 1; " +
            "for f in \"$dir\"/*.lrc \"$dir\"/*.LRC; do [ -f \"$f\" ] || continue; b=$(basename \"$f\"); " +
            "case \"$b\" in *\"$title\"*|*\"$artist\"*) cat \"$f\"; exit 0;; esac; done; exit 1",
            "_", title, artist];
        localProc.running = true;
    }

    function parseLrc(text) {
        var out = [];
        var raw = String(text || "").split("\n");
        for (var i = 0; i < raw.length; ++i) {
            var line = raw[i].trim();
            if (!line) continue;
            var re = /\[(\d{1,2}):(\d{2})(?:[.:](\d{1,3}))?\]/g;
            var m;
            var times = [];
            while ((m = re.exec(line)) !== null) {
                var ms = m[3] ? parseInt(m[3]) : 0;
                if (m[3] && m[3].length === 2) ms *= 10;
                times.push(parseInt(m[1]) * 60 + parseInt(m[2]) + ms / 1000);
            }
            var body = line.replace(re, "").trim();
            if (!body) continue;
            if (times.length === 0) {
                out.push({ "time": -1, "text": body });
            } else {
                for (var j = 0; j < times.length; ++j)
                    out.push({ "time": times[j], "text": body });
            }
        }
        out.sort(function(a, b) { return a.time - b.time; });
        // Drop metadata tags that survived as text.
        var cleaned = [];
        for (var k = 0; k < out.length; ++k) {
            if (out[k].time < 0 && /^\[[a-z]+:/i.test(out[k].text)) continue;
            cleaned.push(out[k]);
        }
        return cleaned;
    }

    function parseOnline(text) {
        try {
            var obj = JSON.parse(text);
            if (obj.syncedLyrics && obj.syncedLyrics.length > 0) {
                lines = parseLrc(obj.syncedLyrics);
                source = "LRCLIB";
            } else if (obj.plainLyrics && obj.plainLyrics.length > 0) {
                var parts = obj.plainLyrics.split("\n");
                var plain = [];
                for (var i = 0; i < parts.length; ++i) {
                    if (parts[i].trim().length > 0)
                        plain.push({ "time": -1, "text": parts[i].trim() });
                }
                lines = plain;
                source = "LRCLIB";
            } else {
                lines = [];
            }
        } catch (e) {
            lines = [];
        }
        status = lines.length > 0 ? "ready" : "empty";
        updateCurrent(true);
    }

    function updateCurrent(force) {
        if (lines.length === 0) {
            currentIndex = -1;
            currentLine = "";
            nextLine = "";
            return;
        }
        if (lines[0].time < 0) {
            currentIndex = 0;
            currentLine = lines[0].text;
            nextLine = lines.length > 1 ? lines[1].text : "";
            return;
        }
        var pos = MprisController.position || 0;
        var idx = -1;
        for (var i = 0; i < lines.length; ++i) {
            if (lines[i].time <= pos + 0.15) idx = i;
            else break;
        }
        currentIndex = idx;
        currentLine = idx >= 0 ? lines[idx].text : "";
        nextLine = idx + 1 < lines.length ? lines[idx + 1].text : "";
    }

    Connections {
        target: MprisController
        function onTitleChanged() { root.schedule(); }
        function onArtistChanged() { root.schedule(); }
        function onHasPlayerChanged() { root.schedule(); }
    }

    Timer {
        id: debounce
        interval: 500
        repeat: false
        onTriggered: root.fetch()
    }

    Timer {
        interval: 220
        running: MprisController.playing && root.lines.length > 0
        repeat: true
        onTriggered: root.updateCurrent(false)
    }

    Process {
        id: localProc
        stdout: StdioCollector { id: localOut }
        stderr: StdioCollector { id: localErr }
        onExited: function(exitCode, exitStatus) {
            if (exitCode === 0 && localOut.text.trim().length > 0) {
                root.lines = root.parseLrc(localOut.text);
                root.source = "本地 LRC";
                root.status = root.lines.length > 0 ? "ready" : "empty";
                root.updateCurrent(true);
                return;
            }
            root.source = "LRCLIB";
            onlineProc.command = ["curl", "-sG", "--max-time", "8",
                "--data-urlencode", "track_name=" + MprisController.title,
                "--data-urlencode", "artist_name=" + MprisController.artist,
                "https://lrclib.net/api/get"];
            onlineProc.running = true;
        }
    }

    Process {
        id: onlineProc
        stdout: StdioCollector { id: onlineOut }
        stderr: StdioCollector { id: onlineErr }
        onExited: function(exitCode, exitStatus) {
            if (exitCode === 0 && onlineOut.text.trim().length > 0) {
                root.parseOnline(onlineOut.text);
            } else {
                root.lines = [];
                root.status = "empty";
                root.currentLine = "";
                root.nextLine = "";
            }
        }
    }
}
