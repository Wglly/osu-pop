import QtQuick
import "../core"

// Keep dropdowns aligned with the invoking widget, even near a screen edge.
Rectangle {
    id: surface
    property bool centered: false
    property real preferredWidth: 440
    readonly property real anchor: UIState.overlayAnchorX >= 0 ? UIState.overlayAnchorX
        : centered ? parent.width / 2 : parent.width - width / 2 - 14
    width: Math.min(preferredWidth, parent.width - 28)
    x: Math.max(14, Math.min(parent.width - width - 14, anchor - width / 2))
    y: Theme.barHeight + 10
    radius: Theme.corner(28)
    color: Theme.panelOpaque
    border.width: 1
    border.color: Theme.line
    opacity: visible ? 1 : 0
    Behavior on opacity { Glide { profile: "FastEffects" } }
    transform: Translate {
        y: surface.visible ? 0 : -22
        Behavior on y { Glide { profile: "DefaultSpatial" } }
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: {}
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: parent.radius
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.alpha(Theme.pink, 0.075) }
            GradientStop { position: 0.46; color: "transparent" }
        }
    }
    Rectangle {
        x: Math.min(parent.width - width - 34, Math.max(34, surface.anchor - surface.x - width / 2))
        y: 1
        width: 42
        height: 3
        radius: Theme.corner(2)
        color: Theme.pink
    }
}
