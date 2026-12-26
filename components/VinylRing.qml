import QtQuick
import "../core"

Item {
    id: ring
    visible: Vinyl.live
    height: width
    readonly property real fraction: seek.pressed && !seek.marking ? seek.preview : MprisController.progress
    readonly property color accent: Vinyl.accent
    readonly property real start: Vinyl.a
    readonly property real end: Vinyl.b
    onFractionChanged: face.requestPaint()
    onStartChanged: face.requestPaint()
    onEndChanged: face.requestPaint()
    onAccentChanged: face.requestPaint()
    onVisibleChanged: face.requestPaint()
    Canvas {
        id: face
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            const c=width/2, r=c-13
            function angle(f) { return (2*f - 0.5)*Math.PI }
            function arc(from,to,color,size) {
                ctx.beginPath()
                ctx.lineCap="round"
                ctx.lineWidth=size
                ctx.strokeStyle=color
                ctx.arc(c,c,r,angle(from),angle(to))
                ctx.stroke()
            }
            arc(0,1,"#a517131c",12)
            arc(0,1,"#80ffffff",3)
            arc(0,ring.fraction,ring.accent,7)
            if (ring.start>=0) arc(ring.start,ring.end<0 ? ring.start+0.006 : ring.end,Theme.gold,9)
            arc(ring.fraction,ring.fraction+0.001,"white",13)
        }
    }
    MouseArea {
        id: seek
        anchors.fill: parent
        enabled: Vinyl.seekable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        property real preview: 0
        property bool marking: false
        property string key
        containmentMask: QtObject {
            function contains(point: point): bool {
                const c=ring.width/2
                return Math.abs(Math.hypot(point.x-c,point.y-c) - c + 13) <= 16
            }
        }
        function update(mouse) {
            preview = (Math.atan2(mouse.x-width/2, height/2-mouse.y)/(2*Math.PI)+1)%1
        }
        onPressed: mouse => {
            marking = mouse.button === Qt.RightButton || !!(mouse.modifiers & Qt.ShiftModifier)
            key = Vinyl.track
            update(mouse)
        }
        onPositionChanged: mouse => update(mouse)
        onReleased: mouse => {
            if (key !== Vinyl.track || !Vinyl.live) return
            update(mouse)
            if (marking) Vinyl.mark(preview)
            else { Vinyl.clear(); MprisController.seek(preview) }
        }
    }
    Rectangle {
        visible: seek.containsMouse || seek.pressed || Settings.vinylMode === 2 || Vinyl.a >= 0
        width: Math.min(520, Math.max(168, info.implicitWidth + 40))
        height: 46
        y: parent.height + 12
        anchors.horizontalCenter: parent.horizontalCenter
        radius: Theme.corner(23); color: Theme.panel
        border.color: ring.accent
        Text {
            id: info
            anchors.centerIn: parent
            width: parent.width - 30
            horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
            color: "white"; font.weight: Font.DemiBold; font.pixelSize: 16
            textFormat: Text.PlainText
            function time(f) {return MprisController.formatTime(f*MprisController.length)}
            text: seek.containsMouse || seek.pressed ? time(seek.preview)+"  /  "+time(1)
                  : Vinyl.a >= 0 ? "A  "+time(Vinyl.a)+"    •    B  "+(Vinyl.b >= 0 ? time(Vinyl.b) : "…")
                  : LyricsService.currentLine || MprisController.title
        }
    }
}
