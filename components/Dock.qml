pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../core"

Item {
    id: root

    property alias pill: pill
    property var now: new Date()
    property bool hovered: false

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


    HoverHandler {
        id: dockHover
        onHoveredChanged: root.hovered = hovered
    }

    Rectangle {
        id: pill
        width: dockRow.implicitWidth + 18
        height: 58
        radius: Theme.corner(18)
        color: Theme.inFalsus ? "#e6080d1a" : "#e6211b28"
        border.width: 1
        border.color: "#2effffff"

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#0effffff" }
                GradientStop { position: 1.0; color: "#00000000" }
            }
        }

        Row {
            id: dockRow
            anchors.centerIn: parent
            spacing: 3

            Item {
                width: 44
                height: 44
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.corner(13)
                    color: launcherMouse.containsMouse ? Theme.pink : "#26ff66aa"
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Symbol {
                    anchors.centerIn: parent
                    name: "apps"
                    size: 23
                    color: launcherMouse.containsMouse ? "#ff1a1420" : "#ffffffff"
                }
                MouseArea {
                    id: launcherMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: Sound.hover()
                    onClicked: {
                        Sound.select();
                        UIState.openLauncher(false);
                    }
                }
                Rectangle {
                    visible: launcherMouse.containsMouse
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.top
                    anchors.bottomMargin: 9
                    width: 76
                    height: 28
                    radius: Theme.corner(14)
                    color: "#f018131b"
                    z: 60
                    Text {
                        anchors.centerIn: parent
                        text: I18n.t("应用启动器")
                        color: Theme.textSoft
                        font.family: Theme.fontBody
                        font.pixelSize: 10
                    }
                }
            }

            Rectangle { width: 1; height: 28; color: "#22ffffff"; anchors.verticalCenter: parent.verticalCenter }

            Repeater {
                model: root.pinned
                delegate: Item {
                    id: appDelegate
                    required property var modelData

                    readonly property var entry: root.findEntry(modelData.match)
                    readonly property string appId: entry ? (entry.startupClass || entry.id || modelData.match) : modelData.match
                    readonly property bool running: Compositor.isAppRunning(appId)
                    readonly property bool hovered: appMouse.containsMouse

                    width: 44
                    height: 44
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.corner(13)
                        color: appDelegate.hovered ? "#26ffffff" : "transparent"
                        border.width: appDelegate.running ? 1 : 0
                        border.color: "#66ff66aa"
                        Behavior on color { ColorAnimation { duration: 140 } }
                    }

                    Symbol {
                        anchors.centerIn: parent
                        visible: appIcon.status !== Image.Ready
                        name: appDelegate.modelData.icon
                        size: 23
                        color: "#ffffffff"
                        opacity: 0.9
                    }
                    Image {
                        id: appIcon
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        source: appDelegate.entry && appDelegate.entry.icon ? Quickshell.iconPath(appDelegate.entry.icon, true) : ""
                        smooth: true
                        sourceSize.width: 30
                        sourceSize.height: 30
                        mipmap: true
                    }

                    Rectangle {
                        visible: appDelegate.running
                        width: 5
                        height: 5
                        radius: Theme.corner(3)
                        color: Theme.pink
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: -4
                    }

                    MouseArea {
                        id: appMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: Sound.hover()
                        onClicked: {
                            Sound.select();
                            if (appDelegate.entry && Compositor.focusApp(appDelegate.appId)) {
                                UIState.showToast(appDelegate.entry.name, I18n.t("已切换至运行中的窗口"), "window");
                                return;
                            }
                            var fallback = String(appDelegate.modelData.fallback || "");
                            var token = String(appDelegate.modelData.match || "");
                            if (fallback.length > 0 && fallback !== token) {
                                // Pinned entries can resolve to a DesktopEntry whose
                                // execute() is unreliable under some environments.
                                // Known pins get their stable binary command.
                                Quickshell.execDetached([fallback]);
                                UIState.showToast(appDelegate.modelData.label, I18n.t("正在启动…"), "rocket_launch");
                            } else if (appDelegate.entry) {
                                appDelegate.entry.execute();
                                UIState.showToast(appDelegate.entry.name, I18n.t("正在启动…"), "rocket_launch");
                            } else {
                                Quickshell.execDetached([fallback]);
                            }
                        }
                    }

                    Rectangle {
                        visible: appDelegate.hovered
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: -3
                        anchors.rightMargin: -3
                        width: 17
                        height: 17
                        radius: 9
                        color: "#e6262030"
                        border.width: 1
                        border.color: "#55ffffff"
                        z: 8

                        Symbol {
                            anchors.centerIn: parent
                            name: "close"
                            size: 11
                            color: "#ffffffff"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.unpin(appDelegate.modelData.match)
                        }
                    }

                    Rectangle {
                        visible: appDelegate.hovered
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.top
                        anchors.bottomMargin: 9
                        width: appLabel.implicitWidth + 22
                        height: 28
                        radius: Theme.corner(14)
                        color: "#f018131b"
                        z: 60
                        Text {
                            id: appLabel
                            anchors.centerIn: parent
                            text: appDelegate.entry ? appDelegate.entry.name : appDelegate.modelData.label
                            color: Theme.textSoft
                            font.family: Theme.fontBody
                            font.pixelSize: 10
                        }
                    }
                }
            }

            Item {
                width: 44
                height: 44
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.corner(13)
                    color: plusMouse.containsMouse ? "#26ffffff" : "transparent"
                    border.width: 1
                    border.color: "#22ffffff"
                }
                Symbol {
                    anchors.centerIn: parent
                    name: "add"
                    size: 22
                    color: plusMouse.containsMouse ? Theme.pinkLight : "#ccffffff"
                }
                MouseArea {
                    id: plusMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: Sound.hover()
                    onClicked: {
                        Sound.select();
                        UIState.openLauncher(true);
                    }
                }
                Rectangle {
                    visible: plusMouse.containsMouse
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.top
                    anchors.bottomMargin: 9
                    width: 76
                    height: 28
                    radius: Theme.corner(14)
                    color: "#f018131b"
                    z: 60
                    Text {
                        anchors.centerIn: parent
                        text: I18n.t("固定应用")
                        color: Theme.textSoft
                        font.family: Theme.fontBody
                        font.pixelSize: 10
                    }
                }
            }
        }
    }
}
