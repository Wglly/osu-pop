import QtQuick
import "../core"

Item {
    implicitWidth: 36
    implicitHeight: 44

    BarButton {
        id: bellButton
        anchors.centerIn: parent
        icon: Notifications.unread > 0 ? "notifications_active" : "notifications"
        tooltip: I18n.t("通知")
        badge: Notifications.unread
        active: Notifications.unread > 0
        onClicked: {
            Notifications.markRead();
            Notifications.toasts = [];
            UIState.openOverlayAt("notifications", bellButton);
        }
    }
}
