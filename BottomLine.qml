pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.Ui as OmarchyUi
import qs.Commons as OmarchyCommons
import "platform"

Surface {
    id: line
    layer: "bar"
    required property var hostBar
    required property var notifications
    readonly property real u: Theme.unit(screen)
    readonly property bool quiet: notifications?.doNotDisturb === true
    readonly property color footerBackground: "#000000"
    readonly property list<QtObject> panelWords: [weatherWord, dateWord, timeWord]
    readonly property var indicatorItem: indicatorWidget.item
    property var indicatorTipTarget: null
    property string indicatorTip: ""
    property real indicatorTipX: 0

    function showIndicatorTip(target, label) {
        indicatorTipTarget = target;
        indicatorTip = label;
        indicatorTipX = target.mapToItem(null, target.width / 2, 0).x;
    }

    function hideIndicatorTip(target) {
        if (indicatorTipTarget === target) {
            indicatorTipTarget = null;
            indicatorTip = "";
        }
    }

    function panelFor(pluginId) {
        const word = panelWords.find(word => word.panelId === pluginId && word.visible);
        return word ? word.nativePanel : null;
    }

    anchors { left: true; right: true; bottom: true }
    implicitHeight: Math.ceil(60 * u)
    exclusiveZone: height
    color: "transparent"
    mask: Region {
        Region { item: weatherWord.visible && weatherWord.link ? weatherWord : null }
        Region { item: dateWord.link ? dateWord : null }
        Region { item: timeWord.link ? timeWord : null }
        Region { item: indicatorZone }
        Region { item: historyWord.visible ? historyWord : null }
        Region { item: quietControl.visible ? quietControl : null }
    }

    OmarchyUi.PluginBarApi {
        id: panelBar
        pluginId: "carlos.folio-original"
        moduleName: "carlos.folio-original"
        shell: line.hostBar.shell
        position: "bottom"
        foreground: Theme.fg
        barForeground: Theme.fg
        background: line.footerBackground
        urgent: Theme.signal
        fontFamily: Theme.mono
        barSize: Math.round(line.height)
        activePopout: line.hostBar.activePanel
        clickTargets: [...line.panelWords, historyWord, quietControl]
        _requestPopout: panel => line.hostBar.setActivePanel(panel)
        _releasePopout: panel => {
            if (line.hostBar.activePanel === panel)
                line.hostBar.activePanel = null;
        }
        _targetBelongsToWindow: (target, window) => target.QsWindow.window === window
        _run: command => Quickshell.execDetached(["sh", "-c", command])
    }

    OmarchyUi.PluginBarApi {
        id: indicatorBar
        pluginId: "carlos.folio-original"
        moduleName: "omarchy.indicators"
        shell: line.hostBar.shell
        position: "bottom"
        foreground: Theme.fg
        barForeground: Theme.fg
        background: line.footerBackground
        urgent: Theme.signal
        fontFamily: OmarchyCommons.Style.font.family
        barSize: Math.round(line.height)
        _showTooltip: (target, label) => line.showIndicatorTip(target, label)
        _hideTooltip: target => line.hideIndicatorTip(target)
        _moduleWidgets: id => id === "omarchy.indicators" ? line.hostBar.indicatorWidgets() : []
        _run: command => Quickshell.execDetached(["sh", "-c", command])
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    component Plate: Rectangle {
        required property Item around
        visible: around.visible
        x: around.x - 14 * line.u
        y: around.y - 10 * line.u
        width: around.width + 28 * line.u
        height: around.height + 20 * line.u
        color: line.footerBackground
    }

    component FooterWord: NativePanelWord {
        required property string nativeName
        anchors.verticalCenter: parent.verticalCenter
        bar: panelBar
        registry: line.hostBar.barWidgetRegistry
        screen: line.screen
        useFolioLabelSize: true
        link: !!nativePanel
        panelSource: "file://" + (line.hostBar.omarchyPath || "/usr/share/omarchy")
            + "/shell/plugins/panels/" + nativeName + "/Panel.qml"
        panelSettings: {
            const layout = line.hostBar.barConfig?.layout ?? {};
            for (const section of Object.values(layout)) {
                const entry = Array.isArray(section) ? section.find(candidate => candidate?.id === panelId) : null;
                if (entry)
                    return entry;
            }
            return {};
        }
    }

    Plate { around: where }
    Plate { around: notificationControls }

    Row {
        id: where
        x: 36 * line.u
        anchors.verticalCenter: parent.verticalCenter
        spacing: 38 * line.u
        FooterWord {
            id: weatherWord
            panelId: "omarchy.weather"
            nativeName: "weather"
            lit: false
            text: Theme.who.place || Theme.who.city || ""
            visible: text.length > 0
        }
        FooterWord {
            id: dateWord
            panelId: "omarchy.clock"
            nativeName: "clock"
            lit: false
            text: Qt.locale("C").toString(clock.date, "ddd d MMM")
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12 * line.u
            FooterWord {
                id: timeWord
                panelId: "omarchy.elsewhen"
                nativeName: "elsewhen"
                text: Qt.formatDateTime(clock.date, "HH:mm:ss")
            }
            Item {
                id: indicatorZone
                anchors.verticalCenter: parent.verticalCenter
                width: 4 * OmarchyCommons.Style.bar.statusSlot
                height: line.height
                HoverHandler {
                    onHoveredChanged: {
                        if (indicatorWidget.item)
                            indicatorWidget.item.setIndicatorAreaHovered(hovered);
                    }
                }
                Loader {
                    id: indicatorWidget
                    anchors.verticalCenter: parent.verticalCenter
                    Component.onCompleted: {
                        setSource("file://" + (line.hostBar.omarchyPath || "/usr/share/omarchy")
                            + "/shell/plugins/bar/widgets/Indicators.qml", {
                            bar: indicatorBar,
                            moduleName: "omarchy.indicators",
                            fixedEdge: "start",
                            settings: {
                            items: ["ScreenRecording", "Reminder", "NightLight", "StayAwake"],
                            alwaysShow: false
                            }
                        });
                    }
                }
            }
        }
    }

    Row {
        id: notificationControls
        visible: !!line.notifications
        anchors {
            right: parent.right
            rightMargin: 36 * line.u
            verticalCenter: parent.verticalCenter
        }
        spacing: 38 * line.u
        Small {
            id: historyWord
            anchors.verticalCenter: parent.verticalCenter
            useFolioLabelSize: true
            screen: line.screen
            text: "missed"
            link: true
            lit: history.opened
            onPressed: event => triggerPress(event.button)
            function triggerPress(button) {
                if (button === Qt.LeftButton)
                    history.opened ? history.close() : history.open();
            }
        }
        Item {
            id: quietControl
            anchors.verticalCenter: parent.verticalCenter
            width: quietLabel.implicitWidth
            height: quietLabel.implicitHeight
            function triggerPress(button) {
                if (button === Qt.LeftButton)
                    line.notifications?.setDoNotDisturb(!line.quiet);
            }
            Row {
                id: quietLabel
                spacing: 12 * line.u
                Small {
                    anchors.verticalCenter: parent.verticalCenter
                    useFolioLabelSize: true
                    screen: line.screen
                    lit: line.quiet
                    text: "quiet"
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40 * line.u
                    height: 20 * line.u
                    radius: width / 2
                    color: "transparent"
                    border { width: 1; color: Theme.fg }
                    Rectangle {
                        x: line.quiet ? parent.width - width - 4 * line.u : 4 * line.u
                        anchors.verticalCenter: parent.verticalCenter
                        width: 12 * line.u
                        height: width
                        radius: width / 2
                        color: line.quiet ? Theme.signal : Theme.fg
                        Behavior on x { NumberAnimation { duration: 140 } }
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: event => quietControl.triggerPress(event.button)
            }
        }
    }

    NotificationHistory {
        id: history
        anchorItem: historyWord
        bar: panelBar
    }

    PopupWindow {
        id: indicatorTooltip
        anchor.window: line
        anchor.rect.x: Math.round(Math.max(8, Math.min(line.width - implicitWidth - 8, line.indicatorTipX - implicitWidth / 2)))
        anchor.rect.y: -implicitHeight - 6 * line.u
        implicitWidth: Math.ceil(indicatorTooltipLabel.implicitWidth + 28 * line.u)
        implicitHeight: Math.ceil(indicatorTooltipLabel.implicitHeight + 18 * line.u)
        visible: line.indicatorTip.length > 0
        color: line.footerBackground
        Rectangle {
            anchors.fill: parent
            color: line.footerBackground
            border { width: 1; color: Theme.faint }
        }
        Small {
            id: indicatorTooltipLabel
            anchors.centerIn: parent
            screen: line.screen
            text: line.indicatorTip
        }
    }

}
