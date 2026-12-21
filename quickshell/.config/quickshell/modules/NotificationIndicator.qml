// NotificationIndicator.qml — native Quickshell.Notifications, proper glyphs.
// NOTE: NotificationPanel { } is instantiated without an `open:` binding
// because the panel does not expose that property. The `Loader.active:
// popup.open` inside Popup already handles lazy instantiation.
import QtQuick
import "../"
import "../components"

BarButton {
    id: root
    property var popupScreen: null

    readonly property var icons: ({
        "notification": "󰂚",
        "none": "󰂛",
        "dnd-notification": "󰂛",
        "dnd-none": "󰂛"
    })

    iconMode: true
    label: icons[Notifications.iconState] ?? ""
    tooltipText: Notifications.unreadCount > 0
        ? (Notifications.unreadCount + " unread")
        : ""

    onLeftClicked: popup.open = !popup.open
    onRightClicked: Notifications.toggleDnd()

    Popup {
        id: popup
        targetScreen: root.popupScreen
        anchorX: root.popupAnchorX
        panelWidth: 360
        panelHeight: 440
        content: NotificationPanel {}
    }
}
