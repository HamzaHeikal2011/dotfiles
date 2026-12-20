//@ pragma DropExpensiveFonts
// shell.qml — entry point.
// Quickshell loads this file automatically for a directory-based config
// (~/.config/quickshell/shell.qml).
import Quickshell
import "modules"
import "components"

ShellRoot {
    Variants {
        model: Quickshell.screens
        Bar { id: bar; screen: modelData }
    }
    Variants {
        model: Quickshell.screens
        WallpaperWindow { id: wallpaperWindow; screen: modelData }
    }
    ToastWindow {}
    OsdWindow {}
    WallpaperPicker {}
}
