pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Ui as OmarchyUi

Item {
    id: history
    required property Item anchorItem
    required property QtObject bar
    property bool opened: false
    property var entries: []
    readonly property string moduleName: "carlos.folio-history"

    function open(): void {
        entries = [];
        opened = true;
    }

    function close(): void {
        opened = false;
    }

    function readEntries(raw): void {
        try {
            const records = JSON.parse(raw);
            // Match the notification service's 24-hour retention.
            const cutoff = Date.now() / 1000 - 24 * 60 * 60;
            entries = Array.isArray(records) ? records.filter(entry =>
                typeof entry?.closed_ts === "number" && entry.closed_ts > cutoff).slice(0, 10) : [];
        } catch (error) {
            entries = [];
        }
    }

    FileView {
        path: history.opened ? Quickshell.env("HOME") + "/.local/state/omarchy/notifications/history.json" : ""
        watchChanges: history.opened
        printErrors: false
        onFileChanged: reload()
        onLoaded: history.readEntries(text())
        onLoadFailed: history.entries = []
    }

    OmarchyUi.KeyboardPanel {
        id: popup
        anchorItem: history.anchorItem
        owner: history
        bar: history.bar
        open: history.opened
        focusTarget: loadedContent
        contentWidth: fittedContentWidth(540)
        contentHeight: fittedContentHeight(loadedContentHeight, 460)
        content: Flickable {
            implicitHeight: messages.implicitHeight
            contentHeight: messages.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Keys.onEscapePressed: history.close()

            Column {
                id: messages
                width: parent.width
                spacing: 8

                Text {
                    width: parent.width
                    color: Theme.dim
                    font.family: Theme.mono
                    text: "Nenhuma notificação recente"
                    visible: history.entries.length === 0
                }

                Repeater {
                    model: history.entries
                    Row {
                        id: message
                        required property var modelData
                        width: messages.width
                        spacing: 10

                        Text {
                            id: timestamp
                            width: 46
                            color: Theme.dim
                            font.family: Theme.mono
                            text: message.modelData.ts > 0
                                ? Qt.formatDateTime(new Date(message.modelData.ts * 1000), "HH:mm") : ""
                        }
                        Text {
                            width: Math.max(0, message.width - timestamp.width - message.spacing)
                            color: message.modelData.urgency === 2 ? Theme.signal : Theme.fg
                            font.family: Theme.mono
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            text: (message.modelData.app || "Notificação") + ": " + (message.modelData.summary || "")
                                + (message.modelData.body ? "\n" + message.modelData.body : "")
                        }
                    }
                }
            }
        }
    }
}
