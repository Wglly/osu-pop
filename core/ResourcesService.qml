pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int cpu: 0
    property int mem: 0
    property int uptimeSeconds: 0
    property var processes: []
    property bool ready: false

    readonly property string uptime: {
        var total = Math.max(0, uptimeSeconds);
        var d = Math.floor(total / 86400);
        var h = Math.floor((total % 86400) / 3600);
        var m = Math.floor((total % 3600) / 60);
        if (d > 0) return d + " 天 " + h + " 小时";
        if (h > 0) return h + " 小时 " + m + " 分";
        return m + " 分";
    }

    function refresh() {
        if (!proc.running)
            proc.running = true;
        if (!psProc.running)
            psProc.running = true;
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 3500
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Process {
        id: proc
        environment: ({ "LC_ALL": "C", "LANG": "C" })
        command: ["bash", "-c", "top -bn1 | awk '/Cpu/ { for(i=1;i<=NF;i++) if($i==\"id,\") idle=$(i-1) } /MiB Mem/ { for(i=1;i<=NF;i++){ if($i==\"used,\") used=$(i-1); if($i==\"total,\") total=$(i-1) } } END { printf \"%.0f|%.0f\", 100-idle, (used/total)*100 }'; awk '{printf \"|%d\\n\", $1}' /proc/uptime"]
        stdout: StdioCollector {
            onStreamFinished: {
                var p = text.trim().split("|");
                var c = parseInt(p[0]);
                var m = parseInt(p[1]);
                if (!isNaN(c)) root.cpu = Math.max(0, Math.min(100, c));
                if (!isNaN(m)) root.mem = Math.max(0, Math.min(100, m));
                var u = parseInt(p[2]);
                if (!isNaN(u)) root.uptimeSeconds = u;
                root.ready = true;
            }
        }
    }

    Process {
        id: psProc
        environment: ({ "LC_ALL": "C", "LANG": "C" })
        command: ["bash", "-c", "ps -eo pid=,comm=,%cpu=,%mem= --sort=-%cpu | head -7"]
        stdout: StdioCollector {
            onStreamFinished: {
                var out = [];
                var lines = text.trim().split("\n");
                for (var i = 0; i < lines.length; ++i) {
                    var parts = lines[i].trim().split(/\s+/);
                    if (parts.length < 4) continue;
                    out.push({
                        "pid": parts[0],
                        "name": parts[1],
                        "cpu": parseFloat(parts[2]) || 0,
                        "mem": parseFloat(parts[3]) || 0
                    });
                }
                root.processes = out;
            }
        }
    }
}
