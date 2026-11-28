pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

Singleton {
    id: root

    property int revision: 0

    readonly property var hyprToplevels: Hyprland.toplevels ? Hyprland.toplevels.values : []
    readonly property var waylandToplevels: ToplevelManager.toplevels ? ToplevelManager.toplevels.values : []

    function sourceFor(window) {
        if (!window) return null;
        var id = String(window.id || "").toLowerCase();
        if (id.length > 0) {
            for (var i = 0; i < hyprToplevels.length; ++i) {
                var t = hyprToplevels[i];
                if (t && String(t.address || "").toLowerCase() === id)
                    return t.wayland || null;
            }
        }
        // niri / generic Wayland fallback: match the best available metadata.
        var app = String(window.appId || "").toLowerCase();
        var title = String(window.title || "");
        for (var j = 0; j < waylandToplevels.length; ++j) {
            var w = waylandToplevels[j];
            if (!w) continue;
            if (String(w.appId || "").toLowerCase() === app
                    && String(w.title || "") === title)
                return w;
        }
        return null;
    }

    Timer {
        interval: 600
        running: true
        repeat: true
        onTriggered: root.revision++
    }
}
