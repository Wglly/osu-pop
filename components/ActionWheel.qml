pragma ComponentBehavior: Bound
import QtQuick
import "../core"

Item {
    id: wheel
    required property var actions
    required property string heading
    required property string detail
    property int selected: -1
    property int following: -1
    property real travel: 0
    property bool clickMode: false
    readonly property real unit: Math.min(1, width / 760, height / 720)
    readonly property real reach: 220 * unit
    property real cx: width / 2
    readonly property real cy: height / 2
    function angle(i) { return (i / actions.length * 2 - 0.5) * Math.PI }
    function selectAt(x,y) {
        let hit = -1
        let near = -1
        for (let i=0; i<actions.length; ++i) {
            const dx = x - cx - Math.cos(angle(i)) * reach
            const dy = y - cy - Math.sin(angle(i)) * reach
            if (Math.hypot(dx / unit, dy / unit) < 70) hit = i
            const along = (x-cx)*Math.cos(angle(i))+(y-cy)*Math.sin(angle(i))
            const across = (y-cy)*Math.cos(angle(i))-(x-cx)*Math.sin(angle(i))
            if (along > 94*unit && along < reach && Math.abs(across) < 40*unit) {
                near = i
                travel = along/unit
            }
        }
        if (selected !== hit && hit >= 0) Sound.hover()
        following = near
        selected = hit
        return hit
    }
    onVisibleChanged: { selected = -1; following = -1 }
    Rectangle { anchors.fill: parent; color: "#bc0e0a17" }
    Item {
        x: wheel.cx; y: wheel.cy
        scale: wheel.visible ? wheel.unit : wheel.unit * 0.75
        Behavior on scale { Glide { profile: "FastSpatial" } }
        Repeater {
            model: wheel.actions
            delegate: Item {
                id: branch
                required property int index
                required property var modelData
                readonly property bool hot: wheel.selected === index
                readonly property color accent: modelData.accent || SliderLaunch.colors[index % 4]
                rotation: wheel.angle(index) * 180 / Math.PI
                Rectangle {
                    y: -23; width: 220; height: 46; radius: 23
                    color: Theme.mix(Theme.ink, branch.accent, branch.hot ? 0.68 : 0.22)
                    border.width: 2; border.color: branch.hot ? "white" : branch.accent
                    Behavior on color { Tint {} }
                    Repeater {
                        model: 3
                        Rectangle {
                            required property int index
                            x: 113 + 15 * index; y: 20; width: 6; height: 6; radius: 3
                            color: branch.hot ? "white" : branch.accent
                        }
                    }
                }
                Rectangle {
                    visible: wheel.following === branch.index && !branch.hot
                    x: wheel.travel - 17; y: -17
                    width: 34; height: 34; radius: 17
                    color: branch.accent; border.width: 4; border.color: "white"
                }
                Item {
                    x: 220
                    rotation: -branch.rotation
                    scale: branch.hot ? 1.12 : 1
                    Behavior on scale { Glide { profile: "FastSpatial" } }
                    Rectangle {
                        anchors.centerIn: parent
                        width: 126; height: width; radius: width/2
                        border.color: branch.hot ? "white" : branch.accent
                        border.width: branch.hot ? 5 : 3
                        color: branch.hot ? Theme.mix(Theme.ink, branch.accent, 0.55) : Theme.panelOpaque
                        Symbol {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 25; name: branch.modelData.icon; size: 33
                            color: branch.hot ? "white" : branch.accent
                        }
                        Text {
                            y: 68; width: parent.width - 16; x: 8
                            horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                            text: branch.modelData.label; textFormat: Text.PlainText
                            color: "white"; font.pixelSize: 16; font.bold: true
                        }
                    }
                }
            }
        }
        Rectangle {
            anchors.centerIn: parent
            width: 202; height: width; radius: width/2
            color: Theme.panelOpaque; border.color: Theme.pinkLight; border.width: 4
            Column {
                anchors.centerIn: parent; spacing: 9
                Symbol { anchors.horizontalCenter: parent.horizontalCenter; name: wheel.selected < 0 ? "adjust" : wheel.actions[wheel.selected]?.icon || "adjust"; size: 35; color: Theme.pinkLight }
                Text {
                    width: 170; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideMiddle
                    color: "white"; font.family: Theme.fontDisplay; font.bold: true; font.pixelSize: 20
                    text: wheel.heading; textFormat: Text.PlainText
                }
                Text {
                    width: 170; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideMiddle
                    color: Theme.textSoft; font.pixelSize: 13; textFormat: Text.PlainText
                    text: wheel.selected < 0 ? wheel.detail : wheel.clickMode ? SliderLaunch.tr("点击确认","Click to apply") : SliderLaunch.tr("松开确认", "Release to apply")
                }
            }
        }
    }
}
