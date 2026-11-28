import QtQuick
import "../core"
import "../components"

Column {
    id: root

    width: parent ? parent.width : 600
    spacing: 10

    Text {
        text: I18n.t("电源设置")
        color: Theme.text
        font.family: Theme.fontDisplay
        font.pixelSize: 18
        font.weight: Font.ExtraBold
    }

    Text {
        width: parent.width
        text: I18n.t("配置快速设置中的电源菜单。所有会话与电源操作默认需要确认后才会执行。")
        color: Theme.textMuted
        font.family: Theme.fontBody
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    SettingRow {
        width: parent.width
        icon: "lock"
        title: I18n.t("锁定屏幕")
        description: I18n.t("在电源菜单中显示锁定操作。")
        ToggleSwitch {
            checked: Settings.powerShowLock
            onToggled: value => Settings.powerShowLock = value
        }
    }

    SettingRow {
        width: parent.width
        icon: "logout"
        title: I18n.t("注销")
        description: I18n.t("在电源菜单中显示注销当前会话。")
        ToggleSwitch {
            checked: Settings.powerShowLogout
            onToggled: value => Settings.powerShowLogout = value
        }
    }

    SettingRow {
        width: parent.width
        icon: "bedtime"
        title: I18n.t("挂起")
        description: I18n.t("在电源菜单中显示系统挂起。")
        ToggleSwitch {
            checked: Settings.powerShowSuspend
            onToggled: value => Settings.powerShowSuspend = value
        }
    }

    SettingRow {
        width: parent.width
        icon: "restart_alt"
        title: I18n.t("重启")
        description: I18n.t("在电源菜单中显示重启。")
        ToggleSwitch {
            checked: Settings.powerShowReboot
            onToggled: value => Settings.powerShowReboot = value
        }
    }

    SettingRow {
        width: parent.width
        icon: "power_settings_new"
        title: I18n.t("关机")
        description: I18n.t("在电源菜单中显示关机。")
        ToggleSwitch {
            checked: Settings.powerShowShutdown
            onToggled: value => Settings.powerShowShutdown = value
        }
    }

    SettingRow {
        width: parent.width
        icon: "verified_user"
        title: I18n.t("执行前确认")
        description: I18n.t("关闭后点击电源菜单中的操作会立即执行。")
        ToggleSwitch {
            checked: Settings.powerConfirm
            onToggled: value => Settings.powerConfirm = value
        }
    }

    SettingRow {
        width: parent.width
        icon: "bolt"
        title: I18n.t("快速设置电源按钮")
        description: I18n.t("在快速设置面板底部显示电源入口。")
        ToggleSwitch {
            checked: Settings.powerQuickButton
            onToggled: value => Settings.powerQuickButton = value
        }
    }

    OsuButton {
        text: I18n.t("打开电源菜单")
        icon: "power_settings_new"
        accent: Theme.exitPink
        textColor: "#ff1a1420"
        height: 38
        onClicked: UIState.openOverlay("power")
    }
}
