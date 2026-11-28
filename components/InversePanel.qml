import QtQuick
import "../core"

Canvas {
    id: root

    property string mode: "right" // right | left | bottom
    property color fillColor: "#f51a1523"
    property color strokeColor: "#2effffff"
    property real normalRadius: Theme.corner(24)
    property real inverseRadius: Theme.corner(28)
    property bool showStroke: true

    onModeChanged: requestPaint()
    onFillColorChanged: requestPaint()
    onStrokeColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onNormalRadiusChanged: requestPaint()
    onInverseRadiusChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        var W = width, H = height;
        var r = inverseRadius, n = normalRadius;
        ctx.beginPath();

        if (mode === "right") {
            // Screen edge on the right: concave top-right and bottom-right.
            ctx.moveTo(0, 0);
            ctx.lineTo(W - r, 0);
            ctx.arc(W, 0, r, Math.PI, Math.PI / 2, true);
            ctx.lineTo(W, H - r);
            ctx.arc(W, H, r, Math.PI * 1.5, Math.PI, true);
            ctx.lineTo(n, H);
            ctx.quadraticCurveTo(0, H, 0, H - n);
            ctx.lineTo(0, 0);
        } else if (mode === "left") {
            // Screen edge on the left: concave top-left and bottom-left.
            ctx.moveTo(r, 0);
            ctx.arc(0, 0, r, 0, Math.PI / 2, false);
            ctx.lineTo(0, H - r);
            ctx.arc(0, H, r, Math.PI * 1.5, Math.PI * 2, false);
            ctx.lineTo(W, H);
            ctx.lineTo(W, 0);
            ctx.lineTo(r, 0);
        } else {
            // Screen edge at the bottom: concave bottom-left and bottom-right.
            ctx.moveTo(n, 0);
            ctx.quadraticCurveTo(0, 0, 0, n);
            ctx.lineTo(0, H - r);
            ctx.arc(0, H, r, Math.PI, Math.PI / 2, false);
            ctx.lineTo(W - r, H);
            ctx.arc(W, H, r, Math.PI, Math.PI * 1.5, false);
            ctx.lineTo(W, n);
            ctx.quadraticCurveTo(W, 0, W - n, 0);
            ctx.lineTo(n, 0);
        }

        ctx.closePath();
        var grad = ctx.createLinearGradient(0, 0, 0, H);
        grad.addColorStop(0, Qt.lighter(fillColor, 1.06));
        grad.addColorStop(0.5, fillColor);
        grad.addColorStop(1, Qt.darker(fillColor, 1.04));
        ctx.fillStyle = grad;
        ctx.fill();
        if (showStroke) {
            ctx.strokeStyle = root.strokeColor;
            ctx.lineWidth = 1;
            ctx.stroke();
        }
    }
}
