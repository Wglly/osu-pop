import QtQuick
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    focus: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            UIState.closeOverlay();
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            confirm();
            event.accepted = true;
        }
    }

    function confirm() {
        Sound.back();
        UIState.closeOverlay();
        UIState.hideMenu();
        UIState.showToast("osu! pop", I18n.t("桌面菜单已收起。点击顶栏 osu! 标志即可返回。"), "home");
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: 480
        height: 306
        radius: Theme.corner(26)
        color: Theme.panel
        border.width: 1
        border.color: "#2effffff"
        opacity: root.visible ? 1 : 0
        scale: root.visible ? 1 : 0.96
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            z: -1
            onClicked: {}
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#12ffffff" }
                GradientStop { position: 1.0; color: "#08000000" }
            }
        }

        Image {
            anchors.top: parent.top
            anchors.topMargin: 24
            anchors.horizontalCenter: parent.horizontalCenter
            width: 74
            height: 74
            source: Theme.logo
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        Column {
            anchors.top: parent.top
            anchors.topMargin: 110
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 60
            spacing: 5
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t("收起 osu! pop？")
                color: "#ffffffff"
                font.family: Theme.fontDisplay
                font.pixelSize: 24
                font.weight: Font.ExtraBold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                text: I18n.t("只会关闭桌面菜单，不会登出、重启、关机或终止任何应用。")
                color: Theme.textMuted
                font.family: Theme.fontBody
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                lineHeight: 1.3
            }
        }

        Row {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 26
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10

            OsuButton {
                text: I18n.t("取消")
                icon: "arrow_back"
                outlined: true
                width: 140
                onClicked: UIState.closeOverlay()
            }
            OsuButton {
                text: I18n.t("回到桌面")
                icon: "home"
                accent: Theme.pink
                width: 170
                textColor: "#ff1a1420"
                onClicked: root.confirm()
            }
        }
    }
}
