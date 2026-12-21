// BatteryPanel.qml — battery detail: level, state, rate, time remaining.
// NOTE: properties are NOT `required`. `device` can be null at init, and
// marking `required` caused "Cannot assign to non-existent property" errors.
import Quickshell
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import "../"

Item {
    id: root
    implicitWidth: 320
    implicitHeight: 240

    property var device: null
    property bool ready: false
    property int pct: 0
    property bool charging: false

    readonly property real changeRate: (ready && device && device.changeRate !== undefined) ? device.changeRate : 0
    readonly property real timeToEmpty: (ready && device && device.timeToEmpty !== undefined) ? device.timeToEmpty : 0
    readonly property real timeToFull: (ready && device && device.timeToFull !== undefined) ? device.timeToFull : 0

    readonly property string stateText: {
        if (!ready || !device || device.state === undefined) return "No battery";
        switch (device.state) {
            case UPowerDeviceState.Charging: return "Charging";
            case UPowerDeviceState.Discharging: return "Discharging";
            case UPowerDeviceState.FullyCharged: return "Fully charged";
            case UPowerDeviceState.PendingCharge: return "Pending charge";
            case UPowerDeviceState.PendingDischarge: return "Pending discharge";
            case UPowerDeviceState.Empty: return "Empty";
            default: return "Unknown";
        }
    }

    readonly property string rateText: {
        if (!ready) return "";
        const w = Math.abs(changeRate);
        if (w < 0.05) return "";
        return w.toFixed(1) + "W " + (charging ? "↑" : "↓");
    }

    readonly property string etaText: {
        if (!ready) return "";
        const secs = charging ? timeToFull : timeToEmpty;
        if (!secs || secs <= 0) return "";
        const h = Math.floor(secs / 3600);
        const m = Math.floor((secs % 3600) / 60);
        const prefix = charging ? "Full in " : "Empty in ";
        return h > 0 ? (prefix + h + "h " + m + "m") : (prefix + m + "m");
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Battery"
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 1
                font.weight: Font.Bold
            }
            Item { Layout.fillWidth: true }
            Text {
                text: root.ready ? root.stateText : "—"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.ready ? (root.pct + "%") : "—"
            color: {
                if (!root.ready) return Theme.muted;
                if (!root.charging && root.pct <= 10) return Theme.critical;
                if (!root.charging && root.pct <= 20) return Theme.warning;
                return Theme.foreground;
            }
            font.family: Theme.fontFamily
            font.pixelSize: 36
            font.weight: Font.Bold
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 8
            radius: 4
            color: Theme.inactiveBorder

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, root.pct / 100))
                height: parent.height
                radius: 4
                color: {
                    if (!root.ready) return Theme.muted;
                    if (!root.charging && root.pct <= 10) return Theme.critical;
                    if (!root.charging && root.pct <= 20) return Theme.warning;
                    return Theme.foreground;
                }

                Behavior on width {
                    NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easeType }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 0

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Rate"
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.rateText.length > 0 ? root.rateText : "—"
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Time"
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.etaText.length > 0 ? root.etaText : "—"
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}
