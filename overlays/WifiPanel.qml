import QtQuick
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    focus: true

    property var pendingNet: null
    property string password: ""

    function signalIcon(signal) {
        if (signal > 70) return "wifi";
        if (signal > 40) return "network_wifi_2_bar";
        if (signal > 15) return "network_wifi_1_bar";
        return "signal_wifi_0_bar";
    }

    function choose(net) {
        if (!net || net.active || WifiService.busy) return;
        Sound.select();
        if (net.open || net.known) {
            pendingNet = null;
            password = "";
            WifiService.connectTo(net.ssid, "");
        } else {
            pendingNet = net;
            password = "";
            Qt.callLater(passwordInput.forceActiveFocus);
        }
    }

    function submitPassword() {
        if (!pendingNet) return;
        var net = pendingNet;
        pendingNet = null;
        WifiService.connectTo(net.ssid, password);
        password = "";
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            if (pendingNet) {
                pendingNet = null;
                password = "";
            } else {
                UIState.closeOverlay();
            }
            event.accepted = true;
        }
    }

    Connections {
        target: UIState
        function onOverlayChanged() {
            if (UIState.overlay === "wifi") {
                WifiService.refresh();
                pendingNet = null;
                password = "";
            }
        }
    }

    Rectangle {
        id: panel
        x: Math.max(14, Math.min(parent.width - width - 14,
              UIState.overlayAnchorX >= 0 ? UIState.overlayAnchorX - width / 2 : parent.width - width - 18))
        y: Theme.barHeight + 8
        width: 430
        height: pendingNet ? 540 : 470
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
        Behavior on height { NumberAnimation { duration: 260; easing.type: Easing.OutQuint } }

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
                    name: WifiService.icon
                    size: 21
                    color: WifiService.online ? Theme.pinkLight : Theme.textSoft
                }
            }

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 70
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Text {
                    text: "Wi-Fi"
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 18
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: WifiService.summary
                    color: WifiService.online ? "#aaff9ac8" : Theme.textFaint
                    font.family: Theme.fontBody
                    font.pixelSize: 9
                    elide: Text.ElideRight
                    width: 180
                }
            }

            ToggleSwitch {
                anchors.right: closeButton.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                checked: WifiService.radioEnabled
                onToggled: value => WifiService.setEnabled(value)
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
            id: bar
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
            anchors.top: bar.bottom
            anchors.topMargin: 12
            spacing: 8

            OsuButton {
                text: WifiService.scanning ? "扫描中…" : "扫描网络"
                icon: "refresh"
                height: 34
                horizontalPadding: 12
                fontSize: 12
                enabledButton: WifiService.radioEnabled && !WifiService.busy
                onClicked: WifiService.rescan()
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: WifiService.radioEnabled ? I18n.t("点击网络即可连接") : I18n.t("Wi-Fi 已关闭")
                color: Theme.textFaint
                font.family: Theme.fontBody
                font.pixelSize: 9
            }
        }

        ListView {
            id: netList
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.top: tools.bottom
            anchors.topMargin: 10
            height: pendingNet ? 250 : 320
            clip: true
            spacing: 5
            model: WifiService.networks
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: netDelegate
                required property var modelData
                width: ListView.view.width
                height: 55
                radius: Theme.corner(13)
                color: modelData.active ? "#2aff66aa" : (netMouse.containsMouse ? "#13ffffff" : "#0bffffff")
                border.width: modelData.active ? 1 : 0
                border.color: "#55ff66aa"
                Behavior on color { ColorAnimation { duration: 140 } }

                Symbol {
                    id: signal
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    name: root.signalIcon(netDelegate.modelData.signal)
                    size: 21
                    color: netDelegate.modelData.active ? Theme.pinkLight : "#ffffffe0"
                }

                Column {
                    anchors.left: signal.right
                    anchors.leftMargin: 12
                    anchors.right: stateText.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Text {
                        width: parent.width
                        text: netDelegate.modelData.ssid
                        color: "#ffffffff"
                        font.family: Theme.fontDisplay
                        font.pixelSize: 12
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Row {
                        spacing: 7
                        Text {
                            text: netDelegate.modelData.security.length > 0 ? netDelegate.modelData.security : "开放网络"
                            color: Theme.textFaint
                            font.family: Theme.fontBody
                            font.pixelSize: 8
                        }
                        Text {
                            visible: netDelegate.modelData.known
                            text: I18n.t("已保存")
                            color: "#88ff9ac8"
                            font.family: Theme.fontBody
                            font.pixelSize: 8
                        }
                    }
                }

                Text {
                    id: stateText
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: netDelegate.modelData.active ? I18n.t("已连接") : (netDelegate.modelData.signal + "%")
                    color: netDelegate.modelData.active ? Theme.pinkLight : Theme.textSoft
                    font.family: Theme.fontDisplay
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }

                MouseArea {
                    id: netMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.choose(netDelegate.modelData)
                }
            }
        }

        Text {
            anchors.centerIn: netList
            visible: WifiService.networks.length === 0
            text: WifiService.radioEnabled ? I18n.t("没有发现网络") : I18n.t("Wi-Fi 已关闭")
            color: Theme.textFaint
            font.family: Theme.fontBody
            font.pixelSize: 11
        }

        Rectangle {
            id: passwordBox
            visible: pendingNet !== null
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.top: netList.bottom
            anchors.topMargin: 8
            height: 68
            radius: Theme.corner(13)
            color: "#0dffffff"
            border.width: 1
            border.color: "#22ffffff"

            Column {
                anchors.fill: parent
                anchors.margins: 9
                spacing: 5
                Text {
                    text: I18n.t("连接到") + " " + (root.pendingNet ? root.pendingNet.ssid : "")
                    color: Theme.textSoft
                    font.family: Theme.fontBody
                    font.pixelSize: 9
                }
                Row {
                    width: parent.width
                    spacing: 7
                    Rectangle {
                        width: parent.width - connectButton.width - cancelButton.width - 14
                        height: 30
                        radius: Theme.corner(9)
                        color: "#18ffffff"
                        border.width: 1
                        border.color: passwordInput.activeFocus ? "#77ff66aa" : "#2affffff"
                        TextInput {
                            id: passwordInput
                            anchors.fill: parent
                            anchors.leftMargin: 9
                            anchors.rightMargin: 9
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: TextInput.Password
                            text: root.password
                            onTextChanged: {
                                if (text !== root.password)
                                    root.password = text;
                            }
                            color: "#ffffffff"
                            font.family: Theme.fontBody
                            font.pixelSize: 11
                            selectByMouse: true
                            onAccepted: root.submitPassword()
                        }
                    }
                    OsuButton {
                        id: connectButton
                        text: I18n.t("连接")
                        height: 30
                        horizontalPadding: 10
                        fontSize: 10
                        onClicked: root.submitPassword()
                    }
                    OsuButton {
                        id: cancelButton
                        text: I18n.t("取消")
                        height: 30
                        horizontalPadding: 8
                        fontSize: 10
                        outlined: true
                        onClicked: {
                            root.pendingNet = null;
                            root.password = "";
                        }
                    }
                }
            }
        }

        Text {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 22
            anchors.rightMargin: 22
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            visible: WifiService.error.length > 0 && pendingNet === null
            text: WifiService.error
            color: Theme.exitPink
            font.family: Theme.fontBody
            font.pixelSize: 8
            elide: Text.ElideRight
        }
    }
}
