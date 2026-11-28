pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool active: false

    function toggle() {
        active = !active;
        UIState.showToast(
            active ? I18n.t("保持唤醒已开启") : I18n.t("保持唤醒已关闭"),
            active ? I18n.t("系统不会因空闲而休眠。") : I18n.t("空闲休眠已恢复。"),
            "coffee");
    }

    Process {
        id: inhibitor
        command: ["systemd-inhibit", "--what=idle:sleep",
            "--who=osu-pop", "--why=Keep awake", "--mode=block",
            "sleep", "infinity"]
        running: root.active
        stderr: StdioCollector { id: errOut }
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0 && root.active) {
                root.active = false;
                UIState.showToast(I18n.t("保持唤醒失败"),
                    errOut.text.trim() || ("systemd-inhibit exit " + exitCode), "error");
            }
        }
    }
}
