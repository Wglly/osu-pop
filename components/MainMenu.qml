import QtQuick
import Quickshell
import "../core"

Item {
    id: root

    readonly property bool active: Settings.centerBarEnabled && UIState.menuVisible && Compositor.centerBarAvailable
    readonly property real fitScale: Math.min(Settings.centerBarScale,
        Math.max(0.1, (width - 72) / (200 + Theme.logoSize + Theme.buttonWidth * 4)), height / 580)

    anchors.fill: parent
    visible: opacity > 0.001
    enabled: active && !UIState.bottomDrawerOpen && !UIState.overlay
    opacity: active ? 1 : 0
    Behavior on opacity { Glide { profile: "SlowEffects" } }

    readonly property string state: UIState.menuState
    property alias rowItem: row
    readonly property real logoX: active ? width/2 + (logoSlot.x+logoSlot.width/2-row.width/2)*row.scale : width/2
    property alias logoItem: osuLogoComponent
    property int hoveredSlot: -1

    function openMenuRow() {
        return state !== "initial";
    }

    onActiveChanged: {
        if (!active)
            hoveredSlot = -1;
    }
    onStateChanged: {
        if (state === "initial")
            hoveredSlot = -1;
    }

    function slotEnabled(index) {
        var enabled = [
            Settings.showCenterGame,
            Settings.showCenterFiles,
            Settings.showCenterTerminal,
            Settings.showCenterCollapse
        ];
        return enabled[index] === true;
    }

    function activateSlot(index) {
        if (index === 3) {
            Sound.back()
            UIState.menuState = "initial"
            return
        }
        Sound.select(index === 0 ? "play" : "select")
        if (index === 0) {
            Game.launch()
            return
        }
        if (!Settings.bottomDrawerEnabled) {
            UIState.settingsSection = 5
            UIState.openOverlay("settings")
            return
        }
        UIState.menuState = "initial"
        UIState.bottomDrawerTool = index === 1 ? "files" : "terminal"
        UIState.openBottomDrawer()
    }

    function slotLabel(index) {
        return I18n.t(["游戏", "文件", "终端", "收起"][index] || "");
    }

    function slotIcon(index) {
        return ["sports_esports", "folder_open", "terminal", "keyboard_arrow_down"][index] || "apps";
    }

    function slotAccent(index) {
        return (Theme.inFalsus ? [Theme.purple, Theme.gold, Theme.lime, Theme.exitPink] : ["#7053d6", "#efa618", "#98bf18", "#ed408b"])[index] || Theme.purple;
    }

    function slotHint(index) {
        return I18n.t(["启动 osu!lazer", "打开底部文件管理器", "打开底部终端面板", "收起中间栏，回到 osu! 标志"][index] || "");
    }

    WheelHandler {
        onWheel: event => {
            if (!event.angleDelta.y) return
            Audio.adjust(Math.max(-3, Math.min(3, event.angleDelta.y / 120)) * 0.03)
            event.accepted = true
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        z: -2
        onClicked: {
            if (UIState.menuState !== "initial") {
                Sound.back();
                UIState.menuState = "initial";
            }
        }
    }

    Rectangle {
        id: strip
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 16
        width: parent.width
        height: Theme.menuStripHeight * root.fitScale
        color: Theme.inFalsus ? "#e6080d1a" : "#cf211b2a"
        Behavior on height { Glide { profile: "DefaultSpatial" } }
        opacity: root.state === "initial" ? 0 : 1
        visible: opacity > 0.01
        Behavior on opacity { Glide { profile: "SlowEffects" } }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#0bffffff" }
                GradientStop { position: 0.5; color: "#00ffffff" }
                GradientStop { position: 1.0; color: "#20000000" }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 1
            color: "#16ffffff"
        }
    }

    Row {
        id: row
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: 0
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 16
        spacing: 0
        z: 5
        scale: root.fitScale
        transformOrigin: Item.Center
        Behavior on scale { Glide { profile: "DefaultSpatial" } }

        MenuButton {
            open: root.openMenuRow() && Settings.showCenterSettings
            expandedWidth: 200
            label: I18n.t("设置")
            mode: "settings"
            icon: "settings"
            accent: Theme.settingsGrey
            caption: "OPTIONS"
            hint: "打开 shell 设置"
            shear: Theme.inFalsus ? 0 : Settings.centerBarShear
            onClicked: {
                Sound.select();
                UIState.settingsSection = 0;
                UIState.openOverlay("settings");
            }
        }

        Item {
            id: logoSlot
            z: 30
            width: Theme.logoSize - 30
            height: Theme.menuStripHeight

            VinylRing {
                anchors.centerIn: parent
                z: 40
                width: Theme.logoSize * (root.state === "initial" ? 1.18 : 1) * 1.29
                visible: Vinyl.live && !wheel.visible
                Behavior on width { Glide { profile: "SlowSpatial" } }
            }
            OsuLogo {
                id: osuLogoComponent
                visible: !Theme.inFalsus
                anchors.centerIn: parent
                logoSize: Theme.logoSize
                scale: UIState.menuState === "initial" ? 1.18 : 1.0
                Behavior on scale { Glide { profile: "SlowSpatial" } }
                gestureHost: root
                onActivated: root.tap()
            }
            InFalsusLogo {
                visible: Theme.inFalsus
                anchors.centerIn: parent
                logoSize: Theme.logoSize
                scale: UIState.menuState === "initial" ? 1.08 : 0.94
                Behavior on scale { Glide { profile: "SlowSpatial" } }
                gestureHost: root
                onActivated: root.tap()
            }
        }

        Repeater {
            model: 4
            delegate: MenuButton {
                required property int index
                open: root.openMenuRow() && root.slotEnabled(index)
                expandedWidth: Theme.buttonWidth
                shear: Theme.inFalsus ? 0 : Settings.centerBarShear
                iconScale: root.hoveredSlot === index
                    ? 1.17
                    : (root.hoveredSlot >= 0 ? 0.94 : -1)
                onHoveredChanged: {
                    if (hovered)
                        root.hoveredSlot = index;
                    else if (root.hoveredSlot === index)
                        root.hoveredSlot = -1;
                }
                label: root.slotLabel(index)
                icon: root.slotIcon(index)
                accent: root.slotAccent(index)
                caption: ["PLAY", "FILES", "TERMINAL", "BACK"][index]
                mode: "normal"
                hint: root.slotHint(index)
                onClicked: root.activateSlot(index)
            }
        }
    }

    function doubleTap() { single.stop(); MprisController.toggle() }
    function tap() {
        if (Settings.vinylMode > 0 && MprisController.hasPlayer) {
            if (single.running) { single.stop(); MprisController.toggle() }
            else single.start()
        } else toggleRow()
    }
    function toggleRow() {
        UIState.menuState = root.state === "initial" ? "top" : "initial"
    }
    Timer { id: single; interval: 310; onTriggered: root.toggleRow() }
    function beginSlide() {
        if (!root.enabled) return
        single.stop()
        wheel.visible = true
    }
    function cancelSlide() { wheel.visible = false }
    onEnabledChanged: if (!enabled) { cancelSlide(); single.stop() }
    function clearSelection() { wheel.selected = -1; wheel.following = -1 }
    function slide(point,finish) {
        if (!wheel.visible) return
        const hit = wheel.selectAt(point.x,point.y)
        if (!finish) return
        cancelSlide()
        if (hit >= 0) {
            Sound.select()
            SliderLaunch.run(hit)
        }
    }
    ActionWheel {
        id: wheel
        cx: Math.max(300*unit,Math.min(width-300*unit,root.logoX))
        anchors.fill: parent
        visible: false
        z: 100
        actions: SliderLaunch.tracks.map(t => ({label:t.label, icon: SliderLaunch.icons[t.icon], accent:SliderLaunch.colors[t.color]}))
        heading: "Slider Launch"
        detail: SliderLaunch.tr("回到中心取消", "Return to cancel")
    }
}
