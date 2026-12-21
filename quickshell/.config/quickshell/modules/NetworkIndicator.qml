// NetworkIndicator.qml — native Quickshell.Networking, no nmcli polling.
import Quickshell
import Quickshell.Networking
import Quickshell.Io
import QtQuick
import "../"
import "../components"

BarButton {
    id: root
    property var popupScreen: null
    iconMode: true

    readonly property var devices: Networking.devices ? Networking.devices.values : []
    readonly property var connectedDevice: devices.find(d => d.connected) ?? null
    readonly property bool isWifi: connectedDevice ? connectedDevice.type === DeviceType.Wifi : false
    readonly property bool isWired: connectedDevice ? connectedDevice.type === DeviceType.Wired : false

    readonly property var activeNetwork: {
        if (!isWifi || !connectedDevice || !connectedDevice.networks) return null;
        const nets = connectedDevice.networks.values ?? [];
        return nets.find(n => n.connected) ?? null;
    }

    readonly property real signalStrength: activeNetwork ? activeNetwork.signalStrength : 0
    readonly property var wifiIcons: ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"]

    readonly property string icon: {
        if (!connectedDevice) return "󰤭";
        if (isWired) return "󰈀";
        const idx = Math.min(4, Math.max(0, Math.floor(signalStrength * 5)));
        return wifiIcons[idx];
    }

    readonly property string tooltip: {
        if (!connectedDevice) return "Disconnected";
        if (isWired) return "Ethernet connected";
        return activeNetwork ? (activeNetwork.name ?? "Wi-Fi connected") : "Wi-Fi connected";
    }

    label: icon
    tooltipText: tooltip

    onLeftClicked: popup.open = !popup.open
    onRightClicked: launchProc.running = true

    Process {
        id: launchProc
        command: ["sh", "-c", "~/.dotfiles/bin/launch-wifi"]
    }

    Popup {
        id: popup
        targetScreen: root.popupScreen
        anchorX: root.popupAnchorX
        panelWidth: 340
        panelHeight: 380
        content: NetworkPanel { open: popup.open }
    }
}
