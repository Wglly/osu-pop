pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool radioEnabled: true
    property bool busy: false
    property bool scanning: false
    property string activeSsid: ""
    property int activeSignal: 0
    property string error: ""
    property var networks: []
    property bool initialized: false

    readonly property bool online: activeSsid.length > 0
    readonly property string summary: {
        if (!radioEnabled) return I18n.t("Wi-Fi 已关闭");
        if (activeSsid.length > 0) return activeSsid;
        return I18n.t("未连接");
    }
    readonly property string icon: {
        if (!radioEnabled) return "wifi_off";
        if (!online) return "wifi_find";
        if (activeSignal > 70) return "wifi";
        if (activeSignal > 40) return "network_wifi_2_bar";
        return "network_wifi_1_bar";
    }

    function refresh() {
        if (!listProc.running)
            listProc.running = true;
    }

    function setEnabled(value) {
        if (busy) return;
        busy = true;
        radioProc.command = ["nmcli", "radio", "wifi", value ? "on" : "off"];
        radioProc.running = true;
    }

    function rescan() {
        if (!radioEnabled || busy) return;
        busy = true;
        scanning = true;
        scanProc.running = true;
        scanEnd.restart();
    }

    function connectTo(ssid, password) {
        if (!ssid || busy) return;
        busy = true;
        error = "";
        if (password && password.length > 0) {
            connectProc.command = ["nmcli", "dev", "wifi", "connect", ssid, "password", password];
        } else {
            connectProc.command = ["nmcli", "dev", "wifi", "connect", ssid];
        }
        connectProc.running = true;
    }

    function toggleNetwork(net) {
        if (!net) return;
        if (net.active) {
            UIState.showToast("Wi-Fi", I18n.t("已连接到") + " " + net.ssid, "wifi");
            return;
        }
        if (net.security.length > 0 && !net.known && !net.open) {
            // The panel shows the password field for this case.
            return;
        }
        connectTo(net.ssid, "");
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 15000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Timer {
        id: scanEnd
        interval: 2600
        repeat: false
        onTriggered: {
            root.scanning = false;
            root.busy = false;
            root.refresh();
        }
    }

    Timer {
        id: refreshAfter
        interval: 900
        repeat: false
        onTriggered: root.refresh()
    }

    Process {
        id: listProc
        environment: ({ "LC_ALL": "C", "LANG": "C" })
        command: ["bash", "-c", "echo RADIO; nmcli radio wifi 2>/dev/null; echo KNOWN; nmcli -t -f NAME,TYPE connection show 2>/dev/null | awk -F: '$2==\"802-11-wireless\"{print $1}'; echo NETS; nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi 2>/dev/null | awk -F: 'BEGIN{FS=\":\"} $2!=\"\"{key=$2; sig=$3+0; act=($1==\"*\"); if(!(key in line) || act || (!active[key] && sig>best[key])){line[key]=$0; best[key]=sig; active[key]=act}} END{for(k in line) print line[k]}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                var mode = "";
                var known = ({});
                var found = [];
                var lines = text.split("\n");
                for (var i = 0; i < lines.length; ++i) {
                    var line = lines[i].trim();
                    if (line === "RADIO") { mode = "radio"; continue; }
                    if (line === "KNOWN") { mode = "known"; continue; }
                    if (line === "NETS") { mode = "nets"; continue; }
                    if (!line) continue;
                    if (mode === "radio") {
                        root.radioEnabled = line === "enabled";
                    } else if (mode === "known") {
                        known[line] = true;
                    } else if (mode === "nets") {
                        var parts = line.split(":");
                        if (parts.length < 4) continue;
                        var ssid = parts[1];
                        if (!ssid) continue;
                        var security = parts.slice(3).join(":");
                        found.push({
                            "ssid": ssid,
                            "signal": parseInt(parts[2] || "0"),
                            "security": security,
                            "active": parts[0].trim() === "*",
                            "known": known[ssid] === true,
                            "open": security === "" || security === "--"
                        });
                    }
                }
                found.sort(function(a, b) {
                    if (a.active !== b.active) return a.active ? -1 : 1;
                    return b.signal - a.signal;
                });
                root.networks = found;
                root.activeSsid = "";
                root.activeSignal = 0;
                for (var j = 0; j < found.length; ++j) {
                    if (found[j].active) {
                        root.activeSsid = found[j].ssid;
                        root.activeSignal = found[j].signal;
                        break;
                    }
                }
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
        id: radioProc
        environment: ({ "LC_ALL": "C", "LANG": "C" })
        onExited: {
            root.busy = false;
            refreshAfter.restart();
        }
    }

    Process {
        id: scanProc
        environment: ({ "LC_ALL": "C", "LANG": "C" })
        command: ["bash", "-c", "nmcli dev wifi rescan"]
        onExited: refreshAfter.restart()
    }

    Process {
        id: connectProc
        environment: ({ "LC_ALL": "C", "LANG": "C" })
        stdout: StdioCollector { id: connectOut }
        stderr: StdioCollector { id: connectErr }
        onExited: {
            root.busy = false;
            if (exitCode === 0) {
                root.error = "";
                UIState.showToast("Wi-Fi", I18n.t("已连接"), "wifi");
            } else {
                var msg = connectErr.text.trim();
                if (!msg) msg = connectOut.text.trim();
                root.error = msg;
                UIState.showToast(I18n.t("Wi-Fi 连接失败"), msg.split("\n")[0] || I18n.t("请重试"), "wifi_off");
            }
            refreshAfter.restart();
        }
    }
}
