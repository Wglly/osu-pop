import QtQuick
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

    Connections {
        target: UIState
        function onOverlayChanged() {
            if (UIState.overlay === "bluetooth")
                BluetoothService.refresh();
        }
    }

    Rectangle {
        id: panel
        x: Math.max(14, Math.min(parent.width - width - 14,
              UIState.overlayAnchorX >= 0 ? UIState.overlayAnchorX - width / 2 : parent.width - width - 18))
        y: Theme.barHeight + 8
        width: 420
        height: 500
        radius: Theme.corner(24)
        color: "#f51a1523"
        border.width: 1
        border.color: "#2effffff"
        opacity: root.visible ? 1 : 0
        transform: Translate {
            y: root.visible ? 0 : -24
            Behavior on y { NumberAnimation { duration: 280; easing.type: Easing.OutQuint } }
        }
        Behavior on opacity { NumberAnimation { duration: 180 } }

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
                GradientStop { position: 0.0; color: "#12ffffff" }
                GradientStop { position: 0.5; color: "#00ffffff" }
                GradientStop { position: 1.0; color: "#08000000" }
            }
        }

        Item {
            id: head
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 78

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                width: 38
                height: 38
                radius: Theme.corner(12)
                color: "#1fffffff"
                Symbol {
                    anchors.centerIn: parent
                    name: BluetoothService.icon
                    size: 21
                    color: BluetoothService.powered ? Theme.pinkLight : Theme.textSoft
                }
            }

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 70
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Text {
                    text: I18n.t("蓝牙")
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 18
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: BluetoothService.summary
                    color: BluetoothService.powered ? "#aaff9ac8" : Theme.textFaint
                    font.family: Theme.fontBody
                    font.pixelSize: 9
                }
            }

            ToggleSwitch {
                anchors.right: closeButton.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                checked: BluetoothService.powered
                onToggled: value => BluetoothService.setEnabled(value)
            }

            BarButton {
                id: closeButton
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                icon: "close"
                tooltip: I18n.t("关闭")
                buttonSize: 32
                iconSize: 18
                onClicked: UIState.closeOverlay()
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.top: head.bottom
            height: 1
            color: "#1affffff"
        }

        Row {
            id: tools
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.top: head.bottom
            anchors.topMargin: 13
            spacing: 8

            OsuButton {
                text: (BluetoothService.discovering) ? "扫描中…" : "扫描设备"
                icon: "bluetooth_searching"
                height: 34
                horizontalPadding: 12
                fontSize: 12
                enabledButton: BluetoothService.powered && !BluetoothService.busy
                onClicked: BluetoothService.scan()
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: BluetoothService.powered ? I18n.t("点击设备连接 / 断开") : I18n.t("蓝牙已关闭")
                color: Theme.textFaint
                font.family: Theme.fontBody
                font.pixelSize: 9
            }
        }

        ListView {
            id: deviceList
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.top: tools.bottom
            anchors.topMargin: 12
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            clip: true
            spacing: 5
            model: BluetoothService.devices
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: deviceDelegate
                required property var modelData
                width: ListView.view.width
                height: 58
                radius: Theme.corner(13)
                color: modelData.connected ? "#2aff66aa" : (devMouse.containsMouse ? "#13ffffff" : "#0bffffff")
                border.width: modelData.connected ? 1 : 0
                border.color: "#55ff66aa"
                Behavior on color { ColorAnimation { duration: 140 } }

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    height: 34
                    radius: Theme.corner(10)
                    color: "#1affffff"
                    Symbol {
                        anchors.centerIn: parent
                        name: "bluetooth"
                        size: 19
                        color: deviceDelegate.modelData.connected ? Theme.pinkLight : "#ffffffe0"
                    }
                }

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 57
                    anchors.right: stateText.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Text {
                        width: parent.width
                        text: deviceDelegate.modelData.name
                        color: "#ffffffff"
                        font.family: Theme.fontDisplay
                        font.pixelSize: 12
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        text: deviceDelegate.modelData.mac + (deviceDelegate.modelData.paired ? "  ·  " + I18n.t("已配对") : "")
                        color: Theme.textFaint
                        font.family: Theme.fontBody
                        font.pixelSize: 8
                        elide: Text.ElideRight
                    }
                }

                Text {
                    id: stateText
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: deviceDelegate.modelData.connected ? I18n.t("已连接") : I18n.t("连接")
                    color: deviceDelegate.modelData.connected ? Theme.pinkLight : Theme.textSoft
                    font.family: Theme.fontDisplay
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }

                MouseArea {
                    id: devMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: BluetoothService.toggleDevice(deviceDelegate.modelData)
                }
            }
        }

        Text {
            anchors.centerIn: deviceList
            visible: BluetoothService.devices.length === 0
            text: BluetoothService.powered
                ? (BluetoothService.discovering ? I18n.t("正在扫描附近设备…") : I18n.t("没有设备，点击「扫描设备」"))
                : I18n.t("蓝牙已关闭")
            color: Theme.textFaint
            font.family: Theme.fontBody
            font.pixelSize: 11
            width: parent.width - 60
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }
}
