import QtQuick
import "../core"

Item {
    id: root

    implicitWidth: 36
    implicitHeight: 44

    BarButton {
        id: bluetoothButton
        anchors.centerIn: parent
        icon: BluetoothService.icon
        tooltip: I18n.t("蓝牙") + "：" + BluetoothService.summary
        active: BluetoothService.powered && BluetoothService.connectedCount > 0
        badge: BluetoothService.connectedCount
        onClicked: UIState.openOverlayAt("bluetooth", bluetoothButton)
    }
}
