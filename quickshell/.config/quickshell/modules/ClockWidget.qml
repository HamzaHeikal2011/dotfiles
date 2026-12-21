// ClockWidget.qml — mirrors waybar's clock module (12h + right-click tz-select).
// Uses SystemClock instead of spawning `date` every second.
import Quickshell
import Quickshell.Io
import QtQuick
import "../"
import "../components"

BarButton {
    id: root

    // Declared so Bar.qml can assign it (the bar passes the target screen
    // to every indicator uniformly). Not used by the clock itself.
    property var popupScreen: null

    label: Qt.formatDateTime(clock.date, "hh:mm AP")
    tooltipText: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")

    onRightClicked: tzProc.running = true

    // Minutes precision is enough for hh:mm — no per-second wakeups.
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Process {
        id: tzProc
        command: [
            "sh", "-c",
            "~/.dotfiles/bin/launch-floating-terminal-with-presentation ~/.dotfiles/bin/tz-select"
        ]
    }
}
