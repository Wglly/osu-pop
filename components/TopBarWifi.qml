import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 36
    implicitHeight: 44

    BarButton {
        id: wifiButton
        anchors.centerIn: parent
        icon: WifiService.icon
        tooltip: "Wi-Fi：" + WifiService.summary
        active: WifiService.online
        onClicked: UIState.openOverlayAt("wifi", wifiButton)
    }
}
