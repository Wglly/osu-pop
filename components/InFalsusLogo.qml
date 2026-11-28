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
                var R = root.logoSize * 0.46;
                ctx.lineWidth = 1.1;
                for (var i = 0; i < 12; ++i) {
                    var a = i * Math.PI / 6;
                    var r0 = R * 1.08;
                    var r1 = R * (1.38 + (i % 3) * 0.09);
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * r0, cy + Math.sin(a) * r0);
                    ctx.lineTo(cx + Math.cos(a) * r1, cy + Math.sin(a) * r1);
                    ctx.strokeStyle = i % 2 === 0 ? "#72f2ff" : "#ff4d6d";
                    ctx.globalAlpha = 0.18 + (i % 4) * 0.045;
                    ctx.stroke();
                }
                ctx.globalAlpha = 1;
            }
        }

        Rectangle {
            x: 0
            width: parent.width
            height: 2
            color: "#55ff4d6d"
            SequentialAnimation on y {
                running: !Settings.reduceMotion
                loops: Animation.Infinite
                NumberAnimation { from: parent.height * 0.28; to: parent.height * 0.72; duration: 2600; easing.type: Easing.InOutSine }
                NumberAnimation { from: parent.height * 0.72; to: parent.height * 0.28; duration: 2600; easing.type: Easing.InOutSine }
            }
        }
    }

    Canvas {
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            var cx = width / 2, cy = height / 2;
            var R = root.logoSize * 0.43;
            function hex(r, dx, dy) {
                ctx.beginPath();
                for (var i = 0; i < 6; ++i) {
                    var a = -Math.PI / 2 + i * Math.PI / 3;
                    var x = cx + dx + Math.cos(a) * r;
                    var y = cy + dy + Math.sin(a) * r;
                    if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
                }
                ctx.closePath();
            }

            hex(R, 5, 0);
            ctx.strokeStyle = "rgba(255,77,109,0.55)";
            ctx.lineWidth = 2;
            ctx.stroke();
            hex(R, -5, 0);
            ctx.strokeStyle = "rgba(114,242,255,0.65)";
            ctx.stroke();
            hex(R, 0, 0);
            ctx.fillStyle = "rgba(7,12,24,0.96)";
            ctx.fill();
            ctx.strokeStyle = "rgba(220,250,255,0.9)";
            ctx.lineWidth = 2.4;
            ctx.stroke();

            hex(R * 0.68, 0, 0);
            ctx.strokeStyle = "rgba(114,242,255,0.7)";
            ctx.lineWidth = 1.3;
            ctx.stroke();

            ctx.beginPath();
            ctx.moveTo(cx, cy - R * 0.42);
            ctx.lineTo(cx + R * 0.30, cy + R * 0.24);
            ctx.lineTo(cx - R * 0.30, cy + R * 0.24);
            ctx.closePath();
            ctx.fillStyle = "rgba(114,242,255,0.13)";
            ctx.fill();
            ctx.strokeStyle = "rgba(255,77,109,0.85)";
            ctx.lineWidth = 1.4;
            ctx.stroke();

            for (var j = -3; j <= 3; ++j) {
                var yy = cy + j * R * 0.12;
                ctx.beginPath();
                ctx.moveTo(cx - R * 0.50, yy);
                ctx.lineTo(cx + R * (0.32 + (j + 3) * 0.025), yy);
                ctx.strokeStyle = "rgba(114,242,255,0.16)";
                ctx.lineWidth = 1;
                ctx.stroke();
            }
        }
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.logoSize * 0.015
        text: "IN FALSUS"
        color: "#3dff4d6d"
        font.family: Theme.fontDisplay
        font.pixelSize: Math.max(17, root.logoSize * 0.095)
        font.weight: Font.ExtraBold
        font.letterSpacing: root.logoSize * 0.006
        anchors.horizontalCenterOffset: 2
    }
    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.logoSize * 0.015
        text: "IN FALSUS"
        color: "#5572f2ff"
        font.family: Theme.fontDisplay
        font.pixelSize: Math.max(17, root.logoSize * 0.095)
        font.weight: Font.ExtraBold
        font.letterSpacing: root.logoSize * 0.006
        anchors.horizontalCenterOffset: -2
    }
    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.logoSize * 0.015
        text: "IN FALSUS"
        color: "#ffffffff"
        font.family: Theme.fontDisplay
        font.pixelSize: Math.max(17, root.logoSize * 0.095)
        font.weight: Font.ExtraBold
        font.letterSpacing: root.logoSize * 0.006
    }

    Rectangle {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.logoSize * 0.29
        width: root.logoSize * 0.44
        height: 1
        color: "#8d72f2ff"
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
