pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import Quickshell
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    focus: true

    readonly property var tabs: [
        { "icon": "palette", "label": "外观", "sub": "APPEARANCE" },
        { "icon": "graphic_eq", "label": "声音", "sub": "AUDIO" },
        { "icon": "wallpaper", "label": "壁纸", "sub": "WALLPAPER" },
        { "icon": "desktop_windows", "label": "桌面", "sub": "DESKTOP" },
        { "icon": "view_week", "label": "中间栏", "sub": "CENTER BAR" },
        { "icon": "dashboard", "label": "底部栏", "sub": "BOTTOM BAR" },
        { "icon": "view_week", "label": "顶栏", "sub": "TOP BAR" },
        { "icon": "memory", "label": "系统", "sub": "SYSTEM" },
        { "icon": "info", "label": "关于", "sub": "ABOUT" }
    ]

    readonly property var tabTitles: ["外观与动效", "声音与音量", "桌面壁纸", "桌面组件", "中间栏设置", "底部展开栏", "顶栏布局", "系统信息", "关于 osu! pop"]

    Component.onCompleted: Qt.callLater(closeButton.forceActiveFocus)

    Connections {
        target: UIState
        function onOverlayChanged() {
            if (UIState.overlay === "settings")
                Qt.callLater(closeButton.forceActiveFocus);
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            UIState.closeOverlay();
            event.accepted = true;
        }
    }

    Rectangle {
        id: panel
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: Theme.barHeight
        width: Math.min(860, parent.width - 16)
        color: "transparent"
        border.width: 0
        opacity: root.visible ? 1 : 0
        transform: Translate {
            x: root.visible ? 0 : -(panel.width + 24)
            Behavior on x { Glide { profile: "SlowSpatial" } }
        }
        Behavior on opacity { Glide { profile: "DefaultEffects" } }

        InversePanel {
            anchors.fill: parent
            mode: "left"
            normalRadius: Theme.corner(Settings.settingsPanelRadius)
            fillColor: Theme.panelOpaque
            strokeColor: "#2effffff"
        }

        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: "#2effffff"
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            z: -1
            onClicked: {}
        }

        // ------------------------------------------------------------ sidebar
        Rectangle {
            id: sidebar
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 200
            color: "transparent"

            InversePanel {
                anchors.fill: parent
                mode: "left"
                normalRadius: Theme.corner(Settings.settingsPanelRadius)
                fillColor: "#ff130f18"
                strokeColor: "#1affffff"
                showStroke: false
            }

            Rectangle {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 1
                color: "#1affffff"
            }

            Image {
                id: sideLogo
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.top: parent.top
                anchors.topMargin: 24
                width: 36
                height: 36
                source: Theme.logo
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Column {
                anchors.left: sideLogo.right
                anchors.leftMargin: 10
                anchors.verticalCenter: sideLogo.verticalCenter
                spacing: 0
                Text {
                    text: "osu! pop"
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 18
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: "SETTINGS  ·  v0.1"
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 7
                    font.letterSpacing: 1.1
                }
            }

            Text {
                id: navLabel
                anchors.left: parent.left
                anchors.leftMargin: 26
                anchors.top: sideLogo.bottom
                anchors.topMargin: 34
                text: I18n.t("配置")
                color: Theme.textFaint
                font.family: Theme.fontDisplay
                font.pixelSize: 10
                font.letterSpacing: 1.4
            }

            Column {
                anchors.top: navLabel.bottom
                anchors.topMargin: 10
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 4

                Repeater {
                    model: root.tabs
                    delegate: Rectangle {
                        id: navItem
                        required property var modelData
                        required property int index

                        width: parent.width
                        height: 50
                        radius: Theme.corner(13)
                        color: UIState.settingsSection === index ? "#33ff66aa" : (navMouse.containsMouse ? "#10ffffff" : "transparent")
                        border.width: UIState.settingsSection === index ? 1 : 0
                        border.color: "#66ff66aa"
                        Behavior on color { Tint {} }

                        Symbol {
                            anchors.left: parent.left
                            anchors.leftMargin: 14
                            anchors.verticalCenter: parent.verticalCenter
                            name: navItem.modelData.icon
                            size: 21
                            color: UIState.settingsSection === navItem.index ? Theme.pinkLight : Theme.textMuted
                        }
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 46
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.t(navItem.modelData.label)
                            color: UIState.settingsSection === navItem.index ? "#ffffffff" : Theme.textSoft
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.weight: Font.Bold
                        }
                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 14
                            anchors.verticalCenter: parent.verticalCenter
                            text: navItem.modelData.sub
                            color: Theme.textFaint
                            font.family: Theme.fontDisplay
                            font.pixelSize: 6
                            font.letterSpacing: 0.8
                        }

                        MouseArea {
                            id: navMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: Sound.hover()
                            onClicked: {
                                Sound.select();
                                UIState.settingsSection = navItem.index;
                            }
                        }
                    }
                }
            }

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 26
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 26
                spacing: 4
                Text {
                    text: I18n.t("osu!lazer 风格桌面外壳")
                    color: Theme.textFaint
                    font.family: Theme.fontBody
                    font.pixelSize: 9
                }
                Text {
                    text: "MIT  ·  Quickshell 0.3"
                    color: Theme.textFaint
                    font.family: Theme.fontBody
                    font.pixelSize: 9
                }
            }
        }

        // ------------------------------------------------------------ content
        Item {
            anchors.left: sidebar.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom

            Item {
                id: contentHeader
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 94

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 36
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t(root.tabTitles[UIState.settingsSection] || "")
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 28
                    font.weight: Font.ExtraBold
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 38
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 14
                    text: (root.tabs[UIState.settingsSection] ? root.tabs[UIState.settingsSection].sub : "") + "  /  CINEMATIC GLIDER"
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 8
                    font.letterSpacing: 1.2
                }

                BarButton {
                    id: closeButton
                    anchors.right: parent.right
                    anchors.rightMargin: 24
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "close"
                    tooltip: I18n.t("关闭 (Esc)")
                    buttonSize: 38
                    onClicked: UIState.closeOverlay()
                }
            }

            Flickable {
                id: scroller
                anchors.top: contentHeader.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                contentWidth: width
                contentHeight: sections.height + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.VerticalFlick
                interactive: UIState.settingsSection !== 6

                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                Column {
                    id: sections
                    x: 36
                    y: 4
                    width: scroller.width - 72
                    spacing: 12

                    // ---------------------------------------------------- appearance
                    Column {
                        width: parent.width
                        spacing: 10
                        visible: UIState.settingsSection === 0

                        SettingRow {
                            width: parent.width
                            icon: "palette"
                            title: I18n.t("界面主题")
                            description: I18n.t("osu! 主题保留圆角；in-falsus 主题使用独立深色几何 UI、直角和六边形故障风格图标。")
                            Row {
                                spacing: 6
                                OsuButton {
                                    text: I18n.t("osu! 主题")
                                    icon: "sports_esports"
                                    height: 34
                                    horizontalPadding: 12
                                    outlined: Settings.uiTheme !== "osu"
                                    onClicked: Settings.uiTheme = "osu"
                                }
                                OsuButton {
                                    text: I18n.t("in-falsus 主题")
                                    icon: "hexagon"
                                    height: 34
                                    horizontalPadding: 12
                                    outlined: Settings.uiTheme !== "in-falsus"
                                    onClicked: Settings.uiTheme = "in-falsus"
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "translate"
                            title: I18n.t("界面语言")
                            description: I18n.t("选择 shell 与设置界面的显示语言。")
                            Row {
                                spacing: 6
                                OsuButton {
                                    text: I18n.t("简体中文")
                                    height: 34
                                    horizontalPadding: 12
                                    outlined: Settings.language !== "zh_CN"
                                    onClicked: Settings.language = "zh_CN"
                                }
                                OsuButton {
                                    text: "English"
                                    height: 34
                                    horizontalPadding: 12
                                    outlined: Settings.language !== "en_US"
                                    onClicked: Settings.language = "en_US"
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "autorenew"
                            title: I18n.t("背景自动轮播")
                            description: I18n.t("每隔一段时间切换到下一张壁纸。")
                            ToggleSwitch {
                                checked: Settings.backgroundRotation
                                onToggled: value => Settings.backgroundRotation = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "brightness_6"
                            title: I18n.t("背景暗化")
                            description: I18n.t("数值越高，主菜单与文字越清晰。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.backgroundDim
                                    from: 0
                                    to: 0.7
                                    onMoved: value => Settings.backgroundDim = value
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 52
                                    text: Math.round(Settings.backgroundDim * 100) + "%"
                                    color: Theme.textSoft
                                    horizontalAlignment: Text.AlignRight
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "rounded_corner"
                            title: I18n.t("全局圆角系数")
                            description: I18n.t("统一缩放卡片、面板、通知与仪表盘圆角，0 为直角。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.cornerScale
                                    from: 0
                                    to: 2.0
                                    onMoved: value => Settings.cornerScale = value
                                }
                                Text {
                                    width: 46
                                    text: Math.round(Settings.cornerScale * 100) + "%"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "border_bottom"
                            title: I18n.t("状态栏圆角")
                            description: I18n.t("顶栏底部两侧圆角；Arcaea 主题固定直角。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.statusBarRadius
                                    from: 0
                                    to: 40
                                    onMoved: value => Settings.statusBarRadius = Math.round(value)
                                }
                                Text {
                                    width: 46
                                    text: Math.round(Settings.statusBarRadius) + " px"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "vertical_align_top"
                            title: I18n.t("底部展开栏圆角")
                            description: I18n.t("仪表盘顶部圆角；Arcaea 主题固定直角。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.bottomDrawerRadius
                                    from: 0
                                    to: 40
                                    onMoved: value => Settings.bottomDrawerRadius = Math.round(value)
                                }
                                Text {
                                    width: 46
                                    text: Math.round(Settings.bottomDrawerRadius) + " px"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "settings"
                            title: I18n.t("设置面板圆角")
                            description: I18n.t("设置栏与侧边栏内缘圆角；Arcaea 主题固定直角。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.settingsPanelRadius
                                    from: 0
                                    to: 40
                                    onMoved: value => Settings.settingsPanelRadius = Math.round(value)
                                }
                                Text {
                                    width: 46
                                    text: Math.round(Settings.settingsPanelRadius) + " px"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "notifications"
                            title: I18n.t("通知栏圆角")
                            description: I18n.t("通知中心内缘圆角；Arcaea 主题固定直角。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.notificationRadius
                                    from: 0
                                    to: 40
                                    onMoved: value => Settings.notificationRadius = Math.round(value)
                                }
                                Text {
                                    width: 46
                                    text: Math.round(Settings.notificationRadius) + " px"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "change_history"
                            title: I18n.t("三角装饰纹理")
                            description: I18n.t("osu! 风格的半透明三角形图案。")
                            ToggleSwitch {
                                checked: Settings.triangles
                                onToggled: value => Settings.triangles = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "motion_photos_off"
                            title: I18n.t("减少动态效果")
                            description: I18n.t("停止背景缩放、装饰旋转和脉冲动画。")
                            ToggleSwitch {
                                checked: Settings.reduceMotion
                                onToggled: value => Settings.reduceMotion = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "bolt"
                            title: I18n.t("logo 呼吸脉冲")
                            description: I18n.t("让中央 osu! 标志随节拍缓慢脉动。")
                            ToggleSwitch {
                                checked: Settings.accentPulse
                                onToggled: value => Settings.accentPulse = value
                            }
                        }

                        OsuButton {
                            text: I18n.t("恢复外观默认值")
                            icon: "restart_alt"
                            outlined: true
                            onClicked: Settings.resetAppearance()
                        }
                    }

                    // ---------------------------------------------------- audio
                    Column {
                        width: parent.width
                        spacing: 10
                        visible: UIState.settingsSection === 1

                        SettingRow {
                            width: parent.width
                            icon: "volume_up"
                            title: I18n.t("系统主音量")
                            description: Audio.deviceName
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Audio.volume
                                    onMoved: value => Audio.setVolume(value)
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 52
                                    text: Math.round(Audio.volume * 100) + "%"
                                    color: Theme.textSoft
                                    horizontalAlignment: Text.AlignRight
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: Audio.muted ? "volume_off" : "volume_mute"
                            title: I18n.t("静音")
                            description: I18n.t("切换系统默认输出设备的静音状态。")
                            ToggleSwitch {
                                checked: Audio.muted
                                onToggled: value => Audio.toggleMute()
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "notifications_active"
                            title: I18n.t("界面音效")
                            description: I18n.t("按钮悬停、点击与 osu! 标志音效。")
                            ToggleSwitch {
                                checked: Settings.uiSounds
                                onToggled: value => Settings.uiSounds = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "graphic_eq"
                            title: I18n.t("界面音效音量")
                            description: I18n.t("独立于系统音量的 shell 音效音量。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.uiSoundVolume
                                    onMoved: value => Settings.uiSoundVolume = value
                                }
                                OsuButton {
                                    text: I18n.t("试听")
                                    icon: "play_arrow"
                                    height: 34
                                    onClicked: Sound.play("select")
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "music_note"
                            title: I18n.t("音乐音量")
                            description: MprisController.hasPlayer ? MprisController.title : I18n.t("当前没有 MPRIS 播放器")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: MprisController.volume
                                    onMoved: value => MprisController.setVolume(value)
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 52
                                    text: Math.round(MprisController.volume * 100) + "%"
                                    color: Theme.textSoft
                                    horizontalAlignment: Text.AlignRight
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                }
                            }
                        }
                    }

                    // ---------------------------------------------------- wallpaper
                    Column {
                        width: parent.width
                        spacing: 14
                        visible: UIState.settingsSection === 2

                        Column {
                            width: parent.width
                            spacing: 10

                            Row {
                                width: parent.width
                                spacing: 12

                                IconBadge {
                                    anchors.verticalCenter: parent.verticalCenter
                                    size: 38
                                    iconSize: 20
                                    icon: "folder_open"
                                    borderColor: Theme.line
                                    fillColor: "#08ffffff"
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 50
                                    spacing: 3

                                    Text {
                                        text: I18n.t("壁纸目录")
                                        color: Theme.text
                                        font.family: Theme.fontDisplay
                                        font.pixelSize: 16
                                        font.weight: Font.Bold
                                    }

                                    Text {
                                        width: parent.width
                                        text: I18n.t("填写包含图片的文件夹；自动识别 PNG / JPG / WEBP / GIF 等图片。")
                                        color: Theme.textMuted
                                        font.family: Theme.fontBody
                                        font.pixelSize: 12
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }

                            Row {
                                width: parent.width
                                spacing: 6

                                Rectangle {
                                    width: Math.min(420, Math.max(180, parent.width - 150))
                                    height: 34
                                    radius: Theme.corner(10)
                                    color: "#1fffffff"
                                    border.width: 1
                                    border.color: "#2effffff"
                                    TextInput {
                                        id: wallpaperDirInput
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        verticalAlignment: TextInput.AlignVCenter
                                        text: Settings.wallpaperDir
                                        color: "#ffffffe0"
                                        font.family: Theme.fontMono
                                        font.pixelSize: 9
                                        selectByMouse: true
                                        clip: true
                                        onEditingFinished: Settings.wallpaperDir = text
                                    }
                                }
                                OsuButton {
                                    text: I18n.t("识别")
                                    icon: "search"
                                    height: 34
                                    horizontalPadding: 8
                                    fontSize: 10
                                    onClicked: Settings.wallpaperDir = wallpaperDirInput.text
                                }
                                OsuButton {
                                    text: I18n.t("清除")
                                    height: 34
                                    horizontalPadding: 6
                                    fontSize: 10
                                    outlined: true
                                    onClicked: Settings.wallpaperDir = ""
                                }
                            }
                        }

                        Text {
                            text: Theme.customWallpaperStatus === "loading"
                                ? I18n.t("正在识别壁纸目录…")
                                : Theme.customWallpaperStatus === "ready"
                                    ? I18n.t("已识别") + " " + Theme.customWallpaperCount + " " + I18n.t("张自定义壁纸")
                                    : Theme.customWallpaperStatus === "error"
                                        ? I18n.t("目录不存在或无法读取")
                                        : Settings.wallpaperDir.trim() !== ""
                                            ? I18n.t("目录中没有可用的图片")
                                            : I18n.t("未设置自定义壁纸目录")
                            color: Theme.customWallpaperStatus === "error" ? "#ffff6688" : Theme.textFaint
                            font.family: Theme.fontBody
                            font.pixelSize: 9
                        }

                        Text {
                            text: I18n.t("选择一张桌面壁纸")
                            color: Theme.textSoft
                            font.family: Theme.fontDisplay
                            font.pixelSize: 14
                            font.weight: Font.Bold
                        }

                        Flow {
                            width: parent.width
                            spacing: 14
                            Repeater {
                                model: Theme.backgrounds
                                delegate: Item {
                                    id: wallCard
                                    required property var modelData
                                    required property int index
                                    width: (sections.width - 42) / 4
                                    height: width * 0.56

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Theme.corner(12)
                                        color: "#12ffffff"
                                        border.width: Settings.activeBackgroundIndex === wallCard.index ? 2 : 1
                                        border.color: Settings.activeBackgroundIndex === wallCard.index ? Theme.pink : "#2effffff"
                                        clip: true
                                        Image {
                                            anchors.fill: parent
                                            source: wallCard.modelData.src
                                            fillMode: Image.PreserveAspectCrop
                                            asynchronous: true
                                        }
                                        Rectangle {
                                            anchors.fill: parent
                                            gradient: Gradient {
                                                orientation: Gradient.Vertical
                                                GradientStop { position: 0.0; color: "#00000000" }
                                                GradientStop { position: 1.0; color: "#dd100c16" }
                                            }
                                        }
                                        Text {
                                            anchors.left: parent.left
                                            anchors.leftMargin: 10
                                            anchors.bottom: parent.bottom
                                            anchors.bottomMargin: 8
                                            text: wallCard.modelData.name
                                            color: "#ffffffff"
                                            font.family: Theme.fontDisplay
                                            font.pixelSize: 12
                                            font.weight: Font.Bold
                                        }
                                        Text {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 10
                                            anchors.top: parent.top
                                            anchors.topMargin: 8
                                            text: String(wallCard.index + 1).padStart(2, "0")
                                            color: "#99ffffff"
                                            font.family: Theme.fontDisplay
                                            font.pixelSize: 8
                                            font.letterSpacing: 1
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onEntered: Sound.hover()
                                        onClicked: {
                                            Sound.select();
                                            Settings.switchBackground(wallCard.index);
                                        }
                                    }
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "autorenew"
                            title: I18n.t("自动轮播")
                            description: I18n.t("每 35 秒切换一次背景。")
                            ToggleSwitch {
                                checked: Settings.backgroundRotation
                                onToggled: value => Settings.backgroundRotation = value
                            }
                        }

                        OsuButton {
                            text: I18n.t("下一张壁纸")
                            icon: "skip_next"
                            onClicked: Settings.nextBackground()
                        }
                    }

                    // ---------------------------------------------------- desktop
                    Column {
                        width: parent.width
                        spacing: 10
                        visible: UIState.settingsSection === 3

                        SettingRow {
                            width: parent.width
                            icon: "dock"
                            title: I18n.t("显示 Dock")
                            description: I18n.t("左下角应用程序快捷栏；有窗口时移到左下角自动显示，离开后收起。")
                            ToggleSwitch {
                                checked: Settings.showDock
                                onToggled: value => Settings.showDock = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "play_circle"
                            title: I18n.t("显示正在播放")
                            description: I18n.t("顶栏的 MPRIS 媒体控制组件。")
                            ToggleSwitch {
                                checked: Settings.showNowPlaying
                                onToggled: value => Settings.showNowPlaying = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "music_note"
                            title: I18n.t("媒体组件样式")
                            description: I18n.t("封面版显示标题与进度；图标版更接近游戏工具栏。")
                            Row {
                                spacing: 6
                                OsuButton {
                                    text: I18n.t("封面")
                                    icon: "album"
                                    height: 34
                                    horizontalPadding: 12
                                    outlined: Settings.mediaStyle !== "cover"
                                    onClicked: Settings.mediaStyle = "cover"
                                }
                                OsuButton {
                                    text: I18n.t("图标")
                                    icon: "music_note"
                                    height: 34
                                    horizontalPadding: 12
                                    outlined: Settings.mediaStyle !== "icon"
                                    onClicked: Settings.mediaStyle = "icon"
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "height"
                            title: I18n.t("媒体面板高度")
                            description: I18n.t("点击顶栏媒体后展开的详情面板高度。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.mediaPanelHeight
                                    from: 300
                                    to: 480
                                    onMoved: value => Settings.mediaPanelHeight = value
                                }
                                Text {
                                    width: 46
                                    text: Math.round(Settings.mediaPanelHeight) + "px"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "tips_and_updates"
                            title: I18n.t("显示操作提示")
                            description: I18n.t("主菜单底部的轮播操作提示。")
                            ToggleSwitch {
                                checked: Settings.showTips
                                onToggled: value => Settings.showTips = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "schedule"
                            title: I18n.t("24 小时制")
                            description: I18n.t("关闭后使用 12 小时 AM / PM 格式。")
                            ToggleSwitch {
                                checked: Settings.use24h
                                onToggled: value => Settings.use24h = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "timer"
                            title: I18n.t("显示秒数")
                            description: I18n.t("在顶栏时钟中显示秒。")
                            ToggleSwitch {
                                checked: Settings.showSeconds
                                onToggled: value => Settings.showSeconds = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "location_on"
                            title: I18n.t("天气城市")
                            description: I18n.t("输入城市名；auto 使用当前网络位置。")
                            Row {
                                spacing: 6
                                Rectangle {
                                    width: 190
                                    height: 34
                                    radius: Theme.corner(10)
                                    color: "#1fffffff"
                                    border.width: 1
                                    border.color: "#2effffff"
                                    TextInput {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        verticalAlignment: TextInput.AlignVCenter
                                        text: Settings.weatherLocation
                                        color: "#ffffffe0"
                                        font.family: Theme.fontBody
                                        font.pixelSize: 11
                                        selectByMouse: true
                                        clip: true
                                        onEditingFinished: Settings.weatherLocation = text
                                    }
                                }
                                OsuButton {
                                    text: I18n.t("刷新")
                                    icon: "refresh"
                                    height: 34
                                    horizontalPadding: 10
                                    fontSize: 10
                                    onClicked: WeatherService.refresh()
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "account_circle"
                            title: I18n.t("用户头像")
                            description: I18n.t("支持本地图片路径或图片 URL。")
                            Row {
                                spacing: 9
                                Rectangle {
                                    width: 42
                                    height: 42
                                    radius: width / 2
                                    color: "#1fffffff"
                                    clip: true
                                    Image {
                                        anchors.fill: parent
                                        source: Settings.avatarSource
                                        fillMode: Image.PreserveAspectCrop
                                        cache: false
                                    }
                                }
                                Column {
                                    spacing: 5
                                    Row {
                                        spacing: 5
                                        OsuButton {
                                            text: I18n.t("选择图片")
                                            icon: "image"
                                            height: 30
                                            horizontalPadding: 9
                                            fontSize: 10
                                            onClicked: avatarDialog.open()
                                        }
                                        OsuButton {
                                            text: I18n.t("恢复默认")
                                            height: 30
                                            horizontalPadding: 7
                                            fontSize: 10
                                            outlined: true
                                            onClicked: Settings.avatarPath = ""
                                        }
                                    }
                                    Rectangle {
                                        width: 258
                                        height: 30
                                        radius: Theme.corner(9)
                                        color: "#1fffffff"
                                        border.width: 1
                                        border.color: avatarPathInput.activeFocus ? "#77ff66aa" : "#2effffff"
                                        TextInput {
                                            id: avatarPathInput
                                            anchors.fill: parent
                                            anchors.leftMargin: 9
                                            anchors.rightMargin: 9
                                            verticalAlignment: TextInput.AlignVCenter
                                            text: Settings.avatarPath
                                            color: "#ffffffe0"
                                            font.family: Theme.fontMono
                                            font.pixelSize: 9
                                            selectByMouse: true
                                            clip: true
                                            onEditingFinished: Settings.avatarPath = text
                                        }
                                    }
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "badge"
                            title: I18n.t("顶栏用户名")
                            description: I18n.t("显示在右上角头像旁。")
                            Rectangle {
                                width: 190
                                height: 38
                                radius: Theme.corner(12)
                                color: "#1fffffff"
                                border.width: 1
                                border.color: "#2effffff"
                                TextInput {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    verticalAlignment: TextInput.AlignVCenter
                                    text: Settings.userName
                                    color: "#ffffffff"
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 13
                                    selectByMouse: true
                                    onEditingFinished: Settings.userName = text
                                }
                            }
                        }
                    }

                    // ---------------------------------------------------- center bar
                    Column {
                        width: parent.width
                        spacing: 10
                        visible: UIState.settingsSection === 4

                        SettingRow {
                            width: parent.width
                            icon: "view_week"
                            title: I18n.t("启用中间栏")
                            description: I18n.t("关闭后将隐藏中间栏，可在顶栏左上角重新打开。")
                            ToggleSwitch {
                                checked: Settings.centerBarEnabled
                                onToggled: value => Settings.centerBarEnabled = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "graphic_eq"
                            title: I18n.t("音频可视化")
                            description: I18n.t("仅在播放时让图标随低音跳动，周围射线随频谱伸缩。")
                            ToggleSwitch {
                                checked: Settings.audioVisualizer
                                onToggled: value => Settings.audioVisualizer = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "album"
                            title: I18n.t("播放时显示专辑封面")
                            description: I18n.t("用当前曲目的封面替换中间栏图标，暂停或无封面时恢复原图标。")
                            ToggleSwitch {
                                checked: Settings.centerAlbumArt
                                onToggled: value => Settings.centerAlbumArt = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "tune"
                            title: I18n.t("可视化灵敏度")
                            description: I18n.t("数值越高，图标与射线对音频越敏感。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.audioSensitivity
                                    from: 0.5
                                    to: 2.5
                                    onMoved: value => Settings.audioSensitivity = value
                                }
                                Text {
                                    width: 46
                                    text: Math.round(Settings.audioSensitivity * 100) + "%"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "aspect_ratio"
                            title: I18n.t("中间栏大小")
                            description: I18n.t("同时缩放 osu! 标志与两侧按钮。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.centerBarScale
                                    from: 0.75
                                    to: 1.25
                                    onMoved: value => Settings.centerBarScale = value
                                }
                                Text {
                                    width: 46
                                    text: Math.round(Settings.centerBarScale * 100) + "%"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "straighten"
                            title: I18n.t("按钮角度")
                            description: I18n.t("调整平行四边形斜边的倾斜程度。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.centerBarShear
                                    from: 0
                                    to: 32
                                    onMoved: value => Settings.centerBarShear = value
                                }
                                Text {
                                    width: 46
                                    text: Math.round(Settings.centerBarShear) + "°"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "toggle_on"
                            title: I18n.t("设置按钮")
                            description: I18n.t("最左侧的灰色设置按钮。")
                            ToggleSwitch {
                                checked: Settings.showCenterSettings
                                onToggled: value => Settings.showCenterSettings = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "sports_esports"
                            title: I18n.t("游戏按钮")
                            description: I18n.t("蓝色按钮，启动 osu!lazer。")
                            ToggleSwitch {
                                checked: Settings.showCenterGame
                                onToggled: value => Settings.showCenterGame = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "folder_open"
                            title: I18n.t("文件按钮")
                            description: I18n.t("金色文件夹按钮。")
                            ToggleSwitch {
                                checked: Settings.showCenterFiles
                                onToggled: value => Settings.showCenterFiles = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "terminal"
                            title: I18n.t("终端按钮")
                            description: I18n.t("绿色终端按钮。")
                            ToggleSwitch {
                                checked: Settings.showCenterTerminal
                                onToggled: value => Settings.showCenterTerminal = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "keyboard_arrow_down"
                            title: I18n.t("收起按钮")
                            description: I18n.t("最右侧的粉色收起按钮。")
                            ToggleSwitch {
                                checked: Settings.showCenterCollapse
                                onToggled: value => Settings.showCenterCollapse = value
                            }
                        }

                        Row {
                            spacing: 10
                            OsuButton {
                                text: I18n.t("恢复中间栏默认值")
                                icon: "restart_alt"
                                outlined: true
                                height: 36
                                onClicked: {
                                    Settings.centerBarEnabled = true;
                                    Settings.centerBarScale = 1.0;
                                    Settings.centerBarShear = 18;
                                    Settings.showCenterSettings = true;
                                    Settings.showCenterGame = true;
                                    Settings.showCenterFiles = true;
                                    Settings.showCenterTerminal = true;
                                    Settings.showCenterCollapse = true;
                                }
                            }
                        }
                    }

                    // ---------------------------------------------------- bottom bar
                    Column {
                        width: parent.width
                        spacing: 10
                        visible: UIState.settingsSection === 5

                        SettingRow {
                            width: parent.width
                            icon: "dashboard"
                            title: I18n.t("启用底部展开栏")
                            description: I18n.t("关闭后隐藏底部仪表盘入口；仍可通过 IPC 打开。")
                            ToggleSwitch {
                                checked: Settings.bottomDrawerEnabled
                                onToggled: value => Settings.bottomDrawerEnabled = value
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "view_week"
                            title: I18n.t("桌面概览布局")
                            description: I18n.t("横向铺满，或竖排固定在概览区域最右侧；竖向默认 3 个。")
                            Row {
                                spacing: 6
                                OsuButton {
                                    text: I18n.t("横向")
                                    icon: "view_week"
                                    height: 34
                                    horizontalPadding: 10
                                    outlined: Settings.overviewLayout !== "horizontal"
                                    onClicked: Settings.overviewLayout = "horizontal"
                                }
                                OsuButton {
                                    text: I18n.t("竖向")
                                    icon: "view_column"
                                    height: 34
                                    horizontalPadding: 10
                                    outlined: Settings.overviewLayout !== "vertical"
                                    onClicked: Settings.overviewLayout = "vertical"
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "view_week"
                            title: I18n.t("桌面概览数量")
                            description: I18n.t("固定展示的桌面卡片数量，默认 5 个。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.overviewLayout === "vertical"
                                        ? Settings.overviewVerticalCount
                                        : Settings.overviewDesktopCount
                                    from: Settings.overviewLayout === "vertical" ? 1 : 3
                                    to: 10
                                    onMoved: value => {
                                        if (Settings.overviewLayout === "vertical")
                                            Settings.overviewVerticalCount = Math.round(value);
                                        else
                                            Settings.overviewDesktopCount = Math.round(value);
                                    }
                                }
                                Text {
                                    width: 52
                                    text: Math.round(Settings.overviewLayout === "vertical"
                                        ? Settings.overviewVerticalCount : Settings.overviewDesktopCount) + I18n.t(" 个")
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "height"
                            title: I18n.t("展开高度")
                            description: I18n.t("底部仪表盘完全展开时的高度，最大不超过屏幕可用高度。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.bottomDrawerHeight
                                    from: 780
                                    to: 900
                                    onMoved: value => Settings.bottomDrawerHeight = Math.round(value)
                                }
                                Text {
                                    width: 52
                                    text: Math.round(Settings.bottomDrawerHeight) + " px"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "animation"
                            title: I18n.t("展开动画时长")
                            description: I18n.t("从底部卷出时的动画速度，数值越小越快。")
                            Row {
                                spacing: 12
                                OsuSlider {
                                    width: 250
                                    value: Settings.bottomDrawerAnimationMs
                                    from: 200
                                    to: 1200
                                    onMoved: value => Settings.bottomDrawerAnimationMs = Math.round(value)
                                }
                                Text {
                                    width: 52
                                    text: Math.round(Settings.bottomDrawerAnimationMs) + " ms"
                                    color: Theme.textSoft
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "visibility"
                            title: I18n.t("显示范围")
                            description: I18n.t("底部仪表盘只在当前工作区没有窗口时显示，避免遮挡应用。")
                            Text {
                                text: I18n.t("仅空桌面")
                                color: Theme.textSoft
                                font.family: Theme.fontDisplay
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }
                        }

                        Row {
                            spacing: 10
                            OsuButton {
                                text: I18n.t("恢复底部栏默认值")
                                icon: "restart_alt"
                                outlined: true
                                height: 36
                                onClicked: {
                                    Settings.bottomDrawerEnabled = true;
                                    Settings.bottomDrawerHeight = 780;
                                    Settings.bottomDrawerAnimationMs = 820;
                                }
                            }
                        }
                    }

                    // ---------------------------------------------------- top bar
                    Column {
                        width: parent.width
                        spacing: 10
                        visible: UIState.settingsSection === 6

                        TopBarSettings { width: parent.width }
                    }

                    // ---------------------------------------------------- system
                    Column {
                        width: parent.width
                        spacing: 10
                        visible: UIState.settingsSection === 7

                        SettingRow {
                            width: parent.width
                            icon: "hub"
                            title: I18n.t("合成器")
                            description: I18n.t("自动侦测 KWin / niri / Hyprland。")
                            Text {
                                text: Compositor.label + "  ·  " + Compositor.workspaces.length + " 个工作区"
                                color: Theme.textSoft
                                font.family: Theme.fontDisplay
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "monitor"
                            title: I18n.t("显示器")
                            description: Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "未侦测"
                            Text {
                                text: Quickshell.screens.length > 0 ? (Quickshell.screens[0].width + " × " + Quickshell.screens[0].height) : "—"
                                color: Theme.textSoft
                                font.family: Theme.fontDisplay
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "sports_esports"
                            title: I18n.t("游戏命令")
                            description: I18n.t("点击「开始游玩」时启动的程序。")
                            Rectangle {
                                width: 220
                                height: 38
                                radius: Theme.corner(12)
                                color: "#1fffffff"
                                border.width: 1
                                border.color: "#2effffff"
                                TextInput {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    verticalAlignment: TextInput.AlignVCenter
                                    text: Settings.gameCommand
                                    color: "#ffffffff"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 11
                                    selectByMouse: true
                                    onEditingFinished: Settings.gameCommand = text
                                }
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "folder_open"
                            title: I18n.t("配置文件")
                            description: Settings.filePath
                            OsuButton {
                                text: I18n.t("打开")
                                icon: "open_in_new"
                                outlined: true
                                height: 34
                                onClicked: Quickshell.execDetached(["xdg-open", Settings.configDir])
                            }
                        }

                        SettingRow {
                            width: parent.width
                            icon: "keyboard"
                            title: I18n.t("快捷键")
                            description: I18n.t("启动器：Dock 网格按钮  ·  IPC target: osu  ·  可在合成器中绑定快捷键")
                            OsuButton {
                                text: I18n.t("复制设置命令")
                                icon: "content_copy"
                                outlined: true
                                height: 34
                                onClicked: {
                                    Quickshell.execDetached(["wl-copy", "osu-pop ipc settings"]);
                                    UIState.showToast(I18n.t("已复制"), "osu-pop ipc settings", "content_copy");
                                }
                            }
                        }
                        PowerSettings { width: parent.width }
                    }

                    // ---------------------------------------------------- about
                    Column {
                        width: parent.width
                        spacing: 16
                        visible: UIState.settingsSection === 8

                        Item {
                            width: parent.width
                            height: 118
                            Image {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                width: 108
                                height: 108
                                source: Theme.logo
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                            }
                            Column {
                                anchors.left: parent.left
                                anchors.leftMargin: 132
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4
                                Text {
                                    text: "osu! pop"
                                    color: "#ffffffff"
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 38
                                    font.weight: Font.ExtraBold
                                }
                                Text {
                                    text: "A tiny osu!lazer-inspired desktop shell for Wayland"
                                    color: Theme.textSoft
                                    font.family: Theme.fontBody
                                    font.pixelSize: 12
                                }
                                Text {
                                    text: "Rust + Quickshell  ·  KWin / niri / Hyprland"
                                    color: Theme.textFaint
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 9
                                    font.letterSpacing: 0.7
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: "#1affffff" }

                        Text {
                            width: parent.width
                            text: I18n.t("这不是 osu! 官方客户端，而是一个用 Rust 和 Quickshell 编写的桌面外壳。主菜单、按钮布局、配色与音效参考了 osu!lazer。点击「开始游玩」会启动本机的 osu!lazer。")
                            color: Theme.textMuted
                            font.family: Theme.fontBody
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            lineHeight: 1.35
                        }

                        Text {
                            width: parent.width
                            text: I18n.t("界面与布局  ·  osu!lazer (MIT)  ·  背景素材  ·  ppy/osu-resources  ·  字体  ·  Nunito (OFL)  ·  框架  ·  Quickshell (MIT)")
                            color: Theme.textFaint
                            font.family: Theme.fontBody
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                        }

                        Row {
                            spacing: 10
                            OsuButton {
                                text: I18n.t("osu! 官网")
                                icon: "public"
                                outlined: true
                                onClicked: Quickshell.execDetached(["xdg-open", "https://osu.ppy.sh"])
                            }
                            OsuButton {
                                text: "Quickshell"
                                icon: "code"
                                outlined: true
                                onClicked: Quickshell.execDetached(["xdg-open", "https://quickshell.org"])
                            }
                            OsuButton {
                                text: "GitHub"
                                icon: "open_in_new"
                                outlined: true
                                onClicked: Quickshell.execDetached(["xdg-open", "https://github.com/ppy/osu"])
                            }
                        }

                        Text {
                            text: "Made with ♥ for the osu! community  ·  2026"
                            color: Theme.textFaint
                            font.family: Theme.fontDisplay
                            font.pixelSize: 10
                        }
                    }
                }
            }
        }
    }
    FileDialog {
        id: avatarDialog
        title: I18n.t("选择头像图片")
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.gif *.bmp)"]
        onAccepted: Settings.avatarPath = selectedFile
    }


}
