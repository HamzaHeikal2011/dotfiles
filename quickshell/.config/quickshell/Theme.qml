// Theme.qml — shared design tokens for the whole shell.
// Strictly monochrome: black, gray shades, off-white. No pure white.
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    // --- Core palette ---
    readonly property color background: "#121212"
    readonly property color backgroundAlt: "#0f0f0f"
    readonly property color foreground: "#e0e0e0"
    readonly property color muted: "#9a9a9a"
    readonly property color border: "#80808080"
    readonly property color activeBorder: "#8a8a8a"
    readonly property color inactiveBorder: "#2a2a2a"

    // --- Status colors (grayscale only) ---
    readonly property color warning: "#b0b0b0"
    readonly property color critical: "#d0d0d0"
    readonly property color recording: "#a0a0a0"
    readonly property color accent: "#8a8a8a"
    readonly property color tooltipBg: "#0f0f0f"

    // --- Typography ---
    readonly property string fontFamily: "CaskaydiaMono Nerd Font"
    readonly property int fontSize: 13
    readonly property int fontWeight: Font.DemiBold

    // --- Shape / layout ---
    readonly property int radius: 12
    readonly property int barHeight: 32
    readonly property int barWidth: 650
    readonly property int edgeMargin: 10
    readonly property int moduleSpacing: 2
    readonly property int innerPad: 6

    // --- Icon buttons ---
    readonly property int iconFontSize: 13
    readonly property int iconButtonSize: barHeight - 14
    readonly property int iconRowSpacing: 3
    readonly property int hoverPreviewHeadroom: 40

    // --- Motion ---
    readonly property int animFast: 120
    readonly property int animNormal: 200
    readonly property int animSlow: 400
    readonly property int easeType: Easing.OutCubic
    readonly property int easeTypeEmphasized: Easing.OutBack
}
