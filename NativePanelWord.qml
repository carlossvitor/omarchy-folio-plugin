import QtQuick

Small {
    id: word
    required property string panelId
    required property var bar
    required property var registry
    property var secondaryAction: null
    property url panelSource: ""
    property var panelSettings: ({})
    readonly property var nativePanel: registeredPanel.item ?? unplacedPanel.item
    readonly property var entry: registry?.widgets[panelId] ?? null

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
