pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int cpu: Backend.resources.cpu || 0
    property int mem: Backend.resources.mem || 0
    property int uptimeSeconds: Backend.resources.uptime || 0
    property var processes: Backend.resources.processes || []
    property bool ready: Backend.resources.cpu !== undefined

    readonly property string uptime: {
        var total = Math.max(0, uptimeSeconds);
        var d = Math.floor(total / 86400);
        var h = Math.floor((total % 86400) / 3600);
        var m = Math.floor((total % 3600) / 60);
        if (d > 0) return d + " 天 " + h + " 小时";
        if (h > 0) return h + " 小时 " + m + " 分";
        return m + " 分";
    }

}
