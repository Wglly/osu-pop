pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import QtQuick.Controls
import "../core"
import "../components"

FocusScope {
    id: root

    property string query: ""

    anchors.fill: parent
    focus: true

    readonly property var allApps: {
        var src = DesktopEntries.applications.values;
        var out = [];
        for (var i = 0; i < src.length; ++i) {
            if (!src[i] || src[i].noDisplay) continue;
            if (!src[i].name || src[i].name.length === 0) continue;
            out.push(src[i]);
        }
        out.sort(function(a, b) { return String(a.name).localeCompare(String(b.name)); });
        return out;
    }

    property int token: 0
    property int acceptedToken: -1
    property bool waiting: false
    property var matches: []
    readonly property var filteredApps: query.trim() ? matches : allApps

    function rebuild() {
        const entries = allApps.map(e => ({
            name: e.name,
            metadata: [e.genericName, e.id, e.execString, e.categories, e.keywords].join(" ")
        }))
        Backend.request({op: "index", apps: entries})
        search()
    }

    function search() {
        token++
        acceptedToken = -1
        waiting = !!query.trim()
        matches = []
        appGrid.currentIndex = waiting || !allApps.length ? -1 : 0
        appGrid.positionViewAtBeginning()
        if (waiting) Backend.request({op: "search", query: query, token: token})
    }

    Connections {
        target: Backend
        function onConnected() { root.rebuild() }
        function onMatches(result) {
            if (result.token !== root.token) return
            root.matches = result.indices.map(i => root.allApps[i])
            root.waiting = false
            appGrid.currentIndex = root.matches.length ? 0 : -1
            appGrid.positionViewAtBeginning()
            if (root.acceptedToken === root.token && root.visible && root.matches.length)
                root.launch(root.matches[0])
        }
    }

    onAllAppsChanged: Qt.callLater(root.rebuild)
    readonly property bool pinMode: UIState.launcherPinMode

    function launch(entry) {
        if (!entry) return;
        Sound.select();
        if (pinMode) {
            var token = entry.id || entry.name;
            var tokens = String(Settings.dockPinned || "").split(",");
            var list = [];
            for (var i = 0; i < tokens.length; ++i) {
                var t = tokens[i].trim();
                if (t.length > 0) list.push(t);
            }
            if (list.indexOf(token) < 0)
                list.push(token);
            Settings.dockPinned = list.join(",");
            UIState.launcherPinMode = false;
            UIState.closeOverlay();
            UIState.showToast(I18n.t("已固定到 Dock"), entry.name, "push_pin");
            return;
        }
        entry.execute();
        UIState.closeOverlay();
    }

    function focusInput() {
        searchInput.forceActiveFocus();
    }

    onQueryChanged: search()
    Component.onCompleted: {
        Qt.callLater(root.rebuild)
        focusInput();
        appGrid.currentIndex = 0;
    }

    Connections {
        target: UIState
        function onOverlayChanged() {
            if (UIState.overlay !== "launcher")
                UIState.launcherPinMode = false;
            if (UIState.overlay === "launcher") {
                root.query = "";
                searchInput.text = "";
                appGrid.currentIndex = 0;
                Qt.callLater(root.focusInput);
            }
        }
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: Math.min(1020, parent.width - 120)
        height: Math.min(690, parent.height - 130)
        radius: Theme.corner(26)
        color: Theme.panel
        border.width: 1
        border.color: "#2effffff"
        opacity: root.visible ? 1 : 0
        scale: root.visible ? 1 : 0.965
        Behavior on opacity { Glide { profile: "DefaultEffects" } }
        Behavior on scale { Glide { profile: "DefaultSpatial" } }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#10ffffff" }
                GradientStop { position: 0.45; color: "#00ffffff" }
                GradientStop { position: 1.0; color: "#07000000" }
            }
        }

        Item {
            id: header
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 86

            Image {
                anchors.left: parent.left
                anchors.leftMargin: 26
                anchors.verticalCenter: parent.verticalCenter
                width: 42
                height: 42
                source: Theme.logo
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 80
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0

                Text {
                    text: I18n.t("启动器")
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 24
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: root.pinMode
                    ? I18n.t("点击应用固定到 Dock")
                    : "APP LAUNCHER  ·  PRESS ESC TO CLOSE"
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 9
                    font.letterSpacing: 1.1
                }
            }

            BarButton {
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                icon: "close"
                tooltip: I18n.t("关闭")
                buttonSize: 36
                onClicked: UIState.closeOverlay()
            }
        }

        Rectangle {
            id: searchBar
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.leftMargin: 26
            anchors.right: parent.right
            anchors.rightMargin: 26
            height: 62
            radius: Theme.corner(18)
            color: "#26ffffff"
            border.width: searchInput.activeFocus ? 1.5 : 1
            border.color: searchInput.activeFocus ? "#aaff66aa" : "#26ffffff"

            Symbol {
                id: searchIcon
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 24
                color: searchInput.activeFocus ? Theme.pinkLight : Theme.textMuted
            }

            TextInput {
                id: searchInput
                anchors.left: searchIcon.right
                anchors.leftMargin: 12
                anchors.right: clearButton.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                height: parent.height
                verticalAlignment: TextInput.AlignVCenter
                color: "#ffffffff"
                selectionColor: Theme.pink
                selectedTextColor: "#ff1a1420"
                font.family: Theme.fontDisplay
                font.pixelSize: 19
                font.weight: Font.DemiBold
                clip: true
                focus: true
                onTextChanged: root.query = text
                onAccepted: {
                    if (root.waiting) { root.acceptedToken = root.token; return }
                    if (appGrid.currentIndex >= 0 && appGrid.currentIndex < root.filteredApps.length)
                        root.launch(root.filteredApps[appGrid.currentIndex]);
                }
                Keys.onPressed: event => {
                    if (searchInput.inputMethodComposing) return
                    if (event.key === Qt.Key_Down) {
                        appGrid.moveCurrentIndexDown();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Up) {
                        appGrid.moveCurrentIndexUp();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Right && searchInput.cursorPosition === searchInput.length) {
                        appGrid.moveCurrentIndexRight();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Left && searchInput.cursorPosition === 0) {
                        appGrid.moveCurrentIndexLeft();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Escape) {
                        UIState.closeOverlay();
                        event.accepted = true;
                    }
                }

                Text {
                    visible: searchInput.text.length === 0
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("搜索应用程序、类别或命令…")
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 18
                }
            }

            Item {
                id: clearButton
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 28
                height: 28
                visible: searchInput.text.length > 0
                Symbol {
                    anchors.centerIn: parent
                    name: "close"
                    size: 17
                    color: Theme.textMuted
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        searchInput.text = "";
                        searchInput.forceActiveFocus();
                    }
                }
            }
        }

        Item {
            id: gridArea
            anchors.top: searchBar.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: footer.top
            anchors.margins: 26
            anchors.topMargin: 16

            GridView {
                id: appGrid
                anchors.fill: parent
                cellWidth: Math.max(148, Math.floor(width / 5))
                cellHeight: 112
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.filteredApps
                currentIndex: -1
                focus: false
                highlightFollowsCurrentItem: true
                highlightMoveDuration: Motion.ms("FastEffects")

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }

                delegate: Item {
                    id: appDelegate
                    required property var modelData
                    required property int index
                    width: appGrid.cellWidth
                    height: appGrid.cellHeight

                    readonly property bool hovered: appMouse.containsMouse
                    readonly property bool selected: appGrid.currentIndex === appDelegate.index

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 6
                        radius: Theme.corner(16)
                        color: appDelegate.hovered || appDelegate.selected ? "#22ffffff" : "#08ffffff"
                        border.width: appDelegate.hovered || appDelegate.selected ? 1.2 : 0
                        border.color: appDelegate.selected ? "#aaff66aa" : "#22ffffff"
                        Behavior on color { Tint {} }

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 17
                            width: 38
                            height: 38
                            radius: Theme.corner(10)
                            color: "#26ff66aa"
                            Symbol {
                                anchors.centerIn: parent
                                name: "apps"
                                size: 20
                                color: Theme.pinkLight
                            }
                        }
                        Image {
                            id: appIcon
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 17
                            width: 38
                            height: 38
                            source: appDelegate.modelData.icon ? Quickshell.iconPath(appDelegate.modelData.icon, true) : ""
                            smooth: true
                            sourceSize.width: 38
                            sourceSize.height: 38
                            onStatusChanged: {
                                if (status === Image.Error)
                                    console.log("[launcher] icon error: " + source);
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: appIcon.bottom
                            anchors.topMargin: 9
                            width: parent.width - 16
                            text: appDelegate.modelData.name
                            color: "#ffffffff"
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            font.family: Theme.fontDisplay
                            font.pixelSize: 12
                            font.weight: Font.Bold
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 8
                            text: "RUNNING"
                            visible: appDelegate.modelData.startupClass ? Compositor.isAppRunning(appDelegate.modelData.startupClass) : false
                            color: "#aaff66aa"
                            font.family: Theme.fontDisplay
                            font.pixelSize: 6
                            font.letterSpacing: 0.8
                        }
                    }

                    MouseArea {
                        id: appMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: {
                            appGrid.currentIndex = appDelegate.index;
                            Sound.hover();
                        }
                        onClicked: root.launch(appDelegate.modelData)
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: !root.waiting && root.filteredApps.length === 0
                text: I18n.t("找不到匹配的应用程序")
                color: Theme.textMuted
                font.family: Theme.fontDisplay
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }
        }

        Item {
            id: footer
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 54

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: "#1affffff"
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 26
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("↑↓←→  选择    ENTER  启动    ESC  关闭")
                color: Theme.textFaint
                font.family: Theme.fontDisplay
                font.pixelSize: 10
                font.letterSpacing: 0.5
            }
            Text {
                anchors.right: parent.right
                anchors.rightMargin: 26
                anchors.verticalCenter: parent.verticalCenter
                text: root.filteredApps.length + " APPS"
                color: Theme.textFaint
                font.family: Theme.fontDisplay
                font.pixelSize: 9
                font.letterSpacing: 1
            }
        }
    }
}
