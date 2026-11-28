import QtQuick
import "../core"

Canvas {
    id: root

    property bool flipRight: false
    property bool flipBottom: false
    property color lineColor: "#3affffff"
    property real lineWidth: 1.2
    property real size: 18

    width: size
    height: size

    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        ctx.strokeStyle = root.lineColor;
        ctx.lineWidth = root.lineWidth;
        ctx.beginPath();
        var cx = root.flipRight ? width : 0;
        var cy = root.flipBottom ? height : 0;
        var start = root.flipRight ? (root.flipBottom ? Math.PI : Math.PI / 2)
                               : (root.flipBottom ? Math.PI * 1.5 : 0);
        var end = start + Math.PI / 2;
        ctx.arc(cx, cy, width - root.lineWidth, start, end, false);
        ctx.stroke();
    }

    onFlipRightChanged: requestPaint()
    onFlipBottomChanged: requestPaint()
    onLineColorChanged: requestPaint()
    Component.onCompleted: requestPaint()
}
