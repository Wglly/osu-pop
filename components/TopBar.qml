import QtQuick
import "../core"

Item {
    id: root

    height: Theme.barHeight
    width: parent ? parent.width : 1920

    readonly property var layout: TopBarLayout.parsed

    readonly property real fit: Math.min(Math.max(0.6, Math.min(1.6, Settings.topbarScale)),
        Math.max(1, width - 68) / Math.max(1, leftGroup.width + centerGroup.width + rightGroup.width),
        (height - 4) / 44)

    function componentFor(id) {
        if (id === "logo") return logoComp;
        if (id === "workspaces") return workspacesComp;
        if (id === "window") return windowComp;
        if (id === "clock") return clockComp;
        if (id === "media") return mediaComp;
        if (id === "status") return statusComp;
        if (id === "wifi") return wifiComp;
        if (id === "bluetooth") return bluetoothComp;
        if (id === "resources") return resourcesComp;
        if (id === "brightness") return brightnessComp;
        if (id === "weather") return weatherComp;
        if (id === "keepawake") return keepawakeComp;
        if (id === "visualizer") return visualizerComp;
        if (id === "bell") return bellComp;
        if (id === "profile") return profileComp;
        return null;
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Theme.corner(Settings.statusBarRadius)
        bottomRightRadius: Theme.corner(Settings.statusBarRadius)
        border.width: 1
        border.color: "#2effffff"
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Theme.inFalsus ? "#f2050712" : "#f21a1622" }
            GradientStop { position: 0.55; color: Theme.inFalsus ? "#e80a1020" : "#e8171320" }
            GradientStop { position: 1.0; color: Theme.inFalsus ? "#d9060b18" : "#d9100d17" }
        }
    }

    Row {
        id: leftGroup
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        height: 44
        spacing: 7
        scale: root.fit
        transformOrigin: Item.Left

        Repeater {
            model: root.layout.L
            delegate: Loader {
                required property string modelData
                sourceComponent: root.componentFor(modelData)
                height: 44
            }
        }
    }

    Row {
        id: centerGroup
        x: Math.max(32 + leftGroup.width * root.fit,
            Math.min((root.width - width * root.fit) / 2, root.width - 32 - (rightGroup.width + width) * root.fit))
        anchors.verticalCenter: parent.verticalCenter
        height: 44
        spacing: 6
        scale: root.fit
        transformOrigin: Item.Left

        Repeater {
            model: root.layout.C
            delegate: Loader {
                required property string modelData
                sourceComponent: root.componentFor(modelData)
                height: 44
            }
        }
    }

    Row {
        id: rightGroup
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        height: 44
        spacing: 4
        scale: root.fit
        transformOrigin: Item.Right

        Repeater {
            model: root.layout.R
            delegate: Loader {
                required property string modelData
                sourceComponent: root.componentFor(modelData)
                height: 44
            }
        }
    }

    Component { id: logoComp; TopBarLogo {} }
    Component { id: workspacesComp; TopBarWorkspaces {} }
    Component { id: windowComp; TopBarWindow {} }
    Component { id: clockComp; TopBarClock {} }
    Component { id: mediaComp; TopBarMedia {} }
    Component { id: statusComp; TopBarStatus {} }
    Component { id: wifiComp; TopBarWifi {} }
    Component { id: bluetoothComp; TopBarBluetooth {} }
    Component { id: resourcesComp; TopBarResources {} }
    Component { id: brightnessComp; TopBarBrightness {} }
    Component { id: weatherComp; TopBarWeather {} }
    Component { id: keepawakeComp; TopBarKeepAwake {} }
    Component { id: visualizerComp; TopBarVisualizer {} }
    Component { id: bellComp; TopBarBell {} }
    Component { id: profileComp; TopBarProfile {} }
}
