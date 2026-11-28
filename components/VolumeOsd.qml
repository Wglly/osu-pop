import QtQuick
import "../core"

Item {
    id: root

    visible: UIState.osdVisible
    opacity: UIState.osdVisible ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 180 } }

    Item {
        anchors.left: parent.left
        anchors.leftMargin: 30
        anchors.verticalCenter: parent.verticalCenter
        width: 240
        height: brightnessMode ? 230 : 530

        readonly property bool brightnessMode: UIState.osdActive === "brightness"

        Column {
            visible: !parent.brightnessMode
            anchors.verticalCenter: parent.verticalCenter
            spacing: 18

            VolumeDial {
                value: Settings.uiSoundVolume
                active: UIState.osdActive === "effects"
                dialSize: 122
                label: I18n.t("音效")
            }
            VolumeDial {
                value: Audio.volume
                muted: Audio.muted
                active: UIState.osdActive === "master"
                dialSize: 166
                label: Audio.muted ? I18n.t("主音量 · 静音") : I18n.t("主音量")
            }
            VolumeDial {
                value: MprisController.volume
                active: UIState.osdActive === "music"
                dialSize: 140
                label: I18n.t("音乐")
            }
        }

        VolumeDial {
            visible: parent.brightnessMode
            anchors.centerIn: parent
            value: SystemStatus.brightness
            active: true
            dialSize: 190
            label: I18n.t("屏幕亮度")
        }
    }
}
