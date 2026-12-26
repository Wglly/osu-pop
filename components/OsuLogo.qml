import QtQuick
import "../core"

Item {
    id: root

    property int logoSize: Theme.logoSize
    property bool interactive: true
    property bool pulsing: Settings.accentPulse && !Settings.reduceMotion && !MprisController.playing
    property bool hovered: mouse.containsMouse

    signal activated

    width: Math.round(logoSize * 1.37)
    height: width

    MusicSpectrum {
        id: spectrum
        diameter: root.logoSize
        anchors.centerIn: parent
        z: 2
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
        Behavior on opacity {
            Glide {
                profile: "SlowEffects"
            }
        }
        Behavior on scale {
            Glide {
                profile: "FastSpatial"
            }
        }
    }

    Item {
        id: audioBounce
        anchors.centerIn: parent
        z: 10
        width: root.logoSize
        height: width
        scale: spectrum.zoom
        anchors.verticalCenterOffset: spectrum.lift

        Item {
            id: pulseLayer
            anchors.fill: parent
            scale: 1.0

            SequentialAnimation on scale {
                running: root.visible && root.pulsing
                onRunningChanged: if (!running)
                    pulseLayer.scale = 1
                loops: Animation.Infinite
                NumberAnimation {
                    to: 1.018
                    duration: 760
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    to: 1.0
                    duration: 760
                    easing.type: Easing.InOutSine
                }
            }

            Item {
                id: hoverLayer
                anchors.fill: parent
                scale: root.hovered ? 1.045 : 1.0
                Behavior on scale {
                    Glide {
                        profile: "FastSpatial"
                    }
                }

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
                        GradientStop {
                            position: 0.0
                            color: "#ff82bd"
                        }
                        GradientStop {
                            position: 0.52
                            color: "#ff66aa"
                        }
                        GradientStop {
                            position: 1.0
                            color: "#e94c92"
                        }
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
                            var tris = [[-120, 30, 190, 30, 35, -120], [-55, 120, 175, 120, 60, -28], [-180, -62, 18, -62, -80, 88], [10, -150, 180, -50, 76, 98], [-190, 50, -20, 160, -150, 190]];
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

                AlbumDisc {
                    width: root.logoSize * 0.925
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
        width: root.logoSize * spectrum.zoom
        height: width
        anchors.verticalCenterOffset: spectrum.lift
        containmentMask: QtObject {
            function contains(point: point): bool {
                const r = mouse.width / 2;
                return Math.hypot(point.x - r, point.y - r) <= r;
            }
        }
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: Sound.hover()
        onClicked: {
            Sound.play("logo");
            if (!Settings.reduceMotion)
                bounce.restart();
            root.activated();
        }
    }

    SequentialAnimation {
        id: bounce
        Glide {
            target: hoverLayer
            property: "scale"
            to: 0.95
            profile: "FastEffects"
        }
        Glide {
            target: hoverLayer
            property: "scale"
            to: root.hovered ? 1.045 : 1.0
            profile: "DefaultSpatial"
        }
    }
}
