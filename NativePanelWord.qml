import QtQuick

Small {
    id: word
    required property string panelId
    required property var bar
    required property var registry
    property var secondaryAction: null
    property string alternatePanelId: ""
    property url alternatePanelSource: ""
    property url panelSource: ""
    property var panelSettings: ({})
    readonly property var nativePanel: registeredPanel.item ?? unplacedPanel.item
    readonly property var entry: registry?.widgets[panelId] ?? null
    readonly property var alternateEntry: registry?.widgets[alternatePanelId] ?? null
    readonly property var alternatePanel: alternatePanelId ? (registeredAlternate.item ?? unplacedAlternate.item) : null

    link: true
    onPressed: event => triggerPress(event.button)

    function triggerPress(button) {
        if (button === Qt.RightButton && secondaryAction)
            secondaryAction();
        else if (button === Qt.LeftButton && nativePanel) {
            if (alternatePanel)
                (nativePanel.opened ? alternatePanel : nativePanel).open();
            else
                nativePanel.toggle();
        }
    }

    function panelFor(id) {
        if (id === panelId)
            return nativePanel;
        if (id === alternatePanelId)
            return alternatePanel;
        return null;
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

    // The second native panel uses the same bar position and is opened only
    // after another click on this word while its primary panel is open.
    Loader {
        id: registeredAlternate
        anchors.fill: parent
        z: -1
        opacity: 0
        active: word.visible && word.alternatePanelId !== "" && !String(word.alternatePanelSource)
        sourceComponent: word.alternateEntry?.component ?? null
        onLoaded: item.bar = word.bar
    }

    Loader {
        id: unplacedAlternate
        anchors.fill: parent
        z: -1
        opacity: 0
        active: word.visible && word.alternatePanelId !== ""
            && (String(word.alternatePanelSource) !== "" || !word.alternateEntry?.component)
        source: String(word.alternatePanelSource) || (word.alternateEntry?.metadata?.firstParty && word.alternateEntry.metadata.sourceDir
            ? "file://" + word.alternateEntry.metadata.sourceDir + "/Panel.qml" : "")
        onLoaded: {
            item.bar = word.bar;
            if (String(word.alternatePanelSource) && "anchorItem" in item)
                item.anchorItem = word;
        }
    }
}
