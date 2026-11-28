import QtQuick
import "../core"

Rectangle {
    id: root

    property string mode: "right" // right | left | bottom
    property color fillColor: "#f51a1523"
    property color strokeColor: "#2effffff"
    property real normalRadius: Theme.corner(24)
    property bool showStroke: true

    color: fillColor
    border.width: showStroke ? 1 : 0
    border.color: strokeColor

    // The side touching the screen is deliberately square. Only the inner
    // corners are rounded, so the roundings live at component junctions.
    topLeftRadius: mode === "left" ? 0 : normalRadius
    bottomLeftRadius: (mode === "left" || mode === "bottom") ? 0 : normalRadius
    topRightRadius: mode === "right" ? 0 : normalRadius
    bottomRightRadius: (mode === "right" || mode === "bottom") ? 0 : normalRadius
}
