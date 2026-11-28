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

    Rectangle {
        id: panel
        x: Math.max(14, Math.min(parent.width - width - 14,
              UIState.overlayAnchorX >= 0 ? UIState.overlayAnchorX - width / 2 : parent.width - width - 18))
        y: Theme.barHeight + 8
        width: 440
        height: Math.min(500, 74 + 16 + contentColumn.implicitHeight + 18)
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
            height: 74

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                width: 36
                height: 36
                radius: Theme.corner(11)
                color: "#1fffffff"
                Symbol { anchors.centerIn: parent; name: "monitor_heart"; size: 20; color: Theme.pinkLight }
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 66
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Text {
                    text: I18n.t("资源占用")
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 18
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: "CPU / MEMORY / PROCESSES"
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 7
                    font.letterSpacing: 1
                }
            }
            BarButton {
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
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            anchors.top: head.bottom
            height: 1
            color: "#1affffff"
        }

        Column {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            anchors.top: head.bottom
            anchors.topMargin: 16
            spacing: 12

            Row {
                width: parent.width
                spacing: 10

                Rectangle {
                    width: (parent.width - 10) / 2
                    height: 92
                    radius: Theme.corner(12)
                    color: "#0fffffff"
                    border.width: 1
                    border.color: "#1effffff"
                    Column {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 4
                        Row {
                            spacing: 6
                            Text { text: "CPU"; color: Theme.textFaint; font.family: Theme.fontDisplay; font.pixelSize: 8; font.weight: Font.Bold }
                            Text { text: ResourcesService.cpu + "%"; color: Theme.pinkLight; font.family: Theme.fontMono; font.pixelSize: 18; font.weight: Font.Bold }
                        }
                        Rectangle {
                            width: parent.width
                            height: 8
                            radius: Theme.corner(4)
                            color: "#20ffffff"
                            Rectangle {
                                width: parent.width * Math.min(1, ResourcesService.cpu / 100)
                                height: parent.height
                                radius: parent.radius
                                color: Theme.pink
                            }
                        }
                        Text { text: "3.5 秒采样"; color: Theme.textFaint; font.family: Theme.fontBody; font.pixelSize: 8 }
                    }
                }

                Rectangle {
                    width: (parent.width - 10) / 2
                    height: 92
                    radius: Theme.corner(12)
                    color: "#0fffffff"
                    border.width: 1
                    border.color: "#1effffff"
                    Column {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 4
                        Row {
                            spacing: 6
                            Text { text: "MEM"; color: Theme.textFaint; font.family: Theme.fontDisplay; font.pixelSize: 8; font.weight: Font.Bold }
                            Text { text: ResourcesService.mem + "%"; color: Theme.purple; font.family: Theme.fontMono; font.pixelSize: 18; font.weight: Font.Bold }
                        }
                        Rectangle {
                            width: parent.width
                            height: 8
                            radius: Theme.corner(4)
                            color: "#20ffffff"
                            Rectangle {
                                width: parent.width * Math.min(1, ResourcesService.mem / 100)
                                height: parent.height
                                radius: parent.radius
                                color: Theme.purple
                            }
                        }
                        Text { text: I18n.t("内存占用"); color: Theme.textFaint; font.family: Theme.fontBody; font.pixelSize: 8 }
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 8
                Text { text: "运行时间"; color: Theme.textFaint; font.family: Theme.fontBody; font.pixelSize: 9 }
                Text { text: ResourcesService.uptime; color: Theme.textSoft; font.family: Theme.fontDisplay; font.pixelSize: 10; font.weight: Font.Bold }
                Item { width: parent.width - 220; height: 1 }
                Text { text: "采样数据来自 /proc + top + ps"; color: Theme.textFaint; font.family: Theme.fontBody; font.pixelSize: 8 }
            }

            Rectangle { width: parent.width; height: 1; color: "#18ffffff" }

            Text {
                text: "PROCESSES  ·  TOP CPU"
                color: Theme.pinkLight
                font.family: Theme.fontDisplay
                font.pixelSize: 8
                font.weight: Font.ExtraBold
                font.letterSpacing: 1.2
            }

            ListView {
                width: parent.width
                height: 190
                clip: true
                spacing: 2
                model: ResourcesService.processes
                boundsBehavior: Flickable.StopAtBounds

                delegate: Row {
                    required property var modelData
                    width: ListView.view.width
                    height: 26
                    Text {
                        width: parent.width - 120
                        text: modelData.name
                        color: Theme.textSoft
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        elide: Text.ElideRight
                    }
                    Text {
                        width: 60
                        text: modelData.cpu.toFixed(1) + "%"
                        color: Theme.pinkLight
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        horizontalAlignment: Text.AlignRight
                    }
                    Text {
                        width: 60
                        text: modelData.mem.toFixed(1) + "%"
                        color: Theme.textFaint
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }
        }
    }
}
