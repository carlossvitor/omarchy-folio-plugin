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
    property string notice: ""
    readonly property string moduleName: "carlos.folio-history"

    function open(): void {
        entries = [];
        notice = "";
        opened = true;
    }

    function close(): void {
        opened = false;
    }

    function replay(key: string): void {
        if (replayRequest.running || !/^[A-Za-z0-9_-]{1,120}$/.test(key))
            return;
        notice = "";
        replayRequest.command = ["omarchy-shell", "notifications", "showHistoryEntry", key];
        replayRequest.running = true;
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

    Process {
        id: replayRequest
        stdout: StdioCollector { id: replayReply }
        onExited: code => {
            if (!history.opened)
                return;
            const result = replayReply.text.trim();
            if (code === 0 && result === "ok")
                history.close();
            else if (code === 0 && result === "none")
                history.notice = "Essa notificação já saiu do histórico.";
            else if (code === 0 && result === "full")
                history.notice = "Aguarde fechar uma notificação na tela.";
            else
                history.notice = "Não foi possível reabrir a notificação.";
        }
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

                Text {
                    width: parent.width
                    color: Theme.dim
                    font.family: Theme.mono
                    text: history.notice
                    wrapMode: Text.Wrap
                    visible: text.length > 0
                }

                Repeater {
                    model: history.entries
                    Item {
                        id: message
                        required property var modelData
                        width: messages.width
                        height: details.implicitHeight + 8
                        Rectangle {
                            anchors.fill: parent
                            radius: 4
                            color: clickArea.containsMouse ? Theme.faint : "transparent"
                        }

                        Row {
                            id: details
                            anchors.fill: parent
                            anchors.margins: 4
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
                                width: Math.max(0, details.width - timestamp.width - details.spacing)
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
                        MouseArea {
                            id: clickArea
                            anchors.fill: parent
                            enabled: typeof message.modelData.key === "string"
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: history.replay(message.modelData.key)
                        }
                    }
                }
            }
        }
    }
}
