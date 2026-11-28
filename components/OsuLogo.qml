import QtQuick
import "../core"

Item {
    id: root

    property int logoSize: Theme.logoSize
    property bool interactive: true
    property bool pulsing: Settings.accentPulse && !Settings.reduceMotion
    property bool hovered: mouse.containsMouse

    signal activated()

    width: Math.round(logoSize * 1.37)
    height: width

    Item {
        id: rays
        anchors.fill: parent
        z: 2
        // The media popover owns the center of the desktop while it is open;
        // hide only the decorative spectrum rays, never the center bar itself.
        visible: UIState.overlay !== "media"
        opacity: root.hovered ? 0.95 : 0.55
        Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutQuint } }

        Repeater {
            model: 84
            delegate: Item {
                required property int index
                readonly property real level: AudioVisualizer.levels.length > (index % 16)
                    ? AudioVisualizer.levels[index % 16] : 0
                readonly property real rayLength: 16 + (index % 7) * 6
                    + (index % 5 === 0 ? 22 : 0)
                    + (Settings.audioVisualizer ? level * 85 : 0)
                width: 2
                height: root.logoSize / 2 + 6 + rayLength
                x: root.width / 2 - width / 2
                y: root.height / 2 - height
                transformOrigin: Item.Bottom
                rotation: index * (360 / 84) + (index % 5) * 0.7
                    + (Settings.audioVisualizer
                        ? (level - 0.25) * (index % 2 === 0 ? 12 : -12) : 0)

                Rectangle {
                    x: (parent.width - width) / 2
                    y: 0
                    width: 0.9 + (index % 3) * 0.55
                    height: parent.height - root.logoSize / 2 - 1
                    color: index % 13 === 0 ? "#ffb7d9" : "#ffffff"
                    opacity: Math.min(0.98, 0.24 + (index % 9) * 0.045
                        + (Settings.audioVisualizer ? level * 0.65 : 0))
                    antialiasing: true
                }
            }
        }

        RotationAnimation on rotation {
            running: !Settings.reduceMotion
            from: 0
            to: 360
            duration: 88000
            loops: Animation.Infinite
            direction: RotationAnimation.Clockwise
        }
    }

    Rectangle {
        id: halo
        anchors.centerIn: parent
        z: 1
        width: root.logoSize * 1.14
        height: width
        radius: width / 2
        color: Theme.pink
        opacity: root.hovered ? 0.20 : 0.10
        scale: root.hovered ? 1.02 : 1
        Behavior on opacity { NumberAnimation { duration: 300 } }
        Behavior on scale { NumberAnimation { duration: 500; easing.type: Easing.OutQuint } }
    }

    Item {
        id: audioBounce
        anchors.centerIn: parent
        z: 10
        width: root.logoSize
        height: width
        scale: Settings.audioVisualizer ? 1 + AudioVisualizer.energy * 0.32 : 1.0
        anchors.verticalCenterOffset: Settings.audioVisualizer ? -AudioVisualizer.energy * 16 : 0

        Item {
            id: pulseLayer
            anchors.fill: parent
            scale: 1.0

            SequentialAnimation on scale {
            running: root.pulsing
            loops: Animation.Infinite
            NumberAnimation { to: 1.018; duration: 760; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.0; duration: 760; easing.type: Easing.InOutSine }
        }

        Item {
            id: hoverLayer
            anchors.fill: parent
            scale: root.hovered ? 1.045 : 1.0
            Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.OutElastic } }

            // soft layered shadow
            Rectangle {
                anchors.centerIn: parent
                width: parent.width + 8
                height: width
                radius: width / 2
                color: "#18000000"
                y: 8
                scale: 1.03
            }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width + 18
                height: width
                radius: width / 2
                color: "#10000000"
                y: 13
                scale: 1.03
            }

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "#ffffff"
                antialiasing: true
            }

            Rectangle {
                id: pinkDisk
                anchors.centerIn: parent
                width: parent.width * 0.925
                height: width
                radius: width / 2
                antialiasing: true
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#ff82bd" }
                    GradientStop { position: 0.52; color: "#ff66aa" }
                    GradientStop { position: 1.0; color: "#e94c92" }
                }

                Canvas {
                    anchors.fill: parent
                    antialiasing: true
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        var cx = width / 2;
                        var cy = height / 2;
                        ctx.lineWidth = 1.1;
                        ctx.beginPath();
                        ctx.arc(cx, cy, width / 2 - 1, 0, Math.PI * 2);
                        ctx.clip();
                        ctx.strokeStyle = "rgba(255,255,255,0.22)";
                        var tris = [
                            [-120, 30, 190, 30, 35, -120],
                            [-55, 120, 175, 120, 60, -28],
                            [-180, -62, 18, -62, -80, 88],
                            [10, -150, 180, -50, 76, 98],
                            [-190, 50, -20, 160, -150, 190]
                        ];
                        for (var i = 0; i < tris.length; ++i) {
                            var t = tris[i];
                            ctx.beginPath();
                            ctx.moveTo(cx + t[0], cy + t[1]);
                            ctx.lineTo(cx + t[2], cy + t[3]);
                            ctx.lineTo(cx + t[4], cy + t[5]);
                            ctx.closePath();
                            ctx.stroke();
                        }
                    }
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: pinkDisk.width
                height: width
                radius: width / 2
                color: "transparent"
                border.width: 1
                border.color: "#40ffffff"
            }

            Image {
                id: logoImage
                anchors.fill: parent
                source: Theme.logo
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }

            Text {
                visible: logoImage.status === Image.Error
                anchors.centerIn: parent
                text: "osu!"
                color: "#ffffff"
                font.family: Theme.fontDisplay
                font.pixelSize: root.logoSize * 0.26
                font.weight: Font.ExtraBold
            }
        }
        }
    }

    MouseArea {
        id: mouse
        anchors.centerIn: parent
        width: root.logoSize
        height: root.logoSize
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: Sound.hover()
        onClicked: {
            Sound.play("logo");
            bounce.restart();
            root.activated();
        }
    }

    SequentialAnimation {
        id: bounce
        NumberAnimation { target: hoverLayer; property: "scale"; to: 0.93; duration: 90; easing.type: Easing.OutQuad }
        NumberAnimation { target: hoverLayer; property: "scale"; to: root.hovered ? 1.045 : 1.0; duration: 560; easing.type: Easing.OutElastic }
    }
}
