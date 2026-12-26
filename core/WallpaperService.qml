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
        status = "loading"
        Backend.request({op:"wallpapers",path:dir})
    }
    onDirectoryChanged: scan()
    Component.onCompleted: scan()
    Connections {
        target: Backend
        function onWallpapers(result) {
            if (result.path !== root.resolvedDirectory()) return
            root.customBackgrounds = (result.items || []).map(path => {
                const name = path.split("/").pop()
                return {src:root.fileUrlFor(path),name:name,name_en:name,
                        sub:"CUSTOM WALLPAPER",tone:"#0b1424",custom:true}
            })
            root.status = !result.items ? "error" : root.count ? "ready" : "empty"
        }
    }
}
