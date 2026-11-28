pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../core"

Item {
    id: root

    width: 392
    height: stack.height

    Column {
        id: stack
        width: parent.width
        spacing: 9

        Repeater {
            model: Notifications.toasts
            delegate: Rectangle {
                id: toast
                required property var modelData

                width: stack.width
                height: 96
                radius: Theme.corner(16)
                color: "#f0211b28"
                border.width: 1
                border.color: "#3affffff"

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 4
                    radius: Theme.corner(2)
                    color: modelData.urgency === NotificationUrgency.Critical ? Theme.exitPink : Theme.pink
                }

                Image {
                    id: appIcon
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    anchors.top: parent.top
                    anchors.topMargin: 18
                    width: 36
                    height: 36
                    source: toast.modelData.appIcon ? Quickshell.iconPath(toast.modelData.appIcon, true) : ""
                    visible: source.length > 0 && status === Image.Ready
                    smooth: true
                }
                Rectangle {
                    anchors.fill: appIcon
                    visible: !appIcon.visible
                    radius: Theme.corner(10)
                    color: "#26ff66aa"
                    Symbol {
                        anchors.centerIn: parent
                        name: "notifications"
                        size: 19
                        color: Theme.pinkLight
                    }
                }

                Column {
                    anchors.left: appIcon.right
                    anchors.leftMargin: 14
                    anchors.right: parent.right
                    anchors.rightMargin: 30
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Text {
                        width: parent.width
                        text: toast.modelData.appName || "通知"
                        color: Theme.textMuted
                        font.family: Theme.fontDisplay
                        font.pixelSize: 9
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        text: toast.modelData.summary || ""
                        color: "#ffffffff"
                        font.family: Theme.fontDisplay
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        text: toast.modelData.body || ""
                        color: Theme.textMuted
                        font.family: Theme.fontBody
                        font.pixelSize: 10
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }

                Symbol {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.top: parent.top
                    anchors.topMargin: 12
                    name: "close"
                    size: 14
                    color: Theme.textMuted
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Notifications.dismissToast(toast.modelData)
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.rightMargin: 34
                    acceptedButtons: Qt.LeftButton
                    onClicked: {
                        Notifications.markRead();
                        UIState.openOverlay("notifications");
                    }
                }
            }
        }
    }
}
