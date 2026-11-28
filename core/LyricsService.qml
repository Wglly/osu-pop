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
        var album = MprisController.album || "";
        var app = MprisController.mediaApp || "";
        var appId = MprisController.mediaAppId || "";
        var file = MprisController.mediaFile || "";
        var fileBase = MprisController.mediaFileBase || "";
        var key = app + "|" + file + "|" + artist + "|" + album + "|" + title;
        if (key === lastQuery && (status === "loading" || status === "ready" || status === "empty"))
            return;
        lastQuery = key;
        status = "loading";
        source = "local";
        var script = [
            'file="$1"; base="$2"; app="$3"; appId="$4"; title="$5"; artist="$6"; dir="$HOME/.config/osu-pop/lyrics"',
            'if [ -n "$file" ] && [ -f "$file" ]; then',
            '  for side in "${file%.*}.lrc" "$file.lrc"; do',
            '    if [ -f "$side" ]; then printf "__MEDIA__\\n"; cat "$side"; exit 0; fi',
            '  done',
            'fi',
            '[ -d "$dir" ] || exit 1',
            'for f in "$dir"/*.lrc "$dir"/*/*.lrc; do',
            '  [ -f "$f" ] || continue; b=$(basename "$f"); b=${b%.*}',
            '  if [ -n "$base" ] && [ "${b,,}" = "${base,,}" ]; then printf "__MEDIA__\\n"; cat "$f"; exit 0; fi',
            'done',
            'if [ -n "$app" ] || [ -n "$appId" ]; then',
            '  for adir in "$dir/$app" "$dir/$appId"; do',
            '    [ -d "$adir" ] || continue',
            '    for f in "$adir"/*.lrc; do',
            '      [ -f "$f" ] || continue; b=$(basename "$f"); b=${b%.*}',
            '      if [ -n "$base" ] && [ "${b,,}" = "${base,,}" ]; then printf "__APP__\\n"; cat "$f"; exit 0; fi',
            '      if [ -n "$title" ] && [[ "${b,,}" == *"${title,,}"* ]]; then printf "__APP__\\n"; cat "$f"; exit 0; fi',
            '    done',
            '  done',
            'fi',
            'for f in "$dir"/*.lrc "$dir"/*/*.lrc; do',
            '  [ -f "$f" ] || continue; b=$(basename "$f"); b=${b%.*}',
            '  if [ -n "$title" ] && [[ "${b,,}" == *"${title,,}"* ]]; then printf "__LOCAL__\\n"; cat "$f"; exit 0; fi',
            '  if [ -n "$artist" ] && [[ "${b,,}" == *"${artist,,}"* ]]; then printf "__LOCAL__\\n"; cat "$f"; exit 0; fi',
            'done',
            'exit 1'
        ].join("\n");
        localProc.command = ["bash", "-c", script, "_", file, fileBase, app, appId, title, artist];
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
        function onMediaAppChanged() { root.schedule(); }
        function onMediaFileChanged() { root.schedule(); }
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
                var payload = localOut.text;
                var kind = "本地 LRC";
                if (payload.indexOf("__MEDIA__\n") === 0) {
                    payload = payload.substring("__MEDIA__\n".length);
                    kind = "本地 LRC · 媒体文件";
                } else if (payload.indexOf("__APP__\n") === 0) {
                    payload = payload.substring("__APP__\n".length);
                    kind = "本地 LRC · 媒体软件";
                } else if (payload.indexOf("__LOCAL__\n") === 0) {
                    payload = payload.substring("__LOCAL__\n".length);
                }
                root.lines = root.parseLrc(payload);
                root.source = kind
                    + (MprisController.mediaApp.length > 0 ? " · " + MprisController.mediaApp : "")
                    + (MprisController.mediaFileName.length > 0 ? " · " + MprisController.mediaFileName : "");
                root.status = root.lines.length > 0 ? "ready" : "empty";
                root.updateCurrent(true);
                return;
            }
            var args = ["curl", "-sG", "--max-time", "8",
                "--data-urlencode", "track_name=" + MprisController.title,
                "--data-urlencode", "artist_name=" + MprisController.artist];
            if (MprisController.album.length > 0)
                args.push("--data-urlencode", "album_name=" + MprisController.album);
            if (MprisController.length > 0)
                args.push("--data-urlencode", "duration=" + Math.round(MprisController.length));
            args.push("https://lrclib.net/api/get");
            onlineProc.command = args;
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
                root.source = "LRCLIB"
                    + (MprisController.mediaApp.length > 0 ? " · " + MprisController.mediaApp : "")
                    + (MprisController.mediaFileName.length > 0 ? " · " + MprisController.mediaFileName : "");
            } else {
                root.lines = [];
                root.status = "empty";
                root.currentLine = "";
                root.nextLine = "";
            }
        }
    }
}
