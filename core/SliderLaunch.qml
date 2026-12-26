pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    readonly property var icons: ["code", "work", "headphones", "sports_esports", "terminal", "public", "folder_open", "palette"]
    readonly property var colors: [Theme.pink, Theme.gold, Theme.lime, Theme.purple]
    readonly property var defaults: [
        {label: tr("开发", "Develop"), icon: 0, color: 0, apps: "com.microsoft.VSCode,Alacritty", ws: 0, dnd: false},
        {label: tr("办公", "Work"), icon: 1, color: 1, apps: "firefox,org.kde.dolphin", ws: 0, dnd: false},
        {label: tr("影音", "Media"), icon: 2, color: 2, apps: "@media", ws: 0, dnd: false},
        {label: tr("游戏", "Game"), icon: 3, color: 3, apps: "@game", ws: 0, dnd: false}
    ]
    readonly property var tracks: {
        let saved = []
        try { saved = JSON.parse(Settings.sliderTracks || "[]") } catch (_) {}
        return defaults.map((d,i) => Object.assign({},d, saved?.[i] || {}))
    }
    function tr(c,e) { return I18n.english ? e : c }
    function edit(index, key, value) {
        const copy = tracks.map(t => Object.assign({}, t))
        copy[index][key] = value
        Settings.sliderTracks = JSON.stringify(copy)
    }
    property int editIndex: 0
    property var pending: null
    property string target: ""
    function run(index) {
        const track = tracks[index]
        wait.stop()
        pending = null
        if (track.ws > 0) {
            const ws = Compositor.workspaces.find(w => w.idx === track.ws && (!w.output || w.output === Compositor.focusedMonitor))
            if (!ws) {
                UIState.showToast(track.label, tr("找不到工作区 ", "Workspace unavailable ") + track.ws, "warning")
                return
            }
            if (!ws.focused) {
                target = String(ws.id)
                pending = track
                wait.restart()
                Compositor.switchWorkspace(ws.id)
                return
            }
        }
        launch(track)
    }
    Timer {
        id: wait
        interval: 80
        repeat: true
        property int count: 0
        onRunningChanged: count = 0
        onTriggered: {
            if (String(Compositor.activeWorkspace?.id) === root.target) {
                stop()
                root.launch(root.pending)
                root.pending = null
            } else if (++count > 24) {
                stop()
                UIState.showToast("Slider Launch", root.tr("切换工作区超时", "Workspace timeout"), "warning")
                root.pending = null
            }
        }
    }
    function launch(track) {
        if (track.dnd) Settings.dnd = true
        const missing = []
        const seen = new Set()
        const tokens = track.apps.split(",").map(s => s.trim()).filter(Boolean)
        for (const token of tokens) {
            if (token === "@media") { UIState.openOverlay("media"); continue }
            if (token === "@game") { if (!seen.has(token)) Game.launch(); seen.add(token); continue }
            const app = DesktopEntries.heuristicLookup(token)
                || DesktopEntries.applications.values.find(e => e.name.toLowerCase() === token.toLowerCase())
            if (!app) { missing.push(token); continue }
            if (seen.has(app.id)) continue
            seen.add(app.id)
            const running = [app.id, app.startupClass, token].map(id => Compositor.findApp(id)).find(Boolean)
            if (!running) app.execute()
            else if (tokens.length === 1 && !track.ws) Compositor.focusWindow(running.id)
        }
        if (missing.length) UIState.showToast(tr("未安装或 ID 未匹配","Unmatched apps"), missing.join(", "), "warning")
    }
}
