pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string name: detectCompositor()
    readonly property bool isNiri: name === "niri"
    readonly property bool isHyprland: name === "hyprland"
    readonly property string label: isNiri ? "niri" : (isHyprland ? "Hyprland" : "Wayland")

    property var workspaces: []
    property var windows: []
    property var focusedWindow: null
    property var activeWorkspace: null
    property string focusedMonitor: ""
    property int revision: 0
    property var hyprMonitors: []
    property string activeAddress: ""
    property int hyprActiveWorkspaceId: -1

    readonly property int windowCount: windows.length
    readonly property bool hasWindows: windows.length > 0
    readonly property var focusedWorkspaceWindows: {
        var wsid = isHyprland && hyprActiveWorkspaceId >= 0
            ? hyprActiveWorkspaceId
            : (activeWorkspace ? activeWorkspace.id : -1);
        if (wsid < 0) return [];
        var out = [];
        for (var i = 0; i < windows.length; ++i) {
            if (String(windows[i].workspaceId) === String(wsid)) out.push(windows[i]);
        }
        return out;
    }
    readonly property bool focusedWorkspaceHasWindows: focusedWorkspaceWindows.length > 0
    // On Hyprland the live active workspace decides whether the center bar
    // can be shown. This avoids a stale active-window result hiding the bar
    // after rapid window/workspace switching.
    readonly property bool centerBarAvailable: {
        if (isHyprland) {
            if (focusedWorkspaceHasWindows)
                return false;
            return hyprActiveWorkspaceId >= 0 || focusedWindow === null;
        }
        return focusedWindow === null && !focusedWorkspaceHasWindows;
    }

    function detectCompositor() {
        var sig = Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || "";
        if (sig.length > 0) return "hyprland";
        var sock = Quickshell.env("NIRI_SOCKET") || "";
        if (sock.length > 0) return "niri";
        var desktop = ((Quickshell.env("XDG_CURRENT_DESKTOP") || "") + " " + (Quickshell.env("XDG_SESSION_DESKTOP") || "")).toLowerCase();
        if (desktop.indexOf("hyprland") >= 0) return "hyprland";
        if (desktop.indexOf("niri") >= 0) return "niri";
        return "unknown";
    }

    function normalizeNiriWindow(w) {
        return {
            "id": String(w.id),
            "title": w.title || "",
            "appId": w.app_id || "",
            "workspaceId": w.workspace_id,
            "focused": w.is_focused === true,
            "urgent": w.is_urgent === true,
            "floating": w.is_floating === true,
            "width": w.layout && w.layout.window_size ? w.layout.window_size[0] : 0,
            "height": w.layout && w.layout.window_size ? w.layout.window_size[1] : 0
        };
    }

    function normalizeHyprWindow(w) {
        return {
            "id": String(w.address || ""),
            "title": w.title || "",
            "appId": w.class || "",
            "workspaceId": w.workspace ? w.workspace.id : -1,
            "focused": w.focusHistoryID === 0,
            "urgent": w.urgent === true,
            "floating": w.floating === true,
            "width": w.size ? w.size[0] : 0,
            "height": w.size ? w.size[1] : 0
        };
    }

    function normalizeWorkspace(w) {
        var active = w.is_active === true || w.is_focused === true || w.active === true;
        var focused = w.is_focused === true;
        var label = w.idx !== undefined ? w.idx : (w.name || w.id);
        return {
            "id": w.id,
            "idx": label,
            "name": w.name || String(label),
            "output": w.output || w.monitor || "",
            "active": active,
            "focused": focused,
            "urgent": w.is_urgent === true || w.urgent === true
        };
    }

    function sameWindows(a, b) {
        if (!a || !b || a.length !== b.length) return false;
        for (var i = 0; i < a.length; ++i) {
            var x = a[i], y = b[i];
            if (String(x.id) !== String(y.id)
                    || x.title !== y.title
                    || x.appId !== y.appId
                    || String(x.workspaceId) !== String(y.workspaceId)
                    || x.focused !== y.focused
                    || x.urgent !== y.urgent
                    || x.floating !== y.floating
                    || x.width !== y.width
                    || x.height !== y.height)
                return false;
        }
        return true;
    }

    function sameWorkspaces(a, b) {
        if (!a || !b || a.length !== b.length) return false;
        for (var i = 0; i < a.length; ++i) {
            var x = a[i], y = b[i];
            if (String(x.id) !== String(y.id)
                    || String(x.idx) !== String(y.idx)
                    || x.name !== y.name
                    || x.output !== y.output
                    || x.active !== y.active
                    || x.focused !== y.focused
                    || x.urgent !== y.urgent)
                return false;
        }
        return true;
    }

    function applyNiriWorkspaces(list) {
        var out = [];
        var active = null;
        for (var i = 0; i < list.length; ++i) {
            var ws = normalizeWorkspace(list[i]);
            out.push(ws);
            if (ws.focused || (list[i].is_focused === true)) {
                active = ws;
                root.focusedMonitor = ws.output;
            }
        }
        if (!active && out.length > 0) {
            for (var j = 0; j < out.length; ++j) {
                if (out[j].active) {
                    active = out[j];
                    root.focusedMonitor = active.output;
                    break;
                }
            }
        }
        out.sort(function(a, b) { return (a.idx || 0) - (b.idx || 0); });
        if (!sameWorkspaces(root.workspaces, out))
            root.workspaces = out;
        root.activeWorkspace = active;
        root.revision++;
    }

    function applyHyprWorkspaces(list) {
        var out = [];
        for (var i = 0; i < list.length; ++i) {
            var ws = normalizeWorkspace(list[i]);
            if (ws.id < 0) continue;
            out.push(ws);
        }
        out.sort(function(a, b) { return a.id - b.id; });
        if (!sameWorkspaces(root.workspaces, out))
            root.workspaces = out;
        applyHyprMonitors(root.hyprMonitors);
    }

    function applyHyprMonitors(list) {
        root.hyprMonitors = list || [];
        var active = null;
        var monitor = "";
        for (var i = 0; i < root.hyprMonitors.length; ++i) {
            var m = root.hyprMonitors[i];
            if (m.focused === true) {
                monitor = m.name || "";
                if (m.activeWorkspace) {
                    active = {
                        "id": m.activeWorkspace.id,
                        "idx": m.activeWorkspace.id,
                        "name": m.activeWorkspace.name || String(m.activeWorkspace.id),
                        "output": monitor,
                        "active": true,
                        "focused": true,
                        "urgent": false
                    };
                }
                break;
            }
        }
        if (!active && root.workspaces.length > 0) {
            for (var j = 0; j < root.workspaces.length; ++j) {
                if (root.workspaces[j].active) {
                    active = root.workspaces[j];
                    monitor = active.output;
                    break;
                }
            }
        }
        root.focusedMonitor = monitor;
        root.activeWorkspace = active;
        if (active) {
            var updated = [];
            for (var k = 0; k < root.workspaces.length; ++k) {
                var item = root.workspaces[k];
                updated.push({
                    "id": item.id,
                    "idx": item.idx,
                    "name": item.name,
                    "output": item.output,
                    "active": item.id === active.id,
                    "focused": item.id === active.id,
                    "urgent": item.urgent
                });
            }
            if (!sameWorkspaces(root.workspaces, updated))
                root.workspaces = updated;
        }
        root.revision++;
    }

    function refresh() {
        if (!wsProc.running) wsProc.running = true;
        if (!winProc.running) winProc.running = true;
        if (isHyprland && !monProc.running) monProc.running = true;
        if (isHyprland && !activeProc.running) activeProc.running = true;
        if (isHyprland && !activeWsProc.running) activeWsProc.running = true;
    }

    function switchWorkspace(id) {
        if (isNiri)
            actionProc.command = ["niri", "msg", "action", "focus-workspace", String(id)];
        else if (isHyprland) {
            // Hyprland 0.57 uses the Lua dispatcher API, while older builds
            // accept the classic form. Try both without showing errors.
            actionProc.command = ["bash", "-c",
                "hyprctl dispatch workspace \"$1\" >/dev/null 2>&1 || "
                + "hyprctl dispatch \"hl.dsp.focus({ workspace = $1 })\" >/dev/null 2>&1",
                "_", String(id)];
        }
        else
            return;
        actionProc.running = true;
    }

    function focusWindow(id) {
        if (isNiri)
            actionProc.command = ["niri", "msg", "action", "focus-window", "--id", String(id)];
        else if (isHyprland)
            actionProc.command = ["hyprctl", "dispatch", "focuswindow", "address:" + String(id)];
        else
            return;
        actionProc.running = true;
    }

    function closeWindow(id) {
        if (isNiri)
            actionProc.command = ["niri", "msg", "action", "close-window", "--id", String(id)];
        else if (isHyprland)
            actionProc.command = ["hyprctl", "dispatch", "closewindow", "address:" + String(id)];
        else
            return;
        actionProc.running = true;
    }

    function moveWindowToWorkspace(windowId, workspaceId) {
        if (isNiri) {
            var reference = String(workspaceId);
            for (var i = 0; i < root.workspaces.length; ++i) {
                if (String(root.workspaces[i].id) === String(workspaceId)) {
                    reference = String(root.workspaces[i].idx ?? workspaceId);
                    break;
                }
            }
            actionProc.command = ["niri", "msg", "action", "move-window-to-workspace",
                "--window-id", String(windowId), reference];
        } else if (isHyprland) {
            // Hyprland 0.57 does not route the old movetoworkspacesilent
            // dispatcher through Lua. Focus the exact address, then use the
            // native window.move dispatcher.
            actionProc.command = ["bash", "-c",
                "addr=\"$1\"; ws=\"$2\"; "
                + "hyprctl dispatch \"hl.dsp.focus({ window = \\\"address:$addr\\\" })\" >/dev/null 2>&1; "
                + "hyprctl dispatch \"hl.dsp.window.move({ workspace = $ws })\" >/dev/null 2>&1",
                "_", String(windowId), String(workspaceId)];
        } else {
            return;
        }
        actionProc.running = true;
    }

    function focusApp(appId) {
        var needle = String(appId || "").toLowerCase();
        if (!needle) return false;
        for (var i = 0; i < root.windows.length; ++i) {
            if (String(root.windows[i].appId).toLowerCase() === needle) {
                focusWindow(root.windows[i].id);
                return true;
            }
        }
        return false;
    }

    function isAppRunning(appId) {
        var needle = String(appId || "").toLowerCase();
        if (!needle) return false;
        for (var i = 0; i < root.windows.length; ++i) {
            if (String(root.windows[i].appId).toLowerCase() === needle)
                return true;
        }
        return false;
    }

    Component.onCompleted: {
        refresh();
        if (root.isNiri)
            niriEvents.running = true;
    }

    Timer {
        interval: root.isHyprland ? 250 : 450
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: niriEvents
        command: ["niri", "msg", "-j", "event-stream"]
        stdout: SplitParser {
            onRead: line => {
                if (line.trim().length > 0)
                    eventRefresh.restart();
            }
        }
        onExited: {
            if (root.isNiri)
                eventRestart.restart();
        }
    }

    Timer {
        id: eventRefresh
        interval: 90
        repeat: false
        onTriggered: root.refresh()
    }

    Timer {
        id: eventRestart
        interval: 1200
        repeat: false
        onTriggered: {
            if (root.isNiri)
                niriEvents.running = true;
        }
    }

    Process {
        id: wsProc
        command: root.isNiri ? ["niri", "msg", "-j", "workspaces"] : ["hyprctl", "-j", "workspaces"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var list = JSON.parse(text);
                    if (root.isNiri) root.applyNiriWorkspaces(list);
                    else root.applyHyprWorkspaces(list);
                } catch (e) {
                    console.log("[osu-pop] workspace parse: " + e);
                }
            }
        }
    }

    Process {
        id: winProc
        command: root.isNiri ? ["niri", "msg", "-j", "windows"] : ["hyprctl", "-j", "clients"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var list = JSON.parse(text);
                    var out = [];
                    for (var i = 0; i < list.length; ++i) {
                        if (root.isNiri) out.push(root.normalizeNiriWindow(list[i]));
                        else out.push(root.normalizeHyprWindow(list[i]));
                    }
                    // Hyprland keeps focusHistoryID == 0 on the last focused
                    // client even after switching to a different workspace.
                    // That stale focus must not hide the osu-pop center bar on
                    // an otherwise empty workspace, so only treat a client as
                    // focused when it belongs to the active workspace.
                    var activeId = root.isHyprland && root.hyprActiveWorkspaceId >= 0
                        ? String(root.hyprActiveWorkspaceId)
                        : (root.activeWorkspace ? String(root.activeWorkspace.id) : "");
                    var focused = null;
                    for (var j = 0; j < out.length; ++j) {
                        if (root.isHyprland) {
                            // Prefer the compositor's actual active window. This
                            // is empty on an empty workspace even when another
                            // workspace still owns a focusHistoryID == 0 client.
                            out[j].focused = root.activeAddress.length > 0
                                && String(out[j].id) === root.activeAddress;
                        }
                        if (root.isHyprland && activeId.length > 0
                                && String(out[j].workspaceId) !== activeId) {
                            out[j].focused = false;
                        }
                        if (out[j].focused && focused === null)
                            focused = out[j];
                    }
                    if (!root.sameWindows(root.windows, out))
                        root.windows = out;
                    root.focusedWindow = focused;
                    root.revision++;
                } catch (e) {
                    console.log("[osu-pop] window parse: " + e);
                }
            }
        }
    }

    Process {
        id: activeProc
        command: ["hyprctl", "-j", "activewindow"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var j = JSON.parse(text);
                    root.activeAddress = j && j.address ? String(j.address) : "";
                } catch (e) {
                    root.activeAddress = "";
                }
            }
        }
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0)
                root.activeAddress = "";
        }
    }

    Process {
        id: activeWsProc
        command: ["hyprctl", "-j", "activeworkspace"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var j = JSON.parse(text);
                    root.hyprActiveWorkspaceId = j && j.id !== undefined ? Number(j.id) : -1;
                } catch (e) {
                    root.hyprActiveWorkspaceId = -1;
                }
            }
        }
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0)
                root.hyprActiveWorkspaceId = -1;
        }
    }

    Process {
        id: monProc
        command: ["hyprctl", "-j", "monitors"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.applyHyprMonitors(JSON.parse(text));
                } catch (e) {
                    console.log("[osu-pop] monitor parse: " + e);
                }
            }
        }
    }

    Process { id: actionProc }
}
