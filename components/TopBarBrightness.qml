import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 36
    implicitHeight: 44

    BarButton {
        id: brightnessButton
        anchors.centerIn: parent
        icon: SystemStatus.brightness < 0.3 ? "brightness_low" : (SystemStatus.brightness > 0.75 ? "brightness_high" : "brightness_6")
        tooltip: I18n.t("亮度") + " " + Math.round(SystemStatus.brightness * 100) + "%"
        onClicked: UIState.openOverlayAt("quick", brightnessButton)
    }

}
