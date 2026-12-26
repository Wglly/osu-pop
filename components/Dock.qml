pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../core"

Item {
    id: root

    property alias pill: pill
    readonly property bool hovered: dockHover.hovered

    width: pill.width
    height: pill.height

    readonly property var pinned: {
        var out = [];
        var tokens = String(Settings.dockPinned || "").split(",");
        for (var i = 0; i < tokens.length; ++i) {
            var token = tokens[i].trim();
            if (token.length === 0) continue;
            var entry = root.findEntry(token);
            out.push({
                "match": token,
                "fallback": root.fallbackCommand(token),
                "icon": root.simplifiedIcon(token),
                "label": entry ? entry.name : token
            });
        }
        return out;
    }

    function findEntry(token) {
        if (!token) return null;
        var direct = DesktopEntries.heuristicLookup(token);
        if (direct) return direct;
        var apps = DesktopEntries.applications.values;
        var needle = String(token).toLowerCase();
        for (var i = 0; i < apps.length; ++i) {
            var e = apps[i];
            if (!e) continue;
            if (String(e.id).toLowerCase() === needle
                    || String(e.name).toLowerCase() === needle
                    || String(e.startupClass).toLowerCase() === needle)
                return e;
        }
        return null;
    }

    function fallbackCommand(token) {
        var s = String(token || "").toLowerCase();
        if (s.indexOf("nautilus") >= 0 || s.indexOf("file") >= 0) return "nautilus";
        if (s.indexOf("alacritty") >= 0 || s.indexOf("terminal") >= 0 || s.indexOf("foot") >= 0) return "alacritty";
        if (s.indexOf("brave") >= 0) return "brave-origin";
        if (s.indexOf("code") >= 0 || s.indexOf("editor") >= 0) return "code";
        if (s.indexOf("osu") >= 0) return "osu-lazer";
        if (s.indexOf("folia") >= 0) return "folia-major";
        return token;
    }

    function simplifiedIcon(token) {
        var s = String(token || "").toLowerCase();
        if (s.indexOf("terminal") >= 0 || s.indexOf("alacritty") >= 0 || s.indexOf("foot") >= 0) return "terminal";
        if (s.indexOf("nautilus") >= 0 || s.indexOf("file") >= 0 || s.indexOf("dolphin") >= 0) return "folder_open";
        if (s.indexOf("brave") >= 0 || s.indexOf("firefox") >= 0 || s.indexOf("chrom") >= 0) return "public";
        if (s.indexOf("code") >= 0 || s.indexOf("editor") >= 0) return "code";
        if (s.indexOf("osu") >= 0) return "sports_esports";
        return "apps";
    }

    function unpin(token) {
        var tokens = String(Settings.dockPinned || "").split(",");
        var out = [];
        for (var i = 0; i < tokens.length; ++i) {
            var t = tokens[i].trim();
            if (t.length > 0 && t !== token) out.push(t);
        }
        Settings.dockPinned = out.join(",");
        UIState.showToast(I18n.t("已从 Dock 移除"), token, "remove");
    }


    HoverHandler { id: dockHover }

    function startApp(app, entry, appId) {
        Sound.select()
        if (Compositor.focusApp(appId)) return
        if (entry) entry.execute()
        else Quickshell.execDetached([app.fallback])
        UIState.showToast(app.label, I18n.t("正在启动…"), "rocket_launch")
    }

    property Item hintTarget: null
    function hint(item, show) {
        if (show) {
            hintTarget = item
            Sound.hover()
        } else if (hintTarget === item) hintTarget = null
    }
    Rectangle {
        visible: root.hovered && root.hintTarget !== null && !pins.moving
        width: Math.min(300, label.implicitWidth + 26)
        height: 28
        x: root.hintTarget ? Math.max(-12, root.hintTarget.mapToItem(root, root.hintTarget.width / 2, 0).x - width / 2) : 0
        y: -height - 6
        radius: Theme.corner(14)
        color: Theme.panelOpaque
        border.width: 1
        border.color: Theme.line
        Text {
            id: label
            width: parent.width - 26
            elide: Text.ElideRight
            anchors.centerIn: parent
            text: root.hintTarget ? root.hintTarget.caption : ""
            color: Theme.text
            textFormat: Text.PlainText
            font.family: Theme.fontDisplay
            font.pixelSize: 12
            font.bold: true
        }
    }

    component EndButton: Rectangle {
        id: endButton
        required property bool primary
        readonly property string caption: I18n.t(primary ? "应用启动器" : "固定应用")
        width: primary ? 48 : 40
        height: width
        anchors.verticalCenter: parent.verticalCenter
        radius: Theme.corner(pointer.containsMouse ? 15 : height / 2)
        color: primary ? (pointer.containsMouse ? Theme.pinkLight : Theme.pink)
                       : pointer.containsMouse ? Theme.alpha(Theme.pink, 0.24) : Theme.panelFlat
        Behavior on color { Tint {} }
        Behavior on radius { Glide { profile: "FastSpatial" } }
        Symbol {
            anchors.centerIn: parent
            name: endButton.primary ? "apps" : "add"
            color: endButton.primary ? Theme.ink : Theme.pinkLight
            size: endButton.primary ? 26 : 23
        }
        MouseArea {
            id: pointer
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: root.hint(endButton, containsMouse)
            onClicked: {
                Sound.select()
                UIState.openLauncher(!endButton.primary)
            }
        }
    }

    Rectangle {
        id: pill
        width: pins.width + 132
        height: 66
        radius: Theme.corner(33)
        color: Theme.alpha(Theme.panelOpaque, 0.96)
        border.width: 1
        border.color: Theme.line
        EndButton { x: 9; primary: true }
        Rectangle {
            x: 66
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 26
            color: Theme.line
        }
        ListView {
            id: pins
            x: 74
            height: parent.height
            width: Math.min(count * 50, Math.max(100, Math.floor((root.parent.width / 2 - 306) / 50) * 50))
            orientation: ListView.Horizontal
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            model: root.pinned
            WheelHandler {
                onWheel: event => {
                    const d = event.angleDelta.y || event.angleDelta.x
                    if (d) pins.contentX = Math.max(0, Math.min(pins.contentWidth - pins.width, pins.contentX - Math.sign(d) * 50))
                }
            }
            delegate: Item {
                id: app
                required property var modelData
                readonly property var entry: root.findEntry(modelData.match)
                readonly property string caption: modelData.label
                readonly property string appId: entry ? (entry.startupClass || entry.id || modelData.match) : modelData.match
                readonly property bool running: Compositor.isAppRunning(appId)
                readonly property bool focused: running && String(Compositor.focusedWindow?.appId || "").toLowerCase() === appId.toLowerCase()
                width: 50
                height: pins.height
                HoverHandler {
                    id: over
                    onHoveredChanged: root.hint(app, hovered)
                }
                Rectangle {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: over.hovered ? -3 : 0
                    width: 46
                    height: width
                    radius: Theme.corner(16)
                    color: over.hovered ? "#22ffffff" : app.focused ? Theme.alpha(Theme.pink, 0.18) : "transparent"
                    Behavior on color { Tint {} }
                    Behavior on anchors.verticalCenterOffset { Glide { profile: "FastSpatial" } }
                    Symbol {
                        visible: icon.status !== Image.Ready
                        anchors.centerIn: parent
                        name: app.modelData.icon
                        size: 25
                    }
                    Image {
                        id: icon
                        anchors.centerIn: parent
                        source: app.entry && app.entry.icon ? Quickshell.iconPath(app.entry.icon, true) : ""
                        sourceSize: Qt.size(48, 48)
                        width: 31
                        height: width
                        scale: appMouse.pressed ? 0.95 : over.hovered ? 1.13 : 1
                        Behavior on scale { Glide { profile: "FastSpatial" } }
                        mipmap: true
                    }
                }
                Rectangle {
                    visible: app.running
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height - 8
                    width: app.focused ? 18 : 6
                    height: 4
                    radius: Theme.corner(2)
                    color: Theme.pink
                    Behavior on width { Glide { profile: "FastSpatial" } }
                }
                MouseArea {
                    id: appMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.startApp(app.modelData, app.entry, app.appId)
                }
                Rectangle {
                    visible: over.hovered
                    x: parent.width - width
                    y: 3
                    width: 18
                    height: width
                    radius: Theme.corner(9)
                    color: remove.containsMouse ? Theme.pinkDeep : Theme.panelFlat
                    border.width: 1
                    border.color: Theme.lineStrong
                    Symbol { anchors.centerIn: parent; name: "close"; size: 13 }
                    MouseArea {
                        id: remove
                        hoverEnabled: true
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.unpin(app.modelData.match)
                    }
                }
            }
        }
        Rectangle {
            visible: pins.contentWidth > pins.width
            y: parent.height - 3
            width: pins.width * pins.visibleArea.widthRatio
            x: pins.x + pins.width * pins.visibleArea.xPosition
            height: 2
            radius: Theme.corner(1)
            color: Theme.pinkLight
        }
        EndButton { x: parent.width - width - 11; primary: false }
    }
}
