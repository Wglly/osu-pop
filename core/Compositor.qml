pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    readonly property var snapshot: Backend.desktop
    readonly property string name: snapshot.name || (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ? "hyprland" : Quickshell.env("NIRI_SOCKET") ? "niri" : "unknown")
    readonly property bool isNiri: name === "niri"
    readonly property bool isHyprland: name === "hyprland"
    readonly property string label: isNiri ? "niri" : isHyprland ? "Hyprland" : name === "kwin" ? "KWin" : "Wayland"
    readonly property var workspaces: snapshot.workspaces || []
    readonly property var windows: snapshot.windows || []
    readonly property var focusedWindow: snapshot.focusedWindow || null
    readonly property var activeWorkspace: snapshot.activeWorkspace || null
    readonly property string focusedMonitor: activeWorkspace?.output || ""
    readonly property bool focusedWorkspaceHasWindows: !!snapshot.occupied
    readonly property bool centerBarAvailable: !focusedWorkspaceHasWindows

    function switchWorkspace(id) { Backend.request({op:"switch",workspace:String(id)}) }
    function focusWindow(id) { Backend.request({op:"focus",id:String(id)}); return true }
    function closeWindow(id) { Backend.request({op:"close",id:String(id)}) }
    function moveWindowToWorkspace(id,ws) { Backend.request({op:"move",id:String(id),workspace:String(ws)}) }
    function findApp(id) {
        return id && windows.find(w => w.appId.toLowerCase() === String(id).toLowerCase())
    }
    function focusApp(id) {
        const win = findApp(id)
        if (!win) return false
        focusWindow(win.id)
        return true
    }
    function isAppRunning(id) { return !!findApp(id) }
}
