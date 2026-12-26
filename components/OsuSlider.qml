import QtQuick
import "../core"

Item {
    id: root
    property real value: 0
    property real from: 0
    property real to: 1
    property color accent: Theme.pink
    property bool enabledSlider: true
    signal moved(real value)
    signal committed(real value)
    width: 260
    height: 28
    activeFocusOnTab: enabledSlider
    readonly property real fraction: to > from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0
    readonly property real span: Math.max(1, width - 12)
    readonly property real position: 6 + fraction * span

    function valueAt(px) {
        return from + Math.min(1, Math.max(0, (px - 6) / span)) * (to - from)
    }
    function step(direction) {
        if (!enabledSlider) return
        const delta = to - from < 10 ? (to - from) / 40 : Math.max(1, Math.round((to - from) / 50))
        const next = Math.max(from, Math.min(to, value + direction * delta))
        moved(next)
        committed(next)
    }
    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, root.position - 6)
        height: 10
        radius: Theme.corner(5)
        color: root.enabledSlider ? root.accent : Theme.textFaint
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: root.position + 6
        width: Math.max(0, parent.width - x)
        height: 10
        radius: Theme.corner(5)
        color: Theme.line
        Rectangle {
            visible: parent.width > 12
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: 3
            radius: 2
            color: Theme.textMuted
        }
    }
    Rectangle {
        width: mouse.pressed ? 3 : 5
        height: mouse.containsMouse || root.activeFocus ? 27 : 22
        radius: Theme.corner(3)
        x: root.position - width / 2
        anchors.verticalCenter: parent.verticalCenter
        color: root.enabledSlider ? root.accent : Theme.textMuted
        Behavior on height { Glide { profile: "FastSpatial" } }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabledSlider
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: event => root.moved(root.valueAt(event.x))
        onPositionChanged: event => { if (pressed) root.moved(root.valueAt(event.x)) }
        onReleased: event => root.committed(root.valueAt(event.x))
        onWheel: wheel => {
            if (wheel.angleDelta.y) root.step(Math.sign(wheel.angleDelta.y))
        }
    }
}
