// BarButton.qml — reusable pill. Also reports its screen-centre x so
// Popup can anchor itself under the right module.
import QtQuick
import "../"

Item {
    id: root

    property string label: ""
    property string tooltipText: ""
    property color textColor: Theme.foreground
    property bool iconMode: false

    // Screen-space x of this button's centre. Popups bind to this.
    property real popupAnchorX: 0

    signal leftClicked()
    signal rightClicked()
    signal middleClicked()

    implicitWidth: iconMode ? Theme.iconButtonSize : (text.implicitWidth + Theme.innerPad)
    implicitHeight: iconMode ? Theme.iconButtonSize : (Theme.barHeight - 10)

    function _updateAnchor() {
        const p = mapToGlobal(0, 0);
        popupAnchorX = p.x + width / 2;
    }
    Component.onCompleted: Qt.callLater(_updateAnchor)
    onXChanged: _updateAnchor()
    onWidthChanged: _updateAnchor()

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius - 4
        color: Theme.foreground
        opacity: mouseArea.containsMouse ? 0.08 : 0.0

        Behavior on opacity {
            NumberAnimation { duration: Theme.animFast; easing.type: Theme.easeType }
        }
    }

    Text {
        id: text
        anchors.centerIn: parent
        text: root.label
        color: root.textColor
        font.family: Theme.fontFamily
        font.pixelSize: root.iconMode ? Theme.iconFontSize : Theme.fontSize
        font.weight: Theme.fontWeight
    }

    scale: mouseArea.pressed ? 0.92 : 1.0
    Behavior on scale {
        NumberAnimation { duration: Theme.animFast; easing.type: Theme.easeType }
    }

    Rectangle {
        visible: opacity > 0.01
        opacity: mouseArea.containsMouse && root.tooltipText.length > 0 ? 1.0 : 0.0
        anchors.top: parent.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter
        radius: Theme.radius - 4
        color: Theme.background
        border.width: 1
        border.color: Theme.border
        implicitWidth: previewText.implicitWidth + 16
        implicitHeight: 22
        z: 100

        Behavior on opacity {
            NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easeType }
        }

        Text {
            id: previewText
            anchors.centerIn: parent
            text: root.tooltipText
            color: Theme.foreground
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton) root.leftClicked();
            else if (mouse.button === Qt.RightButton) root.rightClicked();
            else if (mouse.button === Qt.MiddleButton) root.middleClicked();
        }
    }
}
