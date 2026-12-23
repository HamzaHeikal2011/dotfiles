// NetworkPanel.qml — Wi-Fi list, auto-scans on open, connect/disconnect/
// forget, password prompt for secured networks.
import Quickshell
import Quickshell.Networking
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../"

Item {
    id: root
    implicitWidth: 340
    implicitHeight: 400

    property bool open: false

    readonly property var wifiDevice: {
        const devs = Networking.devices ? Networking.devices.values : [];
        return devs.find(d => d.type === DeviceType.Wifi) ?? null;
    }

    readonly property var networks: {
        if (!wifiDevice || !wifiDevice.networks) return [];
        const vals = wifiDevice.networks.values.slice();
        return vals.sort((a, b) => {
            if (a.connected !== b.connected) return a.connected ? -1 : 1;
            return (b.signalStrength ?? 0) - (a.signalStrength ?? 0);
        });
    }

    property var pendingNetwork: null

    function signalIcon(s) {
        const i = Math.min(4, Math.max(0, Math.floor((s ?? 0) * 5)));
        return ["󰤯","󰤟","󰤢","󰤥","󰤨"][i];
    }

    function tryConnect(net) {
        if (net.security === WifiSecurityType.Open || net.known) {
            net.connect();
        } else {
            pendingNetwork = net;
            Qt.callLater(() => passwordField.forceActiveFocus());
        }
    }

    // Turn scanning on for the lifetime of the panel so new networks show up.
    Component.onCompleted: {
        if (root.wifiDevice) root.wifiDevice.scannerEnabled = true;
    }
    Component.onDestruction: {
        if (root.wifiDevice) root.wifiDevice.scannerEnabled = false;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // Header
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Wi-Fi"
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 1
                font.weight: Font.Bold
            }
            Item { Layout.fillWidth: true }
            Text {
                visible: root.wifiDevice?.scannerEnabled ?? false
                text: "Scanning…"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
        }

        // Rescan
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 30
            radius: Theme.radius - 4
            color: Theme.backgroundAlt
            border.width: 1
            border.color: Theme.border

            Text {
                anchors.centerIn: parent
                text: "Rescan networks"
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.wifiDevice) {
                        root.wifiDevice.scannerEnabled = false;
                        root.wifiDevice.scannerEnabled = true;
                    }
                }
            }
        }

        // Password prompt
        Rectangle {
            visible: root.pendingNetwork !== null
            Layout.fillWidth: true
            implicitHeight: 84
            radius: Theme.radius - 6
            color: Theme.backgroundAlt
            border.width: 1
            border.color: Theme.activeBorder

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                Text {
                    text: root.pendingNetwork
                        ? ("Password for " + root.pendingNetwork.name) : ""
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    TextField {
                        id: passwordField
                        Layout.fillWidth: true
                        placeholderText: "PSK"
                        echoMode: TextInput.Password
                        color: Theme.foreground
                        placeholderTextColor: Theme.muted
                        background: Rectangle {
                            color: Theme.background
                            radius: 6
                            border.width: 1
                            border.color: Theme.border
                        }
                        onAccepted: {
                            if (root.pendingNetwork) {
                                root.pendingNetwork.connectWithPsk(text);
                                root.pendingNetwork = null;
                                text = "";
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 56; implicitHeight: 28
                        radius: 6
                        color: Theme.foreground
                        Text {
                            anchors.centerIn: parent
                            text: "Connect"
                            color: Theme.background
                            font.pixelSize: 11
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.pendingNetwork) {
                                    root.pendingNetwork.connectWithPsk(passwordField.text);
                                    root.pendingNetwork = null;
                                    passwordField.text = "";
                                }
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 24; implicitHeight: 28
                        radius: 6
                        color: "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: Theme.muted
                            font.pixelSize: 12
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.pendingNetwork = null
                        }
                    }
                }
            }
        }

        // Network list
        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            model: root.networks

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
                        text: root.signalIcon(row.modelData.signalStrength)
                        color: row.modelData.connected ? Theme.foreground : Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.iconFontSize
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Text {
                            text: row.modelData.name || "(hidden)"
                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: {
                                if (row.modelData.connected) return "Connected";
                                if (row.modelData.known) return "Saved";
                                return row.modelData.security === WifiSecurityType.Open
                                    ? "Open" : "Secured";
                            }
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                    }

                    Text {
                        text: Math.round((row.modelData.signalStrength ?? 0) * 100) + "%"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }

                    Rectangle {
                        visible: row.modelData.known
                        implicitWidth: 24; implicitHeight: 24
                        radius: 6
                        color: forgetHover.containsMouse ? Theme.background : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "󰅖"
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                        MouseArea {
                            id: forgetHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: row.modelData.forget()
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.rightMargin: 32
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (row.modelData.connected) row.modelData.disconnect();
                        else root.tryConnect(row.modelData);
                    }
                }
            }
        }

        Text {
            visible: root.networks.length === 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: {
                if (!root.wifiDevice) return "No Wi-Fi adapter";
                if (root.wifiDevice.scannerEnabled) return "Scanning…";
                return "No networks found";
            }
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }
}
