pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "../core"

Column {
    id: root
    spacing: 10
    readonly property int index: SliderLaunch.editIndex
    readonly property var track: SliderLaunch.tracks[index]
    function tr(c,e) { return I18n.english ? e : c }
    function edit(key,value) { SliderLaunch.edit(index,key,value) }
    SettingRow {
        width: parent.width
        icon: "album"
        title: "Vinyl Mode"
        description: root.tr("双击播放或暂停，拖动外圈定位。右键依次设置 A、B 和清除循环。沉浸模式显示歌词。","Double-click to toggle playback. Drag the rim to seek. Right-click for A, B and reset. Immersive shows lyrics.")
        Row {
            spacing: 4
            Repeater {
                model: I18n.english ? ["Classic","Vinyl","Immersive"] : ["经典","唱片","沉浸"]
                OsuButton {
                    required property int index
                    required property string modelData
                    text: modelData; outlined: index !== Settings.vinylMode
                    fontSize: 13; width: I18n.english ? 85 : 63; height: 36
                    onClicked: {
                        Settings.vinylMode = index
                        if (index) Settings.centerAlbumArt = true
                    }
                }
            }
        }
    }
    SettingRow {
        width: parent.width
        visible: Settings.vinylMode > 0
        icon: "palette"
        title: root.tr("使用封面强调色","Use artwork colors")
        description: root.tr("只影响唱片进度环与频谱。","Only affects the progress ring and spectrum.")
        ToggleSwitch { checked: Settings.vinylTint; onToggled: value => Settings.vinylTint = value }
    }
    SettingRow {
        width: parent.width
        icon: "route"
        title: "Slider Launch"
        description: root.tr("按住中心 370 毫秒，滑到目标松开。回到圆心取消。","Hold for 370 ms and release on a target. Return to cancel.")
        ToggleSwitch { checked: Settings.sliderLaunch; onToggled: value => Settings.sliderLaunch = value }
    }
    SettingRow {
        width: parent.width
        icon: "adjust"
        title: "Drop Circle"
        description: root.tr("将文件或文字拖入桌面中央，松在动作上或圆心。应用会加入下方选中的轨道。","Drag a file or text to the center. Drop on an action or the hub. Apps join the selected track.")
        ToggleSwitch { checked: Settings.dropCircle; onToggled: value => Settings.dropCircle = value }
    }
    Rectangle {
        width: parent.width
        height: form.height + 32
        radius: Theme.corner(18)
        color: Theme.panelFlat
        visible: Settings.sliderLaunch
        component Field: TextField {
            height: 38
            color: Theme.text
            selectByMouse: true
            font.pixelSize: 14
            leftPadding: 12
            background: Rectangle {
                radius: Theme.corner(10); color: Theme.ink
                border.color: parent.activeFocus ? Theme.pinkLight : Theme.line
            }
        }
        Column {
            id: form
            anchors.centerIn: parent
            width: parent.width - 32
            spacing: 12
            Row {
                width: parent.width; spacing: 6
                Repeater {
                    model: ["↑","→","↓","←"]
                    OsuButton {
                        required property int index
                        required property string modelData
                        width: (form.width - 18)/4; height: 38
                        icon: SliderLaunch.icons[SliderLaunch.tracks[index].icon]
                        text: modelData
                        accent: SliderLaunch.colors[SliderLaunch.tracks[index].color]
                        outlined: root.index !== index
                        onClicked: { forceActiveFocus(); SliderLaunch.editIndex = index }
                    }
                }
            }
            Row {
                spacing: 8
                Field {
                    width: form.width - 134
                    text: root.track.label; maximumLength: 20
                    onTextEdited: root.edit("label",text)
                }
                OsuButton {
                    width: 58; height: 38; text: ""; icon: SliderLaunch.icons[root.track.icon]; outlined: true
                    onClicked: root.edit("icon",(root.track.icon+1)%SliderLaunch.icons.length)
                }
                OsuButton {
                    width: 58; height: 38; text: ""; icon: "palette"; accent: SliderLaunch.colors[root.track.color]
                    onClicked: root.edit("color",(root.track.color+1)%4)
                }
            }
            Text {
                width: parent.width; wrapMode: Text.Wrap
                color: Theme.textSoft; font.pixelSize: 13
                text: root.tr("应用 ID 或名称用英文逗号分隔。@game 启动游戏，@media 打开播放器面板。","Comma-separated app IDs or names. @game launches the game, @media opens playback controls.")
            }
            Field {
                width: parent.width; text: root.track.apps; maximumLength: 512
                onTextEdited: root.edit("apps",text)
            }
            Row {
                spacing: 10
                Text { text: root.tr("工作区（0 为当前）","Workspace (0 = current)"); color: Theme.text; anchors.verticalCenter: parent.verticalCenter }
                Field {
                    width: 55; text: String(root.track.ws); maximumLength: 2
                    validator: IntValidator { bottom: 0; top: 99 }
                    onTextEdited: root.edit("ws",Number(text))
                }
                Text { text: root.tr("开启勿扰","Enable DND"); color: Theme.text; anchors.verticalCenter: parent.verticalCenter }
                ToggleSwitch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: root.track.dnd; onToggled: value => root.edit("dnd",value)
                }
            }
        }
    }
}
