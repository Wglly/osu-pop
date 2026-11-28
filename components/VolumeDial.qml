import QtQuick
import "../core"

Item {
    id: root

    property real value: 0
    property bool active: true
    property bool muted: false
    property int dialSize: 116
    property string label: I18n.t("主音量")
    property color accent: Theme.pink

    width: dialSize
    height: dialSize

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "#c70d0a12"
        border.width: 1
        border.color: root.active ? "#33ff66aa" : "#18ffffff"
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            var c = width / 2;
            var r = width / 2 - 5;
            ctx.lineCap = "round";
            ctx.lineWidth = Math.max(2, width * 0.045);
            ctx.beginPath();
            ctx.arc(c, c, r, 0, Math.PI * 2);
            ctx.strokeStyle = "rgba(255,255,255,0.17)";
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(c, c, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * Math.max(0.001, Math.min(1, root.value)));
            ctx.strokeStyle = root.muted ? "#99ffffff" : (root.active ? "#ffff66aa" : "#ccffffff");
            ctx.stroke();
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    Connections {
        target: root
        function onValueChanged() { canvas.requestPaint(); }
        function onActiveChanged() { canvas.requestPaint(); }
        function onMutedChanged() { canvas.requestPaint(); }
    }

    Text {
        anchors.centerIn: parent
        text: root.muted ? "OFF" : (root.value >= 0.995 ? "MAX" : Math.round(root.value * 100))
        color: "#ffffffff"
        font.family: Theme.fontDisplay
        font.pixelSize: Math.round(root.dialSize * 0.20)
        font.weight: Font.ExtraBold
    }

    Rectangle {
        visible: root.label.length > 0
        anchors.left: parent.right
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        width: labelText.implicitWidth + 22
        height: 28
        radius: Theme.corner(14)
        color: "#d918131b"
        border.width: 1
        border.color: root.active ? "#66ff66aa" : "#22ffffff"

        Text {
            id: labelText
            anchors.centerIn: parent
            text: root.label
            color: root.active ? "#ffffffff" : "#aaffffff"
            font.family: Theme.fontDisplay
            font.pixelSize: 11
            font.weight: Font.Bold
        }
    }
}
