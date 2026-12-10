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
    property bool folioActive: false

    function applyWindowOpacity() {
        Quickshell.execDetached(["bash",
            (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config"))
                + "/omarchy/plugins/carlos.folio-original/opacity.sh",
            folioActive ? "on" : "off"]);
    }

    Binding {
        target: RingState
        property: "enabled"
        value: root.folioActive
    }

    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/omarchy/current/theme.name"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            root.folioActive = text().trim() === "folio";
            root.applyWindowOpacity();
        }
    }

    Variants {
        model: root.folioActive ? Quickshell.screens : []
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
