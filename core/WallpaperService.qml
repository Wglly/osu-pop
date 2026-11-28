pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property string directory: ""
    property var customBackgrounds: []
    property string status: "empty" // empty | loading | ready | error

    readonly property int count: customBackgrounds.length

    function resolvedDirectory() {
        var p = String(directory || "").trim();
        if (!p) return "";
        if (p.indexOf("~/") === 0)
            p = (Quickshell.env("HOME") || "") + p.substring(1);
        return p;
    }

    function fileUrlFor(path) {
        var parts = String(path).split("/");
        for (var i = 0; i < parts.length; ++i)
            parts[i] = encodeURIComponent(parts[i]);
        return "file://" + parts.join("/");
    }

    function scan() {
        var dir = resolvedDirectory();
        if (!dir) {
            customBackgrounds = [];
            status = "empty";
            return;
        }
        if (scanner.running)
            scanner.running = false;
        status = "loading";
        scanner.command = ["bash", "-c",
            "dir=\"$1\"; [ -n \"$dir\" ] || exit 0; [ -d \"$dir\" ] || exit 4; "
            + "find \"$dir\" -maxdepth 1 -type f \\( "
            + "-iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.bmp' -o -iname '*.gif' -o -iname '*.avif' -o -iname '*.svg' "
            + "\\) -print0 | sort -z | tr '\\0' '\\n'",
            "_", dir];
        scanner.running = true;
    }

    onDirectoryChanged: scan()
    Component.onCompleted: scan()

    Process {
        id: scanner
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = String(text).split("\n");
                var out = [];
                for (var i = 0; i < lines.length; ++i) {
                    var path = lines[i].trim();
                    if (!path) continue;
                    var slash = path.lastIndexOf("/");
                    var name = slash >= 0 ? path.substring(slash + 1) : path;
                    out.push({
                        "src": root.fileUrlFor(path),
                        "name": name,
                        "name_en": name,
                        "sub": "CUSTOM WALLPAPER",
                        "tone": "#0b1424",
                        "custom": true
                    });
                }
                root.customBackgrounds = out;
                root.status = out.length > 0 ? "ready" : "empty";
            }
        }
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0 && root.status === "loading")
                root.status = "error";
        }
    }
}
