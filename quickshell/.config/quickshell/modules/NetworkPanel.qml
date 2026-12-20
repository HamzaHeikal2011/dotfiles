// NotificationPanel.qml — history with per-item dismiss, mark-read,
// DND toggle, and clear-all.
import QtQuick
import QtQuick.Layouts
import "../"

Item {
    id: root
    implicitWidth: 340
    implicitHeight: 420

    property bool open: false

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // Header
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Notifications"
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 1
                font.weight: Font.Bold
            }
            Text {
                visible: Notifications.unreadCount > 0
                text: "(" + Notifications.unreadCount + ")"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                implicitWidth: 54; implicitHeight: 24
                radius: 6
                color: Notifications.dnd ? Theme.foreground : Theme.backgroundAlt
                border.width: Notifications.dnd ? 0 : 1
                border.color: Theme.border
                Text {
                    anchors.centerIn: parent
                    text: "DND"
                    color: Notifications.dnd ? Theme.background : Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Notifications.toggleDnd()
                }
            }
        }

        // Clear all
        Rectangle {
            visible: Notifications.history.length > 0
            Layout.fillWidth: true
            implicitHeight: 28
            radius: Theme.radius - 4
            color: Theme.backgroundAlt
            border.width: 1
            border.color: Theme.border
            Text {
                anchors.centerIn: parent
                text: "Clear all"
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifications.clearAll()
            }
        }

        // History list
        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            model: Notifications.history

            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index

                width: ListView.view.width
                implicitHeight: contentCol.implicitHeight + 16
                radius: Theme.radius - 6
                color: row.modelData.read ? Theme.backgroundAlt : Theme.background
                border.width: 1
                border.color: row.modelData.read ? Theme.inactiveBorder : Theme.activeBorder

                ColumnLayout {
                    id: contentCol
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: row.modelData.appName
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: row.modelData.time
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                        Text {
                            visible: !row.modelData.read
                            text: "●"
                            color: Theme.foreground
                            font.pixelSize: 9
                        }
                    }

                    Text {
                        text: row.modelData.summary
                        color: Theme.foreground
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        visible: row.modelData.body.length > 0
                        text: row.modelData.body
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        maximumLineCount: 2
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.rightMargin: 24
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Notifications.markRead(row.modelData.id)
                }

                // Dismiss button
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 4
                    implicitWidth: 22; implicitHeight: 22
                    radius: 6
                    color: closeHover.containsMouse ? Theme.backgroundAlt : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: "󰅖"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                    MouseArea {
                        id: closeHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Notifications.dismiss(row.modelData.id)
                    }
                }
            }
        }

        // Empty state
        Text {
            visible: Notifications.history.length === 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: "No notifications"
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }
}
