import QtQuick
import Quickshell
import "../core"

Item {
    id: root

    // Keep these independent from Settings.backgroundIndex. The settings
    // property changes before the signal is delivered, so binding currentIndex
    // to it makes switchTo() see the new index already and skip the animation.
    property int currentIndex: 0
    property int previousIndex: 0
    property real fade: 1
    property bool pendingFade: false

    anchors.fill: parent

    Component.onCompleted: {
        currentIndex = Settings.activeBackgroundIndex;
        previousIndex = currentIndex;
    }

    Connections {
        target: Settings
        function onBackgroundIndexChanged() {
            if (!Theme.inFalsus)
                root.switchTo(Settings.activeBackgroundIndex);
        }
        function onInFalsusBackgroundIndexChanged() {
            if (Theme.inFalsus)
                root.switchTo(Settings.activeBackgroundIndex);
        }
        function onUiThemeChanged() {
            root.switchTo(Settings.activeBackgroundIndex, true);
        }
    }

    function switchTo(index, force) {
        if (!force && index === root.currentIndex) return;
        if (index < 0 || index >= Theme.backgrounds.length) return;
        root.previousIndex = root.currentIndex;
        root.currentIndex = index;
        root.fade = 0;
        root.pendingFade = true;
        fadeAnim.stop();
        Qt.callLater(root.startFadeWhenReady);
    }

    function startFadeWhenReady() {
        if (!pendingFade) return;
        if (incomingImage.status === Image.Ready || incomingImage.status === Image.Error
                || incomingImage.status === Image.Null) {
            pendingFade = false;
            fadeAnim.restart();
        }
    }

    Timer {
        interval: 35000
        running: Settings.backgroundRotation && !Settings.reduceMotion
        repeat: true
        onTriggered: Settings.nextBackground()
    }

    NumberAnimation {
        id: fadeAnim
        target: root
        property: "fade"
        to: 1
        duration: Motion.ms("SlowEffects")
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curve("SlowEffects")
    }

    Item {
        id: zoomLayer
        anchors.fill: parent
        scale: 1.0

        SequentialAnimation on scale {
            running: !Settings.reduceMotion
            loops: Animation.Infinite
            NumberAnimation { to: 1.045; duration: 26000; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.0; duration: 26000; easing.type: Easing.InOutSine }
        }

        Image {
            anchors.fill: parent
            source: Theme.backgrounds[root.previousIndex] ? Theme.backgrounds[root.previousIndex].src : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
            opacity: 1 - root.fade
        }

        Image {
            id: incomingImage
            anchors.fill: parent
            source: Theme.backgrounds[root.currentIndex] ? Theme.backgrounds[root.currentIndex].src : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
            opacity: root.fade
            onStatusChanged: {
                if (status === Image.Ready)
                    root.startFadeWhenReady();
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#0e0a12"
        opacity: Settings.backgroundDim
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: "#cc09070c" }
            GradientStop { position: 0.16; color: "#2209070c" }
            GradientStop { position: 0.7; color: "#1a09070c" }
            GradientStop { position: 1.0; color: "#e609070c" }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: parent.width * 0.22
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#9e09070c" }
            GradientStop { position: 1.0; color: "#0009070c" }
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: parent.width * 0.20
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#0009070c" }
            GradientStop { position: 1.0; color: "#8c09070c" }
        }
    }

    Image {
        anchors.fill: parent
        source: Theme.triangles
        fillMode: Image.Tile
        opacity: Settings.triangles ? 0.20 : 0
        Behavior on opacity { Glide { profile: "SlowEffects" } }
        visible: opacity > 0.01

        SequentialAnimation on x {
            running: Settings.triangles && !Settings.reduceMotion
            loops: Animation.Infinite
            NumberAnimation { from: 0; to: -160; duration: 38000; easing.type: Easing.Linear }
            NumberAnimation { from: -160; to: 0; duration: 38000; easing.type: Easing.Linear }
        }
        SequentialAnimation on y {
            running: Settings.triangles && !Settings.reduceMotion
            loops: Animation.Infinite
            NumberAnimation { from: 0; to: 80; duration: 47000; easing.type: Easing.Linear }
            NumberAnimation { from: 80; to: 0; duration: 47000; easing.type: Easing.Linear }
        }
    }

    Item {
        anchors.fill: parent
        opacity: 0.30

        Rectangle {
            x: -parent.width * 0.12
            y: parent.height * 0.18
            width: parent.width * 0.5
            height: 2
            rotation: -17
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00ffffff" }
                GradientStop { position: 0.6; color: "#88ffffff" }
                GradientStop { position: 1.0; color: "#00ffffff" }
            }
            SequentialAnimation on opacity {
                running: !Settings.reduceMotion
                loops: Animation.Infinite
                NumberAnimation { from: 0.2; to: 0.85; duration: 5200; easing.type: Easing.InOutSine }
                NumberAnimation { from: 0.85; to: 0.2; duration: 5200; easing.type: Easing.InOutSine }
            }
        }

        Rectangle {
            x: parent.width * 0.72
            y: parent.height * 0.58
            width: parent.width * 0.38
            height: 1
            rotation: -17
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00ffffff" }
                GradientStop { position: 0.6; color: "#aaffb7d9" }
                GradientStop { position: 1.0; color: "#00ffffff" }
            }
            SequentialAnimation on opacity {
                running: !Settings.reduceMotion
                loops: Animation.Infinite
                NumberAnimation { from: 0.1; to: 0.72; duration: 6900; easing.type: Easing.InOutSine }
                NumberAnimation { from: 0.72; to: 0.1; duration: 6900; easing.type: Easing.InOutSine }
            }
        }
    }

    // faint animated star field, very light on the GPU
    Repeater {
        model: 22
        delegate: Image {
            required property int index
            source: Theme.star
            width: 4 + (index % 5) * 2
            height: width
            opacity: 0.10 + ((index * 7) % 10) * 0.022
            x: ((index * 173) % 1900) / 1920 * parent.width
            y: ((index * 97) % 1000) / 1080 * parent.height

            SequentialAnimation on y {
                running: !Settings.reduceMotion
                loops: Animation.Infinite
                NumberAnimation { from: 0; to: -26; duration: 12000 + index * 900; easing.type: Easing.InOutSine }
                NumberAnimation { from: -26; to: 0; duration: 12000 + index * 900; easing.type: Easing.InOutSine }
            }
        }
    }

}
