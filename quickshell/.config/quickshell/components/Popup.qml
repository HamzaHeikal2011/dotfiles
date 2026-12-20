// Popup.qml — shared dropdown panel.
// - positions itself under the bar button that opened it (anchorX)
// - slides + fades in/out
// - uses WlrKeyboardFocus.None (fixes Qt textinput "disableSurface" warning)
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
    property real anchorX: 0          // screen x of the bar button centre
    property int panelWidth: 320
    property int panelHeight: 240

    default property alias content: contentLoader.sourceComponent

    // Keep the surface alive while the close animation runs.
    property bool _closing: false
    visible: open || _closing

    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:popup"
    // None because these panels contain no text inputs. OnDemand made Qt try
    // to disable a surface that wasn't focused, producing the warning.
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    focusable: false
    exclusionMode: ExclusionMode.Ignore

    anchors { top: true; left: true }
    margins.top: Theme.barHeight + Theme.edgeMargin - 8
    margins.left: {
        const screenW = screen ? screen.width : 1920;
        const centred = anchorX - panelWidth / 2;
        return Math.max(Theme.edgeMargin,
                        Math.min(centred, screenW - panelWidth - Theme.edgeMargin));
    }

    implicitWidth: panelWidth
    implicitHeight: panelHeight + 8

    onOpenChanged: {
        if (open) {
            _closing = false;
            openAnim.restart();
        } else {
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
        anchors.fill: parent
        anchors.topMargin: 0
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
