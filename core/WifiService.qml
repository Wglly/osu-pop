pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property bool radioEnabled: !!Backend.network.radio
    property bool busy: false
    property bool scanning: false
    readonly property string activeSsid: Backend.network.kind === "wifi" ? Backend.network.name : ""
    readonly property int activeSignal: online ? Backend.network.signal : 0
    property string error: ""
    readonly property var networks: Backend.network.items || []
    readonly property bool initialized: Backend.network.radio !== undefined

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
        Backend.request({op:"network"})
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
        command: ["nmcli", "dev", "wifi", "rescan"]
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
