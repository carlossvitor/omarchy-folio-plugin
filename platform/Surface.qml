import QtQuick
import Quickshell
import Quickshell.Wayland

// A window of the shell. Where it sits is one of "page" (behind everything),
// "line" (below windows), "above" (over windows) or "overlay" (above everything).
PanelWindow {
    property string layer: "line"
    // Whether it takes the keyboard while it is up.
    property bool keyboard: false
    // No screen here has a camera housing cut into it.
    readonly property real notchLeft: 0
    readonly property real notchRight: 0
    WlrLayershell.namespace: layer === "page" ? "carlos-folio-original-page" : (layer === "bar" ? "carlos-folio-original-bar" : "carlos-folio-original")
    WlrLayershell.layer: layer === "page" ? WlrLayer.Bottom : (layer === "bar" || layer === "above" ? WlrLayer.Top : (layer === "overlay" ? WlrLayer.Overlay : WlrLayer.Bottom))
    WlrLayershell.keyboardFocus: keyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
}
