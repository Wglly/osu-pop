pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../core"

Item {
    id: root
    property bool overlay: false
    property real triggerX: width/2
    property bool armed: false
    property bool waiting: false
    property string token
    property string value
    property string kind
    property double bytes
    readonly property bool ready: kind.length > 0
    readonly property var choices: {
        const tr = SliderLaunch.tr
        const options = []
        function add(id, icon, cn, en) { options.push({id:id,icon:icon,label:tr(cn,en)}) }
        if (kind === "text") {
            add("note","edit_note","存为便签","Save note")
            add("copy","content_copy","复制","Copy")
            add("search","search","网页搜索","Web search")
        } else if (kind === "app") {
            add("pin","keep","固定到 Dock","Pin to Dock")
            add("copy","content_copy","复制路径","Copy path")
            add("workflow","route","加入工作流","Add to track")
        } else if (kind) {
            if (kind === "image") add("wall","wallpaper","设为壁纸","Wallpaper")
            if (kind === "folder") add("terminal","terminal","打开终端","Terminal")
            if (kind === "audio") add("queue","queue_music","加入歌单","Playlist")
            if (kind === "archive") add("extract","archive","解压到…","Extract to…")
            add("open",kind === "audio" ? "play_arrow" : "open_in_new",kind === "audio" ? "播放" : "打开",kind === "audio" ? "Play" : "Open")
            add("copy","content_copy","复制路径","Copy path")
            add("info","info","文件信息","Details")
        }
        return options
    }
    function clear() {
        armed = false
        waiting = false
        kind = ""
        value = ""
        token = ""
        expire.stop()
    }
    function dismiss() {
        clear()
        if (overlay) UIState.closeOverlay()
    }
    onVisibleChanged: if (!visible) clear()
    function inspect(event) {
        const list = event.urls || []
        if (list.length > 1) return false
        if (list.length === 1) {
            const uri = String(list[0])
            if (!uri.startsWith("file:///")) return false
            try { value = decodeURIComponent(uri.substring(7)) } catch (_) { return false }
            token = String(Date.now())+"-"+Math.random()
            Backend.request({op:"drop", action:"inspect", value:value, token:token})
            return true
        }
        const text = event.text || ""
        if (!text.trim() || text.length > 16384) return false
        value = text
        kind = "text"
        return true
    }
    Connections {
        target: Backend
        function onDropResult(data) {
            if (!root.token || root.token !== data.token) return
            if (data.error) {
                UIState.showToast("Drop Circle",data.error,"error")
                root.dismiss()
                return
            }
            root.kind = data.kind
            root.value = data.path
            root.bytes = data.size
        }
    }
    function apply(index) {
        if (index < 0 || !ready) { dismiss(); return }
        const action = choices[index].id
        const path = value
        const size = bytes
        const type = kind
        dismiss()
        Sound.select()
        if (action === "wall") {
            Settings.dropWallpaper = WallpaperService.fileUrlFor(path)
            Settings.setActiveBackgroundIndex(Theme.backgrounds.length - 1)
        } else if (action === "open") Quickshell.execDetached(["xdg-open",path])
        else if (action === "copy") Quickshell.execDetached(["wl-copy","--",path])
        else if (action === "search") Quickshell.execDetached(["xdg-open","https://duckduckgo.com/?q="+encodeURIComponent(path)])
        else if (action === "info") UIState.showToast(path.split("/").pop(), type+"  ·  "+size+" B","info")
        else if (action === "pin" || action === "workflow") {
            const id = path.split("/").pop().slice(0,-8)
            const app = DesktopEntries.applications.values.find(e => e.id === id)
            if (!app || id.includes(",")) {
                UIState.showToast("Drop Circle", SliderLaunch.tr("仅接受已安装的应用","Installed applications only"), "warning")
                return
            }
            if (action === "pin") {
                if (!Settings.dockPinned.split(",").includes(id))
                    Settings.dockPinned = [Settings.dockPinned,id].filter(Boolean).join(",")
            } else {
                const i = SliderLaunch.editIndex
                const apps = SliderLaunch.tracks[i].apps.split(",").map(s => s.trim()).filter(Boolean)
                if (!apps.includes(id)) SliderLaunch.edit(i,"apps",apps.concat(id).join(","))
                UIState.showToast(SliderLaunch.tracks[i].label,app.name,"route")
            }
        } else Backend.request({op:"drop",action:action,value:path,token:"task"})
    }
    Timer { id: expire; interval: 18000; onTriggered: root.dismiss() }
    DropArea {
        anchors.fill: parent
        enabled: !root.waiting
        function hover(event) {
            if (!root.armed && (root.overlay || Math.hypot(event.x-root.triggerX,event.y-height/2) < 155*wheel.unit)) {
                root.armed = true
                root.inspect(event)
            }
            if (root.armed) wheel.selectAt(event.x,event.y)
        }
        onEntered: event => hover(event)
        onPositionChanged: event => hover(event)
        onExited: if (!root.waiting) root.clear()
        onDropped: event => {
            if (!root.armed || !(event.supportedActions & Qt.CopyAction)) {
                event.accepted = false
                root.dismiss()
                return
            }
            if (!root.ready && !root.token && !root.inspect(event)) {
                event.accepted = false
                UIState.showToast("Drop Circle",SliderLaunch.tr("请拖入单个本地文件或短文本","Drop one local file or short text"),"warning")
                root.dismiss()
                return
            }
            event.accept(Qt.CopyAction)
            const hit = wheel.selectAt(event.x,event.y)
            if (hit >= 0) root.apply(hit)
            else if (Math.hypot(event.x-wheel.cx,event.y-wheel.cy) <= 108*wheel.unit) {
                root.waiting = true
                expire.restart()
            } else root.dismiss()
        }
    }
    ActionWheel {
        id: wheel
        anchors.fill: parent
        cx: Math.max(300*unit,Math.min(width - 300*unit,root.triggerX))
        visible: root.armed || root.overlay
        clickMode: root.waiting
        actions: root.choices
        heading: "Drop Circle"
        detail: root.ready ? (root.kind === "text" ? SliderLaunch.tr("文本","Text") : root.value.split("/").pop())
                           : SliderLaunch.tr("拖入单个文件或文本","Drop a file or text")
    }
    MouseArea {
        anchors.fill: parent
        visible: root.waiting
        hoverEnabled: true
        onPositionChanged: event => wheel.selectAt(event.x,event.y)
        onClicked: event => root.apply(wheel.selectAt(event.x,event.y))
    }
}
