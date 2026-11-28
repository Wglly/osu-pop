import QtQuick
import "../core"

Item {
    id: root

    property real value: 0
    property real from: 0
    property real to: 1
    property color accent: Theme.pink
    property bool enabledSlider: true
    property real trackHeight: 6
    property real knobSize: 18
    property real hoverGrow: 1.25

    signal moved(real value)
    signal committed(real value)

    width: 260
    height: 28

    readonly property real fraction: Math.max(0, Math.min(1, (value - from) / (to - from)))
    readonly property real usableWidth: width - knobSize

    function valueAt(px) {
        var f = Math.max(0, Math.min(1, (px - knobSize / 2) / usableWidth));
        return from + f * (to - from);
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.trackHeight
        radius: height / 2
        color: "#22ffffff"
    }

    Rectangle {
        id: fill
        anchors.verticalCenter: parent.verticalCenter
        width: root.knobSize / 2 + root.fraction * root.usableWidth
        height: root.trackHeight
        radius: height / 2
        color: root.enabledSlider ? root.accent : Theme.textFaint
        Behavior on width { NumberAnimation { duration: 80 } }
    }

    Rectangle {
        id: knob
        width: root.knobSize
        height: root.knobSize
        radius: width / 2
        x: root.fraction * root.usableWidth
        anchors.verticalCenter: parent.verticalCenter
        color: "#ffffff"
        border.width: 2
        border.color: root.accent
        scale: mouse.containsMouse || mouse.pressed ? root.hoverGrow : 1
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutQuint } }

        Rectangle {
            anchors.centerIn: parent
            width: 6
            height: 6
            radius: Theme.corner(3)
            color: root.accent
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabledSlider
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => {
            root.value = root.valueAt(mouse.x);
            root.moved(root.value);
        }
        onPositionChanged: mouse => {
            if (pressed) {
                root.value = root.valueAt(mouse.x);
                root.moved(root.value);
            }
        }
        onReleased: root.committed(root.value)
        onWheel: wheel => {
            var d = wheel.angleDelta.y > 0 ? 0.03 : -0.03;
            root.value = Math.max(root.from, Math.min(root.to, root.value + d));
            root.moved(root.value);
            root.committed(root.value);
        }
    }
}
