pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    property bool dnd: false
    property bool panelOpen: false

    property var history: []
    readonly property int unreadCount: history.filter(n => !n.read).length

    readonly property string iconState: {
        const hasUnread = unreadCount > 0;
        if (dnd) return hasUnread ? "dnd-notification" : "dnd-none";
        return hasUnread ? "notification" : "none";
    }

    property var toastQueue: []

    function pushToast(entry, timeoutMs) {
        const withExpiry = Object.assign({}, entry, {
            expiresAt: Date.now() + timeoutMs
        });
        toastQueue = [...toastQueue, withExpiry];
    }

    function dismissToast(id) {
        toastQueue = toastQueue.filter(t => t.id !== id);
    }

    // Dismiss one notification from history and from the server.
    function dismiss(id) {
        root.history = root.history.filter(n => n.id !== id);
        root.toastQueue = root.toastQueue.filter(t => t.id !== id);
        for (const n of server.trackedNotifications.values) {
            if (n.id === id) n.dismiss();
        }
    }

    function markRead(id) {
        root.history = root.history.map(n =>
            n.id === id ? Object.assign({}, n, { read: true }) : n
        );
    }

    Timer {
        interval: 500
        running: true
        repeat: true
        onTriggered: {
            const now = Date.now();
            if (root.toastQueue.some(t => t.expiresAt <= now)) {
                root.toastQueue = root.toastQueue.filter(t => t.expiresAt > now);
            }
        }
    }

    function toggleDnd() { root.dnd = !root.dnd; }
    function togglePanel() { root.panelOpen = !root.panelOpen; }

    function markAllRead() {
        root.history = root.history.map(n =>
            n.read ? n : Object.assign({}, n, { read: true })
        );
    }

    function clearAll() {
        root.history = [];
        root.toastQueue = [];
        for (const n of server.trackedNotifications.values) n.dismiss();
    }

    function closeLatest() {
        const values = server.trackedNotifications.values;
        if (values.length > 0) values[values.length - 1].dismiss();
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true

        onNotification: (notification) => {
            notification.tracked = true;
            const entry = {
                id: notification.id,
                appName: notification.appName || "Unknown",
                summary: notification.summary || "",
                body: notification.body || "",
                time: new Date().toLocaleTimeString(Qt.locale(), "h:mm AP"),
                urgency: notification.urgency,
                read: false
            };
            root.history = [entry, ...root.history].slice(0, 100);
            if (!root.dnd) {
                const timeout = notification.expireTimeout > 0
                    ? notification.expireTimeout
                    : 5000;
                root.pushToast(entry, timeout);
            }
        }
    }

    IpcHandler {
        target: "notifications"
        function toggleDnd(): void { root.toggleDnd(); }
        function togglePanel(): void { root.togglePanel(); }
        function clearAll(): void { root.clearAll(); }
        function closeLatest(): void { root.closeLatest(); }
    }
}
