import QtQuick
import "../core"

Item {
    id: root

    property string label: ""
    property string icon: "star"
    property color accent: Theme.purple
    property color labelColor: "#ffffff"
    property string mode: "normal" // normal | settings | back | play
    property int expandedWidth: Theme.buttonWidth
    property bool open: true
    property string hint: ""
    property real shear: 18
    property real iconScale: -1

    signal clicked()

    width: open ? expandedWidth : 0
    height: Theme.buttonHeight
    opacity: Math.max(0, Math.min(1, (width - 18) / Math.max(1, expandedWidth - 18)))
    z: hovered ? 20 : 1

    readonly property bool hovered: mouse.containsMouse && width > 100
    readonly property real contentOpacity: Math.max(0, Math.min(1, (width - 46) / 110))

    Behavior on width { NumberAnimation { duration: 540; easing.type: Easing.OutQuint } }
    Behavior on opacity { NumberAnimation { duration: 220 } }

    // The coloured layer is sheared, exactly like osu!'s menu wedges. Its top
    // right corner tucks under the next button, making the seams diagonal.
    Rectangle {
        id: bg
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: root.width + 1
        transformOrigin: Item.BottomLeft
        transform: Matrix4x4 {
            matrix: Qt.matrix4x4(1, 0, 0, 0,
                                 -root.shear / Math.max(1, root.height), 1, 0, 0,
                                 0, 0, 1, 0,
                                 0, 0, 0, 1)
        }
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.lighter(root.accent, 1.08) }
            GradientStop { position: 0.55; color: root.accent }
            GradientStop { position: 1.0; color: Qt.darker(root.accent, 1.10) }
        }
        scale: root.hovered ? 1.012 : 1.0
        Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutQuint } }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 1
            color: "#24ffffff"
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: "#22000000"
        }
        Rectangle {
            anchors.fill: parent
            color: "#ffffff"
            opacity: root.hovered ? 0.11 : 0
            Behavior on opacity { NumberAnimation { duration: 160 } }
        }
    }

    Item {
        id: clipped
        width: root.width
        height: root.height
        clip: true
        anchors.left: parent.left
        anchors.top: parent.top

        Item {
            id: iconHolder
            width: 58
            height: 58
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.mode === "settings" ? 27 : 25
            opacity: root.contentOpacity
            scale: root.iconScale >= 0 ? root.iconScale : (root.hovered ? 1.14 : 1.0)
            Behavior on scale { NumberAnimation { duration: 360; easing.type: Easing.OutElastic } }

            Image {
                visible: root.mode === "play"
                anchors.centerIn: parent
                width: 43
                height: 43
                source: Theme.logo
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            IconBadge {
                visible: root.mode !== "play" && root.mode !== "settings"
                anchors.centerIn: parent
                size: 46
                iconSize: 23
                icon: root.icon
                borderColor: "#ffffff"
                borderWidth: 1.3
            }

            Symbol {
                visible: root.mode === "settings"
                anchors.centerIn: parent
                name: root.icon
                size: 32
                color: "#ffffff"
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.mode === "settings" ? 24 : 20
            width: parent.width - 18
            text: root.label
            color: root.labelColor
            opacity: root.contentOpacity
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            font.family: Theme.fontDisplay
            font.pixelSize: root.mode === "settings" ? 16 : 18
            font.weight: Font.Bold
            font.letterSpacing: 0.4
        }
    }

    Rectangle {
        id: hintBubble
        visible: root.hovered && root.hint.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 12
        width: hintText.implicitWidth + 26
        height: 34
        radius: Theme.corner(17)
        color: "#eb18131b"
        border.width: 1
        border.color: "#22ffffff"
        z: 50

        Text {
            id: hintText
            anchors.centerIn: parent
            text: root.hint
            color: Theme.textSoft
            font.family: Theme.fontBody
            font.pixelSize: 11
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.width > 100
        cursorShape: Qt.PointingHandCursor
        onEntered: Sound.hover()
        onClicked: root.clicked()
    }
}
