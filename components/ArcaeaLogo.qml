import QtQuick
import "../core"

Item {
    id: root

    property int logoSize: Theme.logoSize
    property bool interactive: true
    readonly property bool hovered: mouse.containsMouse
    signal activated()

    width: Math.round(logoSize * 1.37)
    height: width

    Item {
        id: shardLayer
        anchors.fill: parent
        opacity: root.hovered ? 0.95 : 0.62
        Behavior on opacity { NumberAnimation { duration: 260 } }

        Canvas {
            anchors.fill: parent
            antialiasing: true
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                var cx = width / 2, cy = height / 2;
                var outer = root.logoSize * 0.62;
                ctx.lineWidth = 1.2;
                for (var i = 0; i < 28; ++i) {
                    var a = i * Math.PI * 2 / 28;
                    var r0 = root.logoSize * (0.30 + (i % 3) * 0.035);
                    var r1 = outer * (0.70 + (i % 5) * 0.12);
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * r0, cy + Math.sin(a) * r0);
                    ctx.lineTo(cx + Math.cos(a) * r1, cy + Math.sin(a) * r1);
                    ctx.strokeStyle = i % 3 === 0 ? "#ff5ec4" : (i % 3 === 1 ? "#7df9ff" : "#ffffff");
                    ctx.globalAlpha = 0.16 + (i % 4) * 0.05;
                    ctx.stroke();
                }
                ctx.globalAlpha = 1;
            }
        }

        RotationAnimation on rotation {
            running: !Settings.reduceMotion
            from: 0
            to: 360
            duration: 72000
            loops: Animation.Infinite
            direction: RotationAnimation.Clockwise
        }
    }

    Canvas {
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            var cx = width / 2, cy = height / 2;
            var R = root.logoSize * 0.47;
            var g = ctx.createLinearGradient(cx - R, cy - R, cx + R, cy + R);
            g.addColorStop(0, "#7df9ff");
            g.addColorStop(0.52, "#6c5cff");
            g.addColorStop(1, "#ff5ec4");

            ctx.beginPath();
            ctx.moveTo(cx, cy - R);
            ctx.lineTo(cx + R * 0.72, cy);
            ctx.lineTo(cx, cy + R);
            ctx.lineTo(cx - R * 0.72, cy);
            ctx.closePath();
            ctx.fillStyle = "rgba(8,12,26,0.92)";
            ctx.fill();
            ctx.lineWidth = 2;
            ctx.strokeStyle = g;
            ctx.stroke();

            ctx.beginPath();
            ctx.moveTo(cx, cy - R * 0.75);
            ctx.lineTo(cx + R * 0.52, cy);
            ctx.lineTo(cx, cy + R * 0.75);
            ctx.lineTo(cx - R * 0.52, cy);
            ctx.closePath();
            ctx.fillStyle = "rgba(15,23,44,0.9)";
            ctx.fill();
            ctx.strokeStyle = "rgba(125,249,255,0.75)";
            ctx.stroke();

            ctx.beginPath();
            ctx.moveTo(cx, cy - R * 0.34);
            ctx.lineTo(cx + R * 0.22, cy);
            ctx.lineTo(cx, cy + R * 0.34);
            ctx.lineTo(cx - R * 0.22, cy);
            ctx.closePath();
            ctx.fillStyle = g;
            ctx.fill();

            ctx.beginPath();
            ctx.moveTo(cx - R * 1.05, cy);
            ctx.lineTo(cx - R * 0.72, cy - R * 0.10);
            ctx.lineTo(cx - R * 0.72, cy + R * 0.10);
            ctx.closePath();
            ctx.fillStyle = "rgba(125,249,255,0.55)";
            ctx.fill();
            ctx.beginPath();
            ctx.moveTo(cx + R * 1.05, cy);
            ctx.lineTo(cx + R * 0.72, cy - R * 0.10);
            ctx.lineTo(cx + R * 0.72, cy + R * 0.10);
            ctx.closePath();
            ctx.fillStyle = "rgba(255,94,196,0.55)";
            ctx.fill();
        }
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.logoSize * 0.02
        text: "ARCAEA"
        color: "#ffffffff"
        font.family: Theme.fontDisplay
        font.pixelSize: Math.max(18, root.logoSize * 0.105)
        font.weight: Font.ExtraBold
        font.letterSpacing: root.logoSize * 0.012
        style: Text.Outline
        styleColor: "#66101428"
    }

    Rectangle {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.logoSize * 0.30
        width: root.logoSize * 0.48
        height: 1
        color: "#8dfff1ff"
    }

    MouseArea {
        id: mouse
        anchors.centerIn: parent
        width: root.logoSize * 0.98
        height: root.logoSize * 0.98
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: Sound.hover()
        onClicked: {
            Sound.play("logo");
            root.activated();
        }
    }
}
