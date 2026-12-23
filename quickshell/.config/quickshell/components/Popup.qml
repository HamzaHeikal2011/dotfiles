// Popup.qml — shared dropdown panel.
// Anchors to the right side of the screen, aligned with the bar's right
// edge (where the network / bluetooth / notification / battery buttons
// live). Uses WlrKeyboardFocus.OnDemand so text fields inside panels
// (the Wi-Fi password prompt) can receive keyboard input — the
// "qt.qpa.wayland.textinput ... Trying to disable" WARN line will
// reappear; that's accepted.
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import "../"

PanelWindow {
    id: popup

    property var targetScreen: null
    screen: targetScreen ?? Quickshell.screens[0]

    property bool open: false
    property real anchorX: 0          // kept for API compatibility; unused
    property int panelWidth: 340
    property int panelHeight: 400

    default property alias content: contentLoader.sourceComponent

    property bool _closing: false
    visible: open || _closing

    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:popup"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Ignore

    // Anchor to the top-right. The panel's right edge lines up with the
    // bar's right edge, which puts it directly under the right-hand
    // modules.
    anchors { top: true; right: true }
    margins.top: Theme.barHeight + Theme.edgeMargin - 8
    margins.right: {
        const sw = screen ? screen.width : 1920;
        // Bar is centred with width Theme.barWidth. Bar's right edge is
        // at sw/2 + barWidth/2 = sw - (sw - barWidth) / 2 from the left.
        // Aligning the panel's right edge with the bar's right edge means
        // margins.right = (sw - barWidth) / 2.
        return Math.max(Theme.edgeMargin, (sw - Theme.barWidth) / 2);
    }

    implicitWidth: panelWidth
    implicitHeight: panelHeight + 8

    onOpenChanged: {
        if (open) {
            closeAnim.stop();
            _closing = false;
            openAnim.restart();
        } else {
            openAnim.stop();
            _closing = true;
            closeAnim.restart();
        }
    }

    ParallelAnimation {
        id: openAnim
        NumberAnimation { target: box; property: "y"; to: 8; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: box; property: "opacity"; to: 1; duration: 160; easing.type: Easing.OutCubic }
        NumberAnimation { target: box; property: "scale"; to: 1; duration: 180; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: closeAnim
        NumberAnimation { target: box; property: "y"; to: 0; duration: 140; easing.type: Easing.InCubic }
        NumberAnimation { target: box; property: "opacity"; to: 0; duration: 120; easing.type: Easing.InCubic }
        NumberAnimation { target: box; property: "scale"; to: 0.97; duration: 140; easing.type: Easing.InCubic }
        onFinished: popup._closing = false
    }

    HyprlandFocusGrab {
        windows: [popup]
        active: popup.open
        onCleared: popup.open = false
    }

    Rectangle {
        id: box
        width: parent.width
        height: parent.height - 8
        x: 0
        y: 0
        opacity: 0
        scale: 0.97
        radius: Theme.radius
        color: Theme.background
        border.width: 1
        border.color: Theme.border
        clip: true
        transformOrigin: Item.Top

        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.margins: 12
            active: popup.open
        }
    }
}
