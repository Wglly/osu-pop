import QtQuick
import "../core"

Item {
    id: root

    property int logoSize: Theme.logoSize
    property var gestureHost: null
    property bool interactive: true
    readonly property bool hovered: mouse.containsMouse
    signal activated()

    width: Math.round(logoSize * 1.37)
    height: width

    MusicSpectrum {
        id: spectrum
        anchors.centerIn: parent
        diameter: root.logoSize * 0.93
    }

    Item {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: spectrum.lift
        width: parent.width
        height: parent.height
        scale: spectrum.zoom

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

        AlbumDisc { width: root.logoSize * 0.94 }
    }

    LogoPointer {
        id: mouse
        host: root.gestureHost
        width: root.logoSize * spectrum.zoom
        height: width
        anchors.verticalCenterOffset: spectrum.lift
        enabled: root.interactive
        onClicked: {
            if (held) return
            Sound.play("logo");
            root.activated();
        }
    }
}
