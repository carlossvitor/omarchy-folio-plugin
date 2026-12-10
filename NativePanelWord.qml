import QtQuick

Small {
    id: word
    required property string panelId
    required property var bar
    required property var registry
    property var secondaryAction: null
    property var pixelRows: []
    property bool pixelCrossedOut: false
    readonly property int pixelCell: Math.max(1, Math.round(font.pixelSize / 12))
    property url panelSource: ""
    property var panelSettings: ({})
    readonly property var nativePanel: registeredPanel.item ?? unplacedPanel.item
    readonly property var entry: registry?.widgets[panelId] ?? null

    width: pixelRows.length ? pixelRows[0].length * pixelCell : implicitWidth
    height: pixelRows.length ? pixelRows.length * pixelCell : implicitHeight

    Canvas {
        id: pixelGlyph
        anchors.fill: parent
        visible: word.pixelRows.length > 0
        renderTarget: Canvas.Image
        antialiasing: false
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = word.color;
            for (let y = 0; y < word.pixelRows.length; y++) {
                const row = word.pixelRows[y];
                for (let x = 0; x < row.length; x++) {
                    if (row[x] === "#")
                        ctx.fillRect(x * word.pixelCell, y * word.pixelCell, word.pixelCell, word.pixelCell);
                }
            }
            if (word.pixelCrossedOut) {
                ctx.fillStyle = Theme.signal;
                const x = width - 3 * word.pixelCell;
                const y = height - 3 * word.pixelCell;
                for (let i = 0; i < 3; i++) {
                    ctx.fillRect(x + i * word.pixelCell, y + i * word.pixelCell, word.pixelCell, word.pixelCell);
                    ctx.fillRect(x + (2 - i) * word.pixelCell, y + i * word.pixelCell, word.pixelCell, word.pixelCell);
                }
            }
        }
        Connections {
            target: word
            function onColorChanged() { pixelGlyph.requestPaint(); }
            function onPixelRowsChanged() { pixelGlyph.requestPaint(); }
            function onPixelCrossedOutChanged() { pixelGlyph.requestPaint(); }
            function onPixelCellChanged() { pixelGlyph.requestPaint(); }
        }
    }

    link: true
    onPressed: event => triggerPress(event.button)

    function triggerPress(button) {
        if (button === Qt.RightButton && secondaryAction)
            secondaryAction();
        else if (button === Qt.LeftButton && nativePanel)
            nativePanel.toggle();
    }

    // Keep the original Omarchy button as the popup anchor, with the Folio
    // label rendered above it. The popup itself has its own window.
    Loader {
        id: registeredPanel
        anchors.fill: parent
        z: -1
        opacity: 0
        active: word.visible && !String(word.panelSource)
        sourceComponent: word.entry?.component ?? null
        onLoaded: item.bar = word.bar
    }

    Loader {
        id: unplacedPanel
        anchors.fill: parent
        z: -1
        opacity: 0
        active: word.visible && (String(word.panelSource) !== "" || !word.entry?.component)
        // An enabled widget absent from the Omarchy layout has metadata only.
        source: String(word.panelSource) || (word.entry?.metadata?.firstParty && word.entry.metadata.sourceDir
            ? "file://" + word.entry.metadata.sourceDir + "/Panel.qml" : "")
        onLoaded: {
            item.bar = word.bar;
            if (String(word.panelSource)) {
                if ("anchorItem" in item)
                    item.anchorItem = word;
                if ("settings" in item)
                    item.settings = Qt.binding(() => word.panelSettings);
            }
        }
    }
}
