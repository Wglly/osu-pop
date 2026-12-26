pragma ComponentBehavior: Bound
import QtQuick
import "../core"

// Mirror adjacent sweeps so the two sides meet on the same frequency.
Item {
    id: root
    required property real diameter
    readonly property bool live: visible && AudioVisualizer.musicActive
    readonly property real beat: live ? AudioVisualizer.beat : 0
    readonly property real lift: -diameter * 0.036 * beat
    readonly property real zoom: 1 + 0.155 * beat
    width: diameter * 1.8
    height: width

    Repeater {
        model: root.live ? 64 : 0
        delegate: Item {
            id: ray
            required property int index
            readonly property int band: index % 32 < 16 ? index % 16 : 15 - index % 16
            readonly property real level: AudioVisualizer.levels[band]
            anchors.centerIn: parent
            anchors.verticalCenterOffset: root.lift
            rotation: index * 360 / 64
            Rectangle {
                x: -width / 2
                y: -root.diameter * (root.zoom / 2 + 0.014) - height
                width: 1.6 + ray.level * 2.4
                height: root.diameter * (0.012 + ray.level * 0.24 + root.beat * 0.034)
                radius: width / 2
                color: ray.index % 4 === 0 ? Theme.pinkLight : "white"
                opacity: 0.30 + ray.level * 0.70
                antialiasing: true
            }
        }
    }
}
