pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

// Omarchy mounts this component as its active bar. The visual line is the
// original Folio TopLine, while the rest of the shell remains Omarchy-owned.
Item {
    id: root
    property string omarchyPath: ""
    property var shell: null
    property var manifest: null
    property var pluginRegistry: null
    property var barWidgetRegistry: null
    property var barConfig: ({})

    Variants {
        model: Quickshell.screens
        delegate: TopLine {
            required property var modelData
            screen: modelData
        }
    }

    TrayMenu {}
}
