// BluetoothIndicator.qml — native BlueZ, proper glyphs.
import Quickshell.Bluetooth
import Quickshell.Io
import QtQuick
import "../"
import "../components"

BarButton {
    id: root
    property var popupScreen: null

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property int connectedCount: {
        if (!adapter) return 0;
        let count = 0;
        for (const dev of adapter.devices.values) if (dev.connected) count++;
        return count;
    }

    readonly property string iconOn: "󰂯"
    readonly property string iconOff: "󰂲"

    iconMode: true
    label: (!adapter || !adapter.enabled) ? iconOff : iconOn
    textColor: (!adapter || !adapter.enabled)
        ? Theme.muted
        : (connectedCount > 0 ? Theme.foreground : Theme.muted)
    tooltipText: (!adapter || !adapter.enabled)
        ? "Bluetooth off"
        : ("Devices connected: " + connectedCount)

    onLeftClicked: popup.open = !popup.open
    onRightClicked: launchProc.running = true

    Process {
        id: launchProc
        command: ["sh", "-c", "~/.dotfiles/bin/launch-bluetooth"]
    }

    Popup {
        id: popup
        targetScreen: root.popupScreen
        anchorX: root.popupAnchorX
        panelWidth: 340
        panelHeight: 400
        content: BluetoothPanel { adapter: root.adapter }
    }
}
