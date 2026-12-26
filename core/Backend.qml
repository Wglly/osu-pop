pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var desktop: ({})
    property var resources: ({})
    property var network: ({})
    signal dropResult(var result)
    signal wallpapers(var result)
    signal created(var result)
    signal matches(var result)
    signal connected()
    property var pending: []

    function request(data) {
        const line = JSON.stringify(data) + "\n"
        if (worker.running) worker.write(line)
        else pending.push(line)
    }
    function receive(line) {
        const msg = JSON.parse(line)
        switch (msg.topic) {
        case "desktop": desktop = msg.data; break
        case "resources": resources = msg.data; break
        case "network": network = msg.data; break
        case "drop":
            if (msg.data.token === "task") {
                if (msg.data.error || msg.data.message) UIState.showToast("Drop Circle",msg.data.error || msg.data.message,msg.data.error ? "error" : "check")
            } else dropResult(msg.data)
            break
        case "wallpapers": wallpapers(msg.data); break
        case "created": created(msg.data); break
        case "matches": matches(msg.data); break
        case "error": UIState.showToast("Desktop IPC", msg.data, "error"); break
        }
    }
    Process {
        id: worker
        command: [Quickshell.env("OSU_POP_BIN") || "", "serve"]
        stdinEnabled: true
        running: true
        stdout: SplitParser { onRead: line => root.receive(line) }
        onStarted: {
            for (const line of root.pending) worker.write(line)
            root.pending = []
            root.connected()
        }
        onExited: retry.restart()
    }
    Timer { id: retry; interval: 2000; onTriggered: worker.running = true }
}
