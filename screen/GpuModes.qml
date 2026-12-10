import QtQuick
import Quickshell.Io
import qs.Ui
import qs.Commons

// Cardwire modes in the Omarchy Screen panel.
Column {
    id: gpu
    required property var bar
    property bool panelOpen: false
    property string mode: ""
    property string requestedMode: ""
    property string error: ""
    readonly property bool busy: switchProc.running
    width: parent.width
    spacing: Style.space(6)

    function refresh() {
        if (!readProc.running)
            readProc.running = true;
    }

    function setMode(next) {
        if (busy || !["integrated", "hybrid", "smart"].includes(next) || next === mode)
            return;
        requestedMode = next;
        error = "";
        switchProc.command = ["cardwire", "set", next];
        switchProc.running = true;
    }

    onPanelOpenChanged: if (panelOpen) refresh()

    Process {
        id: readProc
        command: ["cardwire", "get"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                const match = String(text || "").match(/Current Mode:\s*(integrated|hybrid|smart)/i);
                gpu.mode = match ? match[1].toLowerCase() : "";
            }
        }
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                gpu.mode = "";
                gpu.error = "Cardwire indisponível";
            } else {
                gpu.error = "";
            }
        }
    }

    Process {
        id: switchProc
        stdout: StdioCollector { waitForEnd: true }
        onExited: function(exitCode) {
            if (exitCode === 0) {
                gpu.mode = gpu.requestedMode;
                recheck.restart();
            } else {
                gpu.error = "Não foi possível mudar o modo";
            }
        }
    }

    Timer {
        id: recheck
        interval: 350
        onTriggered: gpu.refresh()
    }
    Timer {
        interval: 5000
        running: gpu.panelOpen
        repeat: true
        onTriggered: gpu.refresh()
    }

    PanelSeparator {
        foreground: gpu.bar.foreground
    }
    PanelSectionHeader {
        text: "GPU MODE"
        foreground: gpu.bar.foreground
        fontFamily: gpu.bar.fontFamily
    }
    Row {
        id: choices
        width: parent.width
        spacing: Style.spacing.xs
        readonly property real cellWidth: (width - spacing * 2) / 3
        Repeater {
            model: ["integrated", "hybrid", "smart"]
            Button {
                required property string modelData
                text: modelData === "integrated" ? "Integrated" : modelData === "hybrid" ? "Hybrid" : "Smart"
                width: choices.cellWidth
                fontSize: Style.font.caption
                foreground: gpu.bar.foreground
                fontFamily: gpu.bar.fontFamily
                horizontalPadding: Style.spacing.sm
                verticalPadding: Style.spacing.controlPaddingY
                bordered: true
                enabled: !gpu.busy && gpu.mode !== ""
                active: gpu.mode === modelData
                onClicked: gpu.setMode(modelData)
            }
        }
    }
    Text {
        visible: gpu.error !== ""
        text: gpu.error
        textFormat: Text.PlainText
        color: gpu.bar.urgent
        font.family: gpu.bar.fontFamily
        font.pixelSize: Style.font.caption
    }
}
