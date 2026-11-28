import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 56
    implicitHeight: 44

    Row {
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: 12
            delegate: Item {
                required property int index
                width: 2.5
                height: 26

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(2, 3 + (AudioVisualizer.levels.length > (index % 16)
                        ? AudioVisualizer.levels[index % 16] : 0) * 22)
                    radius: 1.2
                    color: Theme.pinkLight
                    opacity: 0.55 + (height / 26) * 0.45
                }
            }
        }
    }
}
