pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.Notifications
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    focus: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            UIState.closeOverlay();
            event.accepted = true;
        }
    }

    onVisibleChanged: {
        if (visible)
            Notifications.markRead();
    }

    Rectangle {
        id: panel
        anchors.top: parent.top
        anchors.topMargin: Theme.barHeight
        anchors.right: parent.right
        anchors.rightMargin: 0
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 0
        width: 430
        radius: 0
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Theme.corner(24)
        bottomRightRadius: 0
        color: "#f51a1523"
        border.width: 1
        border.color: "#2effffff"
        opacity: root.visible ? 1 : 0
        transform: Translate {
            x: root.visible ? 0 : 448
            Behavior on x { NumberAnimation { duration: 420; easing.type: Easing.OutQuint } }
        }
        Behavior on opacity { NumberAnimation { duration: 220 } }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            z: -1
            onClicked: {}
        }

        InverseCorner {
            anchors.top: parent.top
            anchors.right: parent.right
            flipRight: true
        }
        InverseCorner {
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            flipRight: true
            flipBottom: true
        }

        Rectangle {
            anchors.fill: parent
            topLeftRadius: parent.topLeftRadius
            topRightRadius: parent.topRightRadius
            bottomLeftRadius: parent.bottomLeftRadius
            bottomRightRadius: parent.bottomRightRadius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#12ffffff" }
                GradientStop { position: 0.5; color: "#00ffffff" }
                GradientStop { position: 1.0; color: "#08000000" }
            }
        }

        Item {
            id: header
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 92

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("通知中心")
                color: "#ffffffff"
                font.family: Theme.fontDisplay
                font.pixelSize: 25
                font.weight: Font.ExtraBold
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 26
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 14
                text: "NOTIFICATIONS  ·  " + Notifications.history.length + " ITEMS"
                color: Theme.textFaint
                font.family: Theme.fontDisplay
                font.pixelSize: 8
                font.letterSpacing: 1.1
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                BarButton {
                    icon: Settings.dnd ? "notifications_off" : "notifications"
                    tooltip: Settings.dnd ? "关闭勿扰" : "开启勿扰"
                    active: Settings.dnd
                    onClicked: Settings.dnd = !Settings.dnd
                }
                BarButton {
                    icon: "delete_sweep"
                    tooltip: I18n.t("清空全部")
                    onClicked: Notifications.clearAll()
                }
                BarButton {
                    icon: "close"
                    tooltip: I18n.t("关闭")
                    onClicked: UIState.closeOverlay()
                }
            }
        }

        Rectangle { anchors.top: header.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: "#1affffff" }

        ListView {
            id: list
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 18
            anchors.topMargin: 18
            spacing: 9
            clip: true
            model: Notifications.history
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: Rectangle {
                id: item
                required property var modelData
                width: list.width
                height: 104
                radius: Theme.corner(15)
                color: "#12ffffff"
                border.width: 1
                border.color: "#1effffff"

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 3
                    radius: Theme.corner(2)
                    color: item.modelData.urgency === NotificationUrgency.Critical ? Theme.exitPink : Theme.pink
                }

                Image {
                    id: icon
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.top: parent.top
                    anchors.topMargin: 16
                    width: 32
                    height: 32
                    source: item.modelData.appIcon ? Quickshell.iconPath(item.modelData.appIcon, true) : ""
                    visible: source.length > 0 && status === Image.Ready
                    smooth: true
                }
                Rectangle {
                    anchors.fill: icon
                    visible: !icon.visible
                    radius: Theme.corner(9)
                    color: "#26ff66aa"
                    Symbol {
                        anchors.centerIn: parent
                        name: "notifications"
                        size: 17
                        color: Theme.pinkLight
                    }
                }

                Column {
                    anchors.left: icon.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 36
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Row {
                        width: parent.width
                        Text {
                            text: item.modelData.appName || "通知"
                            color: Theme.textFaint
                            font.family: Theme.fontDisplay
                            font.pixelSize: 8
                            font.weight: Font.Bold
                        }
                        Text {
                            text: "  ·  " + Notifications.urgencyLabel(item.modelData)
                            color: Theme.exitPink
                            font.family: Theme.fontDisplay
                            font.pixelSize: 8
                            visible: text.length > 3
                        }
                    }
                    Text {
                        width: parent.width
                        text: item.modelData.summary || ""
                        color: "#ffffffff"
                        font.family: Theme.fontDisplay
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        text: item.modelData.body || ""
                        color: Theme.textMuted
                        font.family: Theme.fontBody
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                }

                Symbol {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.top: parent.top
                    anchors.topMargin: 12
                    name: "close"
                    size: 15
                    color: Theme.textMuted
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Notifications.remove(item.modelData)
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: Notifications.history.length === 0
                text: I18n.t("暂时没有通知")
                color: Theme.textMuted
                font.family: Theme.fontDisplay
                font.pixelSize: 16
                font.weight: Font.DemiBold
            }
        }
    }
}
