import QtQuick
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    focus: true

    readonly property string pending: PowerService.pendingAction
    readonly property var actions: PowerService.visibleActions()

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            PowerService.cancel();
            UIState.closeOverlay();
            event.accepted = true;
        } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                   && PowerService.pendingAction !== "") {
            PowerService.execute();
            UIState.closeOverlay();
            event.accepted = true;
        }
    }

    onVisibleChanged: {
        if (!visible)
            PowerService.cancel();
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: 500
        height: PowerService.pendingAction !== "" ? 330 : 430
        radius: Theme.corner(26)
        color: Theme.panel
        border.width: 1
        border.color: "#33ffffff"

        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            z: -1
            onClicked: {}
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#14ffffff" }
                GradientStop { position: 1.0; color: "#08000000" }
            }
        }

        Column {
            anchors.top: parent.top
            anchors.topMargin: 26
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 30
            anchors.rightMargin: 30
            spacing: 6

            Row {
                width: parent.width
                spacing: 12

                IconBadge {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 42
                    iconSize: 22
                    icon: PowerService.pendingAction !== "" ? PowerService.icon(PowerService.pendingAction) : "power_settings_new"
                    borderColor: Theme.line
                    fillColor: "#16ffffff"
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 56
                    spacing: 1
                    Text {
                        text: PowerService.pendingAction !== "" ? I18n.t("确认电源操作") : I18n.t("电源")
                        color: Theme.text
                        font.family: Theme.fontDisplay
                        font.pixelSize: 22
                        font.weight: Font.ExtraBold
                    }
                    Text {
                        text: PowerService.pendingAction !== ""
                            ? I18n.t("请再次确认。会话或电源状态可能立即改变。")
                            : I18n.t("会话操作与系统电源控制。")
                        color: Theme.textMuted
                        font.family: Theme.fontBody
                        font.pixelSize: 10
                    }
                }
            }
        }

        Column {
            visible: PowerService.pendingAction === ""
            anchors.top: parent.top
            anchors.topMargin: 94
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 30
            anchors.rightMargin: 30
            spacing: 7

            Repeater {
                model: root.actions
                delegate: OsuButton {
                    required property string modelData
                    width: parent.width
                    height: 40
                    text: PowerService.label(modelData)
                    icon: PowerService.icon(modelData)
                    outlined: true
                    fontSize: 11
                    onClicked: {
                        Sound.select();
                        if (Settings.powerConfirm) {
                            PowerService.request(modelData);
                        } else {
                            PowerService.request(modelData);
                            PowerService.execute();
                            UIState.closeOverlay();
                        }
                    }
                }
            }

            Text {
                visible: root.actions.length === 0
                width: parent.width
                text: I18n.t("所有电源操作均已关闭。可在 设置 → 系统 → 电源设置 中启用。")
                color: Theme.textFaint
                wrapMode: Text.WordWrap
                font.family: Theme.fontBody
                font.pixelSize: 10
            }
        }

        Column {
            visible: PowerService.pendingAction !== ""
            anchors.top: parent.top
            anchors.topMargin: 112
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 30
            anchors.rightMargin: 30
            spacing: 12

            Text {
                width: parent.width
                text: PowerService.pendingAction !== ""
                    ? PowerService.description(PowerService.pendingAction) : ""
                color: Theme.textMuted
                wrapMode: Text.WordWrap
                font.family: Theme.fontBody
                font.pixelSize: 11
            }

            Rectangle {
                width: parent.width
                height: 1
                color: "#1fffffff"
            }

            Text {
                text: PowerService.pendingAction !== ""
                    ? PowerService.label(PowerService.pendingAction) : ""
                color: Theme.exitPink
                font.family: Theme.fontDisplay
                font.pixelSize: 14
                font.weight: Font.Bold
            }
        }

        Row {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 24
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10

            OsuButton {
                text: I18n.t("取消")
                icon: "arrow_back"
                outlined: true
                width: 140
                onClicked: {
                    if (PowerService.pendingAction === "")
                        UIState.closeOverlay();
                    else
                        PowerService.cancel();
                }
            }

            OsuButton {
                visible: PowerService.pendingAction !== ""
                text: I18n.t("确认执行")
                icon: "check"
                accent: Theme.exitPink
                width: 170
                textColor: "#ff1a1420"
                onClicked: {
                    PowerService.execute();
                    UIState.closeOverlay();
                }
            }
        }
    }
}
