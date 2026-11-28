pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool powered: false
    property bool discovering: false
    property bool busy: false
    property string error: ""
    property var devices: []
    property bool initialized: false

    readonly property int connectedCount: {
        var n = 0;
        for (var i = 0; i < devices.length; ++i)
            if (devices[i].connected) n++;
        return n;
    }
    readonly property string summary: {
        if (!powered) return I18n.t("蓝牙已关闭");
        if (connectedCount > 0) return connectedCount + " " + I18n.t("个设备已连接");
        return I18n.t("未连接设备");
    }
    readonly property string icon: powered ? "bluetooth" : "bluetooth_disabled"

    function refresh() {
        if (!listProc.running)
            listProc.running = true;
    }

    function setEnabled(value) {
        if (busy) return;
        busy = true;
        actionProc.command = ["bluetoothctl", "power", value ? "on" : "off"];
        actionProc.running = true;
    }

    function scan() {
        if (!powered || busy) return;
        busy = true;
        discovering = true;
        scanProc.running = true;
        scanTimer.restart();
    }

    function toggleDevice(dev) {
        if (!dev || busy) return;
        busy = true;
        error = "";
        actionProc.command = ["bluetoothctl", dev.connected ? "disconnect" : "connect", dev.mac];
        actionProc.running = true;
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 9000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Timer {
        id: scanTimer
        interval: 12000
        repeat: false
        onTriggered: {
            root.discovering = false;
            root.busy = false;
            root.refresh();
        }
    }

    Timer {
        id: refreshAfter
        interval: 1100
        repeat: false
        onTriggered: root.refresh()
    }

    Process {
        id: listProc
        environment: ({ "LC_ALL": "C", "LANG": "C" })
        command: ["bash", "-c", "echo POWER; bluetoothctl show 2>/dev/null | awk -F': ' '/Powered:/{print $2; exit}'; echo DISCOVERING; bluetoothctl show 2>/dev/null | awk -F': ' '/Discovering:/{print $2; exit}'; echo DEVICES; bluetoothctl devices 2>/dev/null | while read -r _ mac name; do c=$(bluetoothctl info \"$mac\" 2>/dev/null | awk -F': ' '/Connected:/{print $2; exit}'); p=$(bluetoothctl info \"$mac\" 2>/dev/null | awk -F': ' '/Paired:/{print $2; exit}'); echo \"$mac|$c|$p|$name\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                var mode = "";
                var list = [];
                var lines = text.split("\n");
                for (var i = 0; i < lines.length; ++i) {
                    var line = lines[i].trim();
                    if (line === "POWER") { mode = "power"; continue; }
                    if (line === "DISCOVERING") { mode = "discovering"; continue; }
                    if (line === "DEVICES") { mode = "devices"; continue; }
                    if (!line) continue;
                    if (mode === "power") {
                        root.powered = line === "yes";
                    } else if (mode === "discovering") {
                        root.discovering = line === "yes";
                    } else if (mode === "devices") {
                        var parts = line.split("|");
                        if (parts.length < 4) continue;
                        var name = parts.slice(3).join("|");
                        if (!name) name = parts[0];
                        list.push({
                            "mac": parts[0],
                            "connected": parts[1] === "yes",
                            "paired": parts[2] === "yes",
                            "name": name
                        });
                    }
                }
                list.sort(function(a, b) {
                    if (a.connected !== b.connected) return a.connected ? -1 : 1;
                    if (a.paired !== b.paired) return a.paired ? -1 : 1;
                    return a.name.localeCompare(b.name);
                });
                root.devices = list;
                root.initialized = true;
            }
        }
        stderr: StdioCollector { id: listErr }
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0 && listErr.text.trim().length > 0)
                root.error = listErr.text.trim();
        }
    }

    Process {
        id: actionProc
        environment: ({ "LC_ALL": "C", "LANG": "C" })
        stdout: StdioCollector { id: actionOut }
        stderr: StdioCollector { id: actionErr }
        onExited: {
            root.busy = false;
            if (exitCode !== 0) {
                var msg = actionErr.text.trim() || actionOut.text.trim();
                root.error = msg;
                UIState.showToast(I18n.t("蓝牙"), msg.split("\n")[0] || I18n.t("操作失败"), "bluetooth_disabled");
            }
            refreshAfter.restart();
        }
    }

    Process {
        id: scanProc
        environment: ({ "LC_ALL": "C", "LANG": "C" })
        command: ["bluetoothctl", "--timeout", "10", "scan", "on"]
        onExited: {
            root.discovering = false;
            root.busy = false;
            root.refresh();
        }
    }
}
