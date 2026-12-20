// BluetoothPanel.qml — adapter toggle, discoverability, device list with
// connect/disconnect and battery.
import Quickshell
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
import "../"

Item {
    id: root
    implicitWidth: 320
    implicitHeight: 380

    property var adapter: Bluetooth.defaultAdapter

    readonly property var devices: {
        if (!adapter || !adapter.devices) return [];
        const vals = adapter.devices.values.slice();
        return vals.sort((a, b) => {
            if (a.connected !== b.connected) return a.connected ? -1 : 1;
            return (a.name ?? a.address ?? "").localeCompare(b.name ?? b.address ?? "");
        });
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // Header
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Bluetooth"
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 1
                font.weight: Font.Bold
            }
            Item { Layout.fillWidth: true }
            Text {
                visible: root.adapter?.discovering ?? false
                text: "Discovering…"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
        }

        // Adapter toggle
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 32
            radius: Theme.radius - 4
            color: Theme.backgroundAlt
            border.width: 1
            border.color: Theme.border

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                Text {
                    text: root.adapter?.enabled ? "On" : "Off"
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Rectangle {
                    implicitWidth: 40; implicitHeight: 20; radius: 10
                    color: root.adapter?.enabled ? Theme.foreground : Theme.inactiveBorder
                    Rectangle {
                        width: 16; height: 16; radius: 8
                        y: 2
                        x: root.adapter?.enabled ? parent.width - width - 2 : 2
                        color: Theme.background
                        Behavior on x { NumberAnimation { duration: Theme.animFast } }
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
            }
        }

        // Discoverable toggle
        Rectangle {
            visible: root.adapter?.enabled ?? false
            Layout.fillWidth: true
            implicitHeight: 30
            radius: Theme.radius - 4
            color: Theme.backgroundAlt
            border.width: 1
            border.color: Theme.border

            Text {
                anchors.centerIn: parent
                text: root.adapter?.discoverable ? "Discoverable: On" : "Discoverable: Off"
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: if (root.adapter) root.adapter.discoverable = !root.adapter.discoverable
            }
        }

        // Device list
        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            model: root.devices

            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index

                width: ListView.view.width
                implicitHeight: 48
                radius: Theme.radius - 6
                color: row.modelData.connected ? Theme.backgroundAlt : "transparent"
                border.width: row.modelData.connected ? 1 : 0
                border.color: Theme.activeBorder

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    Text {
                        text: row.modelData.connected ? "󰂯" : "󰂲"
                        color: row.modelData.connected ? Theme.foreground : Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.iconFontSize
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            text: row.modelData.name || row.modelData.deviceName || row.modelData.address
                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: {
                                let parts = [];
                                if (row.modelData.connected) parts.push("Connected");
                                if (row.modelData.batteryAvailable) {
                                    parts.push(Math.round(row.modelData.battery * 100) + "%");
                                }
                                return parts.join(" · ");
                            }
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                    }

                    // Connect / disconnect button
                    Rectangle {
                        implicitWidth: 68; implicitHeight: 26
                        radius: 6
                        color: row.modelData.connected ? Theme.inactiveBorder : Theme.foreground
                        Text {
                            anchors.centerIn: parent
                            text: row.modelData.connected ? "Disconnect" : "Connect"
                            color: row.modelData.connected ? Theme.foreground : Theme.background
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: row.modelData.connected = !row.modelData.connected
                        }
                    }
                }
            }
        }

        // Empty state
        Text {
            visible: root.devices.length === 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root.adapter ? "No devices" : "No Bluetooth adapter"
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }
}
