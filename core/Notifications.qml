pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property var history: []
    property var toasts: []
    property int unread: 0

    function push(n) {
        if (!n) return;
        n.tracked = true;
        var next = [n];
        for (var i = 0; i < root.history.length; ++i) {
            if (root.history[i].id !== n.id)
                next.push(root.history[i]);
        }
        root.history = next.slice(0, 40);
        if (!Settings.dnd && UIState.overlay !== "notifications") {
            var t = [n];
            for (var j = 0; j < root.toasts.length; ++j) {
                if (root.toasts[j].id !== n.id)
                    t.push(root.toasts[j]);
            }
            root.toasts = t.slice(0, 4);
        }
        if (UIState.overlay !== "notifications")
            root.unread++;
    }

    function remove(n) {
        if (!n) return;
        try { n.dismiss(); } catch (e) {}
        root.history = root.history.filter(function(x) { return x.id !== n.id; });
        root.toasts = root.toasts.filter(function(x) { return x.id !== n.id; });
        root.unread = Math.min(root.unread, root.history.length);
    }

    function clearAll() {
        var copy = root.history.slice();
        for (var i = 0; i < copy.length; ++i) {
            try { copy[i].dismiss(); } catch (e) {}
        }
        root.history = [];
        root.toasts = [];
        root.unread = 0;
    }

    function markRead() {
        root.unread = 0;
    }

    function dismissToast(n) {
        root.toasts = root.toasts.filter(function(x) { return x.id !== n.id; });
    }

    function urgencyLabel(n) {
        if (!n) return "";
        if (n.urgency === NotificationUrgency.Critical) return "緊急";
        if (n.urgency === NotificationUrgency.Low) return I18n.t("低優先");
        return "";
    }

    property NotificationServer server: NotificationServer {
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: false
        bodyHyperlinksSupported: false
        bodyImagesSupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: notification => root.push(notification)
    }

    Connections {
        target: UIState
        function onOverlayChanged() {
            if (UIState.overlay === "notifications")
                root.toasts = [];
        }
    }

    Timer {
        interval: 5200
        repeat: false
        running: root.toasts.length > 0
        onTriggered: {
            if (root.toasts.length > 0)
                root.toasts = root.toasts.slice(0, root.toasts.length - 1);
        }
    }
}
