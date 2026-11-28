pragma ComponentBehavior: Bound

import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: workspaceRow.implicitWidth
    implicitHeight: 44

    readonly property var workspaceModel: Compositor.workspaces.length > 0
        ? Compositor.workspaces
        : [{ "id": 1, "idx": 1, "active": true, "urgent": false }, { "id": 2, "idx": 2 }]

    Row {
        id: workspaceRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Repeater {
            model: root.workspaceModel
            delegate: Item {
                id: wsDelegate
                required property var modelData
                required property int index
                width: 31
                height: 31

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: wsDelegate.modelData.active ? Theme.pink : (wsMouse.containsMouse ? "#26ffffff" : "#12ffffff")
                    border.width: wsDelegate.modelData.active ? 0 : 1
                    border.color: "#22ffffff"
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Text {
                    anchors.centerIn: parent
                    text: String(wsDelegate.modelData.idx ?? wsDelegate.modelData.id ?? (index + 1))
                    color: wsDelegate.modelData.active ? "#ff1a1420" : "#ccffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.weight: Font.ExtraBold
                }
                MouseArea {
                    id: wsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: Sound.hover()
                    onClicked: Compositor.switchWorkspace(Compositor.isNiri ? wsDelegate.modelData.idx : wsDelegate.modelData.id)
                }
            }
        }
    }
}
