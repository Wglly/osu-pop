import QtQuick
import "../core"

Item {
    id: root

    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 82
    width: tipRow.implicitWidth + 34
    height: 36
    opacity: (Settings.centerBarEnabled && UIState.menuVisible && UIState.menuState === "initial" && Settings.showTips && Compositor.centerBarAvailable && UIState.overlay !== "media") ? 1 : 0
    visible: opacity > 0.01
    Behavior on opacity { Glide { profile: "DefaultEffects" } }

    readonly property var tips: [
        "点击中央的 osu! 标志展开主菜单",
        "鼠标滚轮调整主音量",
        ...(Settings.sliderLaunch ? ["长按标志，滑向目标启动工作流"] : []),
        ...(Settings.dropCircle ? ["拖入文件或文字，松在圆心选择操作"] : []),
        "点击左下角 Dock 的网格按钮打开启动器",
        "点击右上角头像打开快速设置",
        "在设置 → 顶栏里可以移动每个顶栏组件",
        "背景会自动轮播，可在设置中关闭"
    ]

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "#d018131b"
        border.width: 1
        border.color: "#1cffffff"
    }

    Row {
        id: tipRow
        anchors.centerIn: parent
        spacing: 9

        Rectangle {
            width: 34
            height: 18
            radius: Theme.corner(9)
            color: Theme.pink
            anchors.verticalCenter: parent.verticalCenter

            Text {
                anchors.centerIn: parent
                text: "TIP"
                color: "#ffffff"
                font.family: Theme.fontDisplay
                font.pixelSize: 9
                font.weight: Font.ExtraBold
                font.letterSpacing: 0.7
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t(root.tips[UIState.tipIndex % root.tips.length])
            color: Theme.textSoft
            font.family: Theme.fontDisplay
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
    }

    Timer {
        interval: 7200
        running: UIState.menuVisible && Settings.centerBarEnabled && UIState.menuVisible && UIState.menuState === "initial" && Settings.showTips
        repeat: true
        onTriggered: UIState.tipIndex = (UIState.tipIndex + 1) % root.tips.length
    }
}
