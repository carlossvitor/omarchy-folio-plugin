pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "platform"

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
    property var activePanel: null
    readonly property var notifications: shell?.firstPartyServiceFor?.("omarchy.notifications") ?? null

    function panelFor(pluginId) {
        const ordered = [ ...lines.instances, ...footers.instances ].sort((a, b) =>
            Number(b.screen.name === Desktop.focusedOutput) - Number(a.screen.name === Desktop.focusedOutput));
        for (const line of ordered) {
            const panel = line.panelFor(pluginId);
            if (panel)
                return panel;
        }
        return null;
    }

    function summonBarWidget(pluginId) {
        const panel = panelFor(pluginId);
        if (!panel)
            return false;
        panel.open();
        return true;
    }

    function hideBarWidget(pluginId) {
        if (!activePanel || activePanel.moduleName !== pluginId)
            return false;
        activePanel.close();
        return true;
    }

    function isBarWidgetOpen(pluginId) {
        return !!activePanel && activePanel.moduleName === pluginId && activePanel.opened;
    }

    function indicatorWidgets() {
        const items = [];
        for (const footer of footers.instances) {
            if (footer.indicatorItem)
                items.push(footer.indicatorItem);
        }
        return items;
    }

    function setActivePanel(panel) {
        const previous = activePanel;
        activePanel = panel;
        if (previous && previous !== panel)
            previous.close();
    }

    Variants {
        id: lines
        model: Quickshell.screens
        delegate: TopLine {
            required property var modelData
            screen: modelData
            hostBar: root
        }
    }

    Variants {
        id: footers
        model: Quickshell.screens
        delegate: BottomLine {
            required property var modelData
            screen: modelData
            hostBar: root
            notifications: root.notifications
        }
    }

    TrayMenu {}
}
