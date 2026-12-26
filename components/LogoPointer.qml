import QtQuick
import "../core"

MouseArea {
    property var host: null
    property point origin
    id: mouse
    anchors.centerIn: parent
    containmentMask: QtObject {
        function contains(point: point): bool {
            const r = mouse.width / 2;
            return Math.hypot(point.x - r, point.y - r) <= r;
        }
    }
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: Sound.hover()
    preventStealing: true
    pressAndHoldInterval: 370
    property bool held: false
    onPressed: event => {
        held = false
        if (host) origin = mapToItem(host,event.x,event.y)
    }
    onPressAndHold: {
        if (!host || !Settings.sliderLaunch) return
        held = true
        host.beginSlide()
    }
    function movePointer(event,finish) {
        if (!held || !host) return
        const point = mapToItem(host,event.x,event.y)
        if (Math.hypot(point.x-origin.x,point.y-origin.y) < 36) {
            if (finish) host.cancelSlide()
            else host.clearSelection()
        } else host.slide(point,finish)
    }
    onPositionChanged: event => movePointer(event,false)
    onReleased: event => movePointer(event,true)
    onCanceled: if (held) host.cancelSlide()
    onDoubleClicked: event => {
        if (host && Settings.vinylMode > 0 && MprisController.hasPlayer) host.doubleTap()
        else event.accepted = false
    }
}
