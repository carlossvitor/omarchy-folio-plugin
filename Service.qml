pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

// The original Folio Page runs inside Omarchy's Quickshell process.
Item {
    id: root
    property string omarchyPath: ""
    property var shell: null
    property var manifest: null
    property var pluginRegistry: null
    property var barWidgetRegistry: null

    Variants {
        model: Quickshell.screens
        delegate: Page {
            required property var modelData
            screen: modelData
        }
    }

    IpcHandler {
        target: "carlos.folio-original"
        function show(name: string): void { ShellState.show(name); }
        function next(): void { ShellState.show("next"); }
        function previous(): void { ShellState.show("prev"); }
    }
}
