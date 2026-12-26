pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import "../core"

Item {
    id: root

    implicitWidth: statusRow.implicitWidth
    implicitHeight: 44

    Row {
        id: statusRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Repeater {
                model: SystemTray.items
                delegate: Item {
                    id: trayDelegate
                    required property var modelData
                    required property int index
                    width: 28
                    height: 28
                    visible: index < 5
                    Image {
                        anchors.centerIn: parent
                        width: 17
                        height: 17
                        source: trayDelegate.modelData.icon ? Quickshell.iconPath(trayDelegate.modelData.icon, true) : ""
                        smooth: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: trayDelegate.modelData.activate()
                    }
                }
            }
        }

        Rectangle { width: 1; height: 21; color: "#1fffffff"; anchors.verticalCenter: parent.verticalCenter }

        BarButton {
            id: volumeButton
            anchors.verticalCenter: parent.verticalCenter
            icon: Audio.muted ? "volume_off" : "volume_up"
            tooltip: I18n.t("音量") + " " + Math.round(Audio.volume * 100) + "%"
            active: Audio.muted
            onClicked: UIState.openOverlayAt("quick", volumeButton)
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                onWheel: wheel => Audio.adjust(wheel.angleDelta.y > 0 ? 0.03 : -0.03)
            }
        }

        Item {
            width: 60
            height: 31
            anchors.verticalCenter: parent.verticalCenter
            Rectangle {
                anchors.fill: parent
                radius: Theme.corner(15)
                color: "#12ffffff"
            }
            Row {
                anchors.centerIn: parent
                spacing: 4
                Symbol {
                    anchors.verticalCenter: parent.verticalCenter
                    name: SystemStatus.batteryIcon
                    size: 16
                    color: SystemStatus.hasBattery && SystemStatus.batteryPercent < 15 ? Theme.exitPink : "#ffffffe6"
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: SystemStatus.hasBattery ? SystemStatus.batteryPercent + "%" : "AC"
                    color: Theme.textSoft
                    font.family: Theme.fontDisplay
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }
            MouseArea {
                id: batteryMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: UIState.openOverlayAt("quick", batteryMouse)
            }
        }
    }
}
