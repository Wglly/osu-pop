pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery ? battery.isLaptopBattery : false
    readonly property real batteryLevel: battery ? Math.max(0, Math.min(1, battery.percentage)) : 0
    readonly property int batteryPercent: Math.round(root.batteryLevel * 100)
    readonly property bool charging: battery ? (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.PendingCharge) : false
    readonly property bool plugged: charging || (battery ? battery.state === UPowerDeviceState.FullyCharged : false)
    readonly property string batteryIcon: charging ? "battery_charging_full" : (batteryPercent > 85 ? "battery_full" : (batteryPercent > 60 ? "battery_5_bar" : (batteryPercent > 35 ? "battery_3_bar" : (batteryPercent > 12 ? "battery_2_bar" : "battery_alert"))))

    property string networkType: Backend.network.kind || "offline"
    property string networkName: Backend.network.name || ""
    property int networkSignal: Backend.network.signal || 0
    readonly property bool online: networkType !== "offline"
    readonly property string networkIcon: networkType === "wifi" ? (networkSignal > 70 ? "wifi" : (networkSignal > 40 ? "network_wifi_2_bar" : "network_wifi_1_bar")) : (networkType === "wired" ? "lan" : "wifi_off")

    property real brightness: 0.5
    property bool brightnessReady: false
    property int osdBrightnessToken: 0

    property string sessionDesktop: Quickshell.env("XDG_CURRENT_DESKTOP") || "Wayland"
    property string sessionType: Quickshell.env("XDG_SESSION_TYPE") || "wayland"

    function refreshBrightness() {
        if (!brightnessGet.running) brightnessGet.running = true;
    }

    function setBrightness(value) {
        var v = Math.max(0.05, Math.min(1, value));
        root.brightness = v;
        brightnessSet.command = ["brightnessctl", "set", Math.round(v * 100) + "%"];
        brightnessSet.running = true;
        UIState.flashVolume("brightness");
    }

    function adjustBrightness(delta) {
        setBrightness(root.brightness + delta);
    }

    Component.onCompleted: {
        WifiService.refresh();
        refreshBrightness();
    }

    Process {
        id: brightnessGet
        command: ["bash", "-c", "brightnessctl -m 2>/dev/null | awk -F, '{print $4}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                var raw = text.trim().replace("%", "");
                var p = parseInt(raw);
                if (!isNaN(p)) {
                    root.brightness = Math.max(0, Math.min(1, p / 100));
                    root.brightnessReady = true;
                }
            }
        }
    }

    Process { id: brightnessSet }
}
