// BatteryIndicator.qml — bar indicator for battery, backed by UPower.
// Declares popupScreen so Bar.qml can assign it.
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Io
import QtQuick
import "../"
import "../components"

BarButton {
    id: root

    // Bar.qml assigns this on every indicator.
    property var popupScreen: null

    readonly property var device: UPower.displayDevice
    readonly property bool ready: device && device.ready && device.isLaptopBattery

    readonly property real rawPct: ready ? device.percentage : 0
    readonly property int pct: ready
        ? Math.round(rawPct <= 1 ? rawPct * 100 : rawPct)
        : 0

    readonly property bool charging: ready && device.state === UPowerDeviceState.Charging

    readonly property var icons: [
        "󰁺", "󰁻", "󰁼", "󰁽", "󰁾",
        "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"
    ]
    readonly property var chargingIcons: [
        "󰢜", "󰂆", "󰂇", "󰂈", "󰢝",
        "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"
    ]

    iconMode: true
    visible: ready
    label: ready ? iconFor(pct) : ""
    textColor: {
        if (pct <= 10 && !charging) return Theme.critical;
        if (pct <= 20 && !charging) return Theme.warning;
        return Theme.foreground;
    }
    tooltipText: {
        if (!ready) return "";
        const rate = Math.abs(device.changeRate).toFixed(1);
        return charging
            ? (rate + "W↑ " + pct + "%")
            : (rate + "W↓ " + pct + "%");
    }

    function iconFor(percentage) {
        const idx = Math.max(0, Math.min(icons.length - 1, Math.floor(percentage / 10)));
        return (root.charging ? root.chargingIcons : root.icons)[idx];
    }

    onLeftClicked: popup.open = !popup.open

    Popup {
        id: popup
        targetScreen: root.popupScreen
        anchorX: root.popupAnchorX
        panelWidth: 320
        panelHeight: 240
        content: BatteryPanel {
            device: root.device
            ready: root.ready
            pct: root.pct
            charging: root.charging
        }
    }
}
