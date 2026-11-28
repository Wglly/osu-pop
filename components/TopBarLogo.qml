import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 40
    implicitHeight: 44

    Rectangle {
        anchors.centerIn: parent
        width: 38
        height: 38
        radius: Theme.corner(19)
        color: "#ff2a2333"
        border.width: 1.5
        border.color: "#66ff66aa"
    }
    Image {
        anchors.centerIn: parent
        width: 32
        height: 32
        source: Theme.logo
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: Sound.hover()
        onClicked: {
            Sound.select();
            if (!Settings.centerBarEnabled) {
                UIState.showToast(I18n.t("中间栏已关闭"), I18n.t("在 设置 → 中间栏 中重新开启"), "view_week");
                return;
            }
            if (Compositor.focusedWorkspaceHasWindows || Compositor.focusedWindow !== null) {
                UIState.showToast(I18n.t("桌面菜单"), I18n.t("当前有应用窗口。关闭应用后显示主菜单。"), "info");
                return;
            }
            UIState.toggleMainMenu();
        }
    }
    Rectangle {
        visible: logoMouse.containsMouse
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 8
        width: logoHint.implicitWidth + 20
        height: 28
        radius: Theme.corner(14)
        color: "#f018131b"
        border.width: 1
        border.color: "#22ffffff"
        z: 200
        Text {
            id: logoHint
            anchors.centerIn: parent
            text: I18n.t("osu! 主菜单")
            color: Theme.textSoft
            font.family: Theme.fontBody
            font.pixelSize: 10
        }
    }
    MouseArea {
        id: logoMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }
}
