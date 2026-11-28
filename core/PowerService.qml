pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var actionOrder: ["lock", "logout", "suspend", "reboot", "shutdown"]
    property string pendingAction: ""

    function label(action) {
        if (action === "lock") return I18n.t("锁定屏幕");
        if (action === "logout") return I18n.t("注销当前会话");
        if (action === "suspend") return I18n.t("挂起");
        if (action === "reboot") return I18n.t("重启");
        if (action === "shutdown") return I18n.t("关机");
        return action;
    }

    function description(action) {
        if (action === "lock") return I18n.t("锁定当前桌面会话，不结束正在运行的应用。");
        if (action === "logout") return I18n.t("结束当前桌面会话，正在运行的应用会被关闭。");
        if (action === "suspend") return I18n.t("进入睡眠，唤醒后恢复当前会话。");
        if (action === "reboot") return I18n.t("重启计算机，未保存的工作可能丢失。");
        if (action === "shutdown") return I18n.t("关闭计算机，未保存的工作可能丢失。");
        return "";
    }

    function icon(action) {
        if (action === "lock") return "lock";
        if (action === "logout") return "logout";
        if (action === "suspend") return "bedtime";
        if (action === "reboot") return "restart_alt";
        if (action === "shutdown") return "power_settings_new";
        return "power_settings_new";
    }

    function enabled(action) {
        if (action === "lock") return Settings.powerShowLock;
        if (action === "logout") return Settings.powerShowLogout;
        if (action === "suspend") return Settings.powerShowSuspend;
        if (action === "reboot") return Settings.powerShowReboot;
        if (action === "shutdown") return Settings.powerShowShutdown;
        return false;
    }

    function visibleActions() {
        var out = [];
        for (var i = 0; i < actionOrder.length; ++i) {
            if (enabled(actionOrder[i]))
                out.push(actionOrder[i]);
        }
        return out;
    }

    function request(action) {
        if (!enabled(action)) return;
        pendingAction = action;
    }

    function cancel() {
        pendingAction = "";
    }

    function commandFor(action) {
        if (action === "lock")
            return ["loginctl", "lock-session"];
        if (action === "logout") {
            var sid = Quickshell.env("XDG_SESSION_ID") || "";
            if (sid.length > 0)
                return ["loginctl", "terminate-session", sid];
            var user = Quickshell.env("USER") || "";
            return user.length > 0 ? ["loginctl", "terminate-user", user] : [];
        }
        if (action === "suspend")
            return ["systemctl", "suspend"];
        if (action === "reboot")
            return ["systemctl", "reboot"];
        if (action === "shutdown")
            return ["systemctl", "poweroff"];
        return [];
    }

    function execute() {
        if (pendingAction === "") return;
        var command = commandFor(pendingAction);
        pendingAction = "";
        if (command.length > 0)
            Quickshell.execDetached(command);
    }
}
