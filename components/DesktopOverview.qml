import QtQuick
import Quickshell
import Quickshell.Wayland
import "../core"

Item {
    id: root

    implicitHeight: 210
    clip: false
    anchors.fill: parent

    readonly property bool vertical: Settings.overviewLayout === "vertical"
    readonly property int desktopCount: vertical
        ? Math.max(1, Math.min(10, Number(Settings.overviewVerticalCount) || 3))
        : Math.max(1, Math.min(10, Number(Settings.overviewDesktopCount) || 5))

    // Always render a fixed number of desktops, using existing workspaces
    // where available and synthetic empty slots for the rest.
    readonly property var workspaces: {
        var actual = Compositor.workspaces;
        var out = [];
        for (var slot = 1; slot <= root.desktopCount; ++slot) {
            var found = null;
            for (var i = 0; i < actual.length; ++i) {
                var ws = actual[i];
                if (!ws) continue;
                if (Number(ws.idx) === slot || Number(ws.id) === slot) {
                    found = ws;
                    break;
                }
            }
            if (found) {
                out.push(found);
            } else {
                out.push({
                    "id": slot,
                    "idx": slot,
                    "name": String(slot),
                    "output": "",
                    "active": false,
                    "focused": false,
                    "urgent": false,
                    "placeholder": true
                });
            }
        }
        return out;
    }

    function windowsFor(ws) {
        var out = [];
        for (var i = 0; i < Compositor.windows.length; ++i) {
            var w = Compositor.windows[i];
            if (String(w.workspaceId) === String(ws.id)) out.push(w);
        }
        return out;
    }

    function workspaceToken(ws) {
        return Compositor.isNiri ? String(ws.idx) : String(ws.id);
    }

    function cardAt(px, py) {
        for (var i = 0; i < cardRow.children.length; ++i) {
            var card = cardRow.children[i];
            if (!card || card.modelData === undefined) continue;
            if (px >= card.x && px <= card.x + card.width
                    && py >= card.y && py <= card.y + card.height)
                return card;
        }
        return null;
    }

    function verticalCardAt(px, py) {
        for (var i = 0; i < verticalColumn.children.length; ++i) {
            var card = verticalColumn.children[i];
            if (!card || card.modelData === undefined) continue;
            if (px >= card.x && px <= card.x + card.width
                    && py >= card.y && py <= card.y + card.height)
                return card;
        }
        return null;
    }

    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 20

        Text {
            anchors.left: parent.left
            text: "DESKTOPS"
            color: Theme.pinkLight
            font.family: Theme.fontDisplay
            font.pixelSize: 8
            font.weight: Font.ExtraBold
            font.letterSpacing: 1.4
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 88
            text: I18n.t("拖动窗口到任意桌面")
            color: Theme.textFaint
            font.family: Theme.fontBody
            font.pixelSize: 8
        }
    }

    Row {
        id: cardRow
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 24
        height: 178
        spacing: 8
        visible: !root.vertical

        Repeater {
            model: root.workspaces
            delegate: Rectangle {
                id: wsCard
                required property var modelData
                readonly property var wins: root.windowsFor(wsCard.modelData)
                readonly property bool active: String(wsCard.modelData.id) === String(Compositor.activeWorkspace ? Compositor.activeWorkspace.id : "")
                width: Math.max(150, (cardRow.width - 8 * Math.max(0, root.workspaces.length - 1)) / Math.max(1, root.workspaces.length))
                height: cardRow.height
                radius: Theme.corner(12)
                color: active ? "#1dff66aa" : "#0bffffff"
                border.width: active ? 1 : 0
                border.color: "#66ff66aa"

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Compositor.switchWorkspace(root.workspaceToken(wsCard.modelData))
                }

                Column {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 5

                    Row {
                        width: parent.width
                        height: 18
                        spacing: 6
                        Text {
                            text: String(wsCard.modelData.idx ?? wsCard.modelData.id)
                            color: wsCard.active ? Theme.pinkLight : "#ffffffff"
                            font.family: Theme.fontDisplay
                            font.pixelSize: 11
                            font.weight: Font.ExtraBold
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: wsCard.wins.length + " " + I18n.t("窗口")
                            color: Theme.textFaint
                            font.family: Theme.fontBody
                            font.pixelSize: 8
                        }
                    }

                    Item {
                        width: parent.width
                        height: parent.height - 23

                        Row {
                            anchors.centerIn: parent
                            height: parent.height
                            spacing: 5
                            Repeater {
                                model: wsCard.wins.slice(0, 3)
                                delegate: Item {
                                    id: winPreview
                                    required property var modelData
                                    readonly property var captureSource: DesktopWindows.sourceFor(modelData)
                                    width: Math.min(260, (wsCard.width - 26) / Math.max(1, Math.min(3, wsCard.wins.length)))
                                    height: 140

                                    property bool dragged: false

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Theme.corner(8)
                                        color: "#101a1420"
                                        border.width: 1
                                        border.color: winPreview.captureSource ? "#33ffffff" : "#22ffffff"
                                        clip: true

                                        ScreencopyView {
                                            id: capture
                                            anchors.fill: parent
                                            captureSource: winPreview.captureSource
                                            live: false
                                            paintCursor: false
                                        }
                                        Image {
                                            anchors.centerIn: parent
                                            width: 28
                                            height: 28
                                            source: Theme.logo
                                            visible: !winPreview.captureSource
                                            fillMode: Image.PreserveAspectFit
                                            opacity: 0.55
                                        }
                                        Rectangle {
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.bottom: parent.bottom
                                            height: 22
                                            color: "#d90e0a12"
                                            Text {
                                                anchors.fill: parent
                                                anchors.leftMargin: 6
                                                anchors.rightMargin: 6
                                                verticalAlignment: Text.AlignVCenter
                                                text: winPreview.modelData.title || winPreview.modelData.appId
                                                color: "#ffffffff"
                                                font.family: Theme.fontBody
                                                font.pixelSize: 8
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: dragMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        z: 2
                                        cursorShape: dragMouse.drag.active ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                                        drag.target: winPreview
                                        drag.axis: Drag.XAndYAxis
                                        onPressed: winPreview.dragged = false
                                        onPositionChanged: {
                                            if (dragMouse.drag.active)
                                                winPreview.dragged = true;
                                        }
                                        onClicked: {
                                            if (!winPreview.dragged && Compositor.focusWindow(winPreview.modelData.id))
                                                UIState.showToast(winPreview.modelData.appId, I18n.t("已切换到窗口"), "window");
                                            winPreview.dragged = false;
                                        }
                                        onReleased: {
                                            if (winPreview.dragged) {
                                                var pt = dragMouse.mapToItem(cardRow, dragMouse.mouseX, dragMouse.mouseY);
                                                var target = root.cardAt(pt.x, pt.y);
                                                if (target && target.modelData)
                                                    Compositor.moveWindowToWorkspace(winPreview.modelData.id, target.modelData.id);
                                            }
                                            winPreview.x = 0;
                                            winPreview.y = 0;
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: wsCard.wins.length === 0
                            text: I18n.t("空桌面")
                            color: Theme.textFaint
                            font.family: Theme.fontBody
                            font.pixelSize: 9
                        }
                        Text {
                            visible: wsCard.wins.length > 3
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            text: "+" + (wsCard.wins.length - 3)
                            color: Theme.pinkLight
                            font.family: Theme.fontDisplay
                            font.pixelSize: 8
                            font.weight: Font.Bold
                        }
                    }
                }
            }
        }
    }
    Column {
        id: verticalColumn
        visible: root.vertical
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 24
        width: root.vertical ? root.width : 360
        height: root.vertical ? root.height - 24 : 178
        spacing: 5

        Repeater {
            model: root.workspaces
            delegate: Rectangle {
                id: vCard
                required property var modelData
                readonly property var wins: root.windowsFor(vCard.modelData)
                readonly property bool active: String(vCard.modelData.id) === String(Compositor.activeWorkspace ? Compositor.activeWorkspace.id : "")
                width: verticalColumn.width
                height: (verticalColumn.height - verticalColumn.spacing * Math.max(0, root.workspaces.length - 1)) / Math.max(1, root.workspaces.length)
                radius: Theme.corner(10)
                color: vCard.active ? "#1dff66aa" : "#0bffffff"
                border.width: vCard.active ? 1 : 0
                border.color: "#66ff66aa"

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Compositor.switchWorkspace(root.workspaceToken(vCard.modelData))
                }

                Row {
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 5

                    Text {
                        width: 22
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(vCard.modelData.idx ?? vCard.modelData.id)
                        color: vCard.active ? Theme.pinkLight : "#ffffffff"
                        font.family: Theme.fontDisplay
                        font.pixelSize: 10
                        font.weight: Font.ExtraBold
                    }

                    Item {
                        width: parent.width - 62
                        height: parent.height

                        Row {
                            anchors.centerIn: parent
                            height: parent.height
                            spacing: 4
                            Repeater {
                                model: vCard.wins.slice(0, 2)
                                delegate: Item {
                                    id: vPreview
                                    required property var modelData
                                    readonly property var captureSource: DesktopWindows.sourceFor(modelData)
                                    width: Math.min(280, (vCard.width - 72) / Math.max(1, Math.min(2, vCard.wins.length)))
                                    height: parent.height
                                    property bool dragged: false

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Theme.corner(6)
                                        color: "#101a1420"
                                        border.width: 1
                                        border.color: "#2affffff"
                                        clip: true
                                        ScreencopyView {
                                            anchors.fill: parent
                                            captureSource: vPreview.captureSource
                                            live: false
                                            paintCursor: false
                                        }
                                        Image {
                                            anchors.centerIn: parent
                                            width: 20
                                            height: 20
                                            source: Theme.logo
                                            visible: !vPreview.captureSource
                                            fillMode: Image.PreserveAspectFit
                                            opacity: 0.5
                                        }
                                    }

                                    MouseArea {
                                        id: dragV
                                        anchors.fill: parent
                                        z: 2
                                        cursorShape: dragV.drag.active ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                                        drag.target: vPreview
                                        drag.axis: Drag.XAndYAxis
                                        onPressed: vPreview.dragged = false
                                        onPositionChanged: {
                                            if (dragV.drag.active) vPreview.dragged = true;
                                        }
                                        onClicked: {
                                            if (!vPreview.dragged && Compositor.focusWindow(vPreview.modelData.id))
                                                UIState.showToast(vPreview.modelData.appId, I18n.t("已切换到窗口"), "window");
                                            vPreview.dragged = false;
                                        }
                                        onReleased: {
                                            if (vPreview.dragged) {
                                                var pt = dragV.mapToItem(verticalColumn, dragV.mouseX, dragV.mouseY);
                                                var target = root.verticalCardAt(pt.x, pt.y);
                                                if (target && target.modelData)
                                                    Compositor.moveWindowToWorkspace(vPreview.modelData.id, target.modelData.id);
                                            }
                                            vPreview.x = 0;
                                            vPreview.y = 0;
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: vCard.wins.length === 0
                            text: I18n.t("空桌面")
                            color: Theme.textFaint
                            font.family: Theme.fontBody
                            font.pixelSize: 8
                        }
                    }

                    Text {
                        width: 24
                        anchors.verticalCenter: parent.verticalCenter
                        text: vCard.wins.length > 2 ? "+" + (vCard.wins.length - 2) : String(vCard.wins.length)
                        color: Theme.textFaint
                        font.family: Theme.fontDisplay
                        font.pixelSize: 8
                    }
                }
            }
        }
    }

}
