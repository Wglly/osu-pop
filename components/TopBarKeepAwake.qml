import QtQuick
import "../core"
import "../components"

Item {
    implicitWidth: 36
    implicitHeight: 44

    BarButton {
        anchors.centerIn: parent
        icon: "coffee"
        active: KeepAwake.active
        tooltip: KeepAwake.active ? I18n.t("保持唤醒：开启") : I18n.t("保持唤醒：关闭")
        onClicked: KeepAwake.toggle()
    }
}
