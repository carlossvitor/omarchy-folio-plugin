pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Networking
import qs.Ui as OmarchyUi
import qs.Commons as OmarchyCommons
import "RailLogic.js" as RailLogic
import "Logic.js" as Logic
import "platform"

Surface {
    id: line
    layer: "bar"
    required property var hostBar
    readonly property list<QtObject> panelWords: [volumeWord, netWord, batteryWord]
    readonly property real u: Theme.unit(screen)
    readonly property string here: Desktop.showing[screen.name] ?? ""
    readonly property var desks: RailLogic.workspaceNames(Desktop.workspaces, screen.name, Desktop.occupied)
    readonly property var player: Media.player
    readonly property var wifiDevices: Networking.devices.values
    readonly property var wifiDevice: wifiDevices.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property bool wifiConnected: wifiDevices.some(device => device.connected)
    readonly property var indicatorItem: indicatorWidget.item
    property var indicatorTipTarget: null
    property string tip: ""
    property real tipX: 0
    // Where a camera housing cuts into the top of the screen, if it does. Nothing
    // is put under it: the line keeps to the corners and leaves the middle empty.
    readonly property bool notched: notchRight > notchLeft
    // The room right of the housing, or the whole line where there is none.
    readonly property real room: (notched ? width - notchRight : width) - 2 * 36 * u

    function panelFor(pluginId) {
        const word = panelWords.find(word => word.visible && (word.panelId === pluginId || word.alternatePanelId === pluginId));
        return word ? word.panelFor(pluginId) : null;
    }

    OmarchyUi.PluginBarApi {
        id: panelBar
        pluginId: "carlos.folio-original"
        moduleName: "carlos.folio-original"
        shell: line.hostBar.shell
        foreground: Theme.fg
        barForeground: Theme.fg
        background: Theme.bg
        urgent: Theme.signal
        fontFamily: Theme.mono
        barSize: Math.round(line.height)
        activePopout: line.hostBar.activePanel
        clickTargets: line.panelWords
        _targetBelongsToWindow: (target, window) => target.QsWindow.window === window
        _requestPopout: panel => line.hostBar.setActivePanel(panel)
        _releasePopout: panel => {
            if (line.hostBar.activePanel === panel)
                line.hostBar.activePanel = null;
        }
        _run: command => Quickshell.execDetached(["sh", "-c", command])
    }

    OmarchyUi.PluginBarApi {
        id: indicatorBar
        pluginId: "carlos.folio-original"
        moduleName: "omarchy.indicators"
        shell: line.hostBar.shell
        foreground: Theme.fg
        barForeground: Theme.fg
        background: Theme.bg
        urgent: Theme.signal
        fontFamily: OmarchyCommons.Style.font.family
        barSize: Math.round(line.height)
        _showTooltip: (target, label) => {
            line.indicatorTipTarget = target;
            line.tip = label;
            line.tipX = target.mapToItem(null, target.width / 2, 0).x;
        }
        _hideTooltip: target => {
            if (line.indicatorTipTarget === target) {
                line.indicatorTipTarget = null;
                line.tip = "";
            }
        }
        _moduleWidgets: id => id === "omarchy.indicators" ? line.hostBar.indicatorWidgets() : []
        _run: command => Quickshell.execDetached(["sh", "-c", command])
    }

    function say(word, text: string): void {
        tip = word.hovered ? text : "";
        if (word.hovered)
            tipX = word.mapToItem(null, word.width / 2, 0).x;
    }
    anchors {
        left: true
        right: true
        top: true
    }
    implicitHeight: 60 * u
    exclusiveZone: height
    color: "transparent"
    onDesksChanged: Desktop.noteWaiting(Desktop.workspaces.filter(w => w.urgent).map(w => w.name))


    Row {
        id: deskRow
        // Abas de workspace à esquerda.
        x: 36 * line.u
        anchors.verticalCenter: parent.verticalCenter
        spacing: 38 * line.u
        Repeater {
            id: deskItems
            model: line.desks
            Item {
                id: desk
                required property string modelData
                readonly property bool current: modelData === line.here
                readonly property var entry: Desktop.workspaces.find(w => w.name === modelData)
                width: label.width
                height: label.height
                Row {
                    id: label
                    spacing: 6 * line.u
                    Text {
                        text: desk.modelData
                        color: name.color
                        font {
                            family: Theme.mono
                            pixelSize: Math.round(11 * Theme.folioLabelScale(line.screen))
                        }
                    }
                    Small {
                        useFolioLabelSize: true
                        id: name
                        screen: line.screen
                        lit: desk.current || !!desk.entry?.urgent
                        text: Logic.deskName(Desktop.windows, desk.modelData)
                    }
                    Rectangle {
                        visible: !!desk.entry?.urgent
                        anchors.verticalCenter: parent.verticalCenter
                        width: 8 * line.u
                        height: width
                        radius: width / 2
                        color: Theme.signal
                        SequentialAnimation on opacity {
                            running: !!desk.entry?.urgent
                            loops: Animation.Infinite
                            NumberAnimation {
                                to: 0.25
                                duration: 900
                                easing.type: Easing.InOutSine
                            }
                            NumberAnimation {
                                to: 1
                                duration: 900
                                easing.type: Easing.InOutSine
                            }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -10 * line.u
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Desktop.goTo(desk.modelData)
                }
            }
        }
    }

    Rectangle {
        readonly property Item under: {
            line.desks;
            return deskItems.count > 0 ? deskItems.itemAt(line.desks.indexOf(line.here)) : null;
        }
        visible: under !== null
        x: deskRow.x + (under ? under.x : 0)
        y: deskRow.y + deskRow.height + 3 * line.u
        width: under ? under.width : 0
        height: 1
        color: Theme.fg
        Behavior on x {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
    }

    Row {
        id: status
        anchors {
            right: parent.right
            rightMargin: 36 * line.u
            verticalCenter: parent.verticalCenter
        }
        spacing: 26 * line.u
        Row {
            id: songGroup
            visible: line.player !== null
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10 * line.u
            Small {
                useFolioLabelSize: true
                id: playWord
                anchors.verticalCenter: parent.verticalCenter
                screen: line.screen
                lit: false
                text: line.player?.isPlaying ? "playing" : "paused"
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 10 * line.u
                height: width
                radius: width / 2
                color: line.player?.isPlaying ? Theme.fg : "transparent"
                border {
                    width: 1
                    color: Theme.fg
                }
            }
            Small {
                useFolioLabelSize: true
                anchors.baseline: playWord.baseline
                screen: line.screen
                link: true
                // Gives way first when the line is short of room.
                width: Math.max(0, Math.min(implicitWidth, 300 * line.u, line.room - rest.width - status.spacing - playWord.width - 40 * line.u
                    - (line.player?.isPlaying ? indicatorZone.width + songGroup.spacing : 0)))
                elide: Text.ElideRight
                text: line.player?.trackTitle || line.player?.identity || ""
                onPressed: event => {
                    if (event.button === Qt.RightButton)
                        line.player.next();
                    else if (event.button === Qt.MiddleButton)
                        line.player.previous();
                    else
                        line.player.togglePlaying();
                }
            }
            Item {
                id: musicIndicatorSlot
                visible: line.player?.isPlaying ?? false
                anchors.verticalCenter: parent.verticalCenter
                width: visible ? indicatorZone.width : 0
                height: line.height
            }
        }
        // Everything but the song, which is the part that can shrink.
        Row {
            id: rest
            anchors.verticalCenter: parent.verticalCenter
            spacing: status.spacing
            Row {
                id: trayGroup
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6 * line.u
                Item {
                    id: trayIndicatorSlot
                    visible: !(line.player?.isPlaying ?? false)
                    anchors.verticalCenter: parent.verticalCenter
                    width: visible ? indicatorZone.width : 0
                    height: line.height
                    Item {
                        id: indicatorZone
                        parent: line.player?.isPlaying ? musicIndicatorSlot : trayIndicatorSlot
                        anchors.centerIn: parent
                        width: Math.max(22 * line.u, indicatorWidget.implicitWidth)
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
                Tray {
                    anchors.verticalCenter: parent.verticalCenter
                    screen: line.screen
                    onTipped: (text, x) => {
                        line.tip = text;
                        line.tipX = x;
                    }
                }
            }
            Small {
                useFolioLabelSize: true
                id: vpnWord
                visible: Machine.vpn !== null
                anchors.verticalCenter: parent.verticalCenter
                screen: line.screen
                link: true
                text: "vpn"
                onHoveredChanged: line.say(vpnWord, Machine.vpn?.detail ?? "")
                onPressed: Machine.open("vpn")
            }
            NativePanelWord {
                id: volumeWord
                panelId: "omarchy.audio"
                bar: panelBar
                registry: line.hostBar.barWidgetRegistry
                useFolioLabelSize: true
                anchors.verticalCenter: parent.verticalCenter
                screen: line.screen
                lit: !Sound.muted
                text: Sound.available ? (Sound.muted ? "muted" : "vol " + Math.round(Sound.volume * 100)) : "vol —"
                secondaryAction: () => {
                    if (Sound.available)
                        Sound.setMuted(!Sound.muted);
                }
                property real turned: 0
                onWheeled: event => {
                    if (!Sound.available)
                        return;
                    turned += event.angleDelta.y;
                    const notches = turned > 0 ? Math.floor(turned / 120) : Math.ceil(turned / 120);
                    if (notches === 0)
                        return;
                    turned -= notches * 120;
                    Sound.setVolume(Math.max(0, Math.min(Sound.loudest, Math.round(Sound.volume * 100 + notches * 2) / 100)));
                }
            }
            NativePanelWord {
                useFolioLabelSize: true
                id: netWord
                panelId: "omarchy.network"
                alternatePanelId: "omarchy.bluetooth"
                bar: panelBar
                registry: line.hostBar.barWidgetRegistry
                visible: true
                anchors.verticalCenter: parent.verticalCenter
                screen: line.screen
                lit: line.wifiConnected
                color: lit ? Theme.fg : Theme.dim
                text: "WI-FI"
                onHoveredChanged: line.say(netWord, line.wifiConnected ? "Rede conectada" : "Sem conexão")
            }
            NativePanelWord {
                useFolioLabelSize: true
                id: batteryWord
                panelId: "omarchy.power"
                alternatePanelId: "omarchy.monitor"
                alternatePanelSource: "file://" + Theme.configHome
                    + "/omarchy/plugins/carlos.folio-original/screen/Panel.qml"
                bar: panelBar
                registry: line.hostBar.barWidgetRegistry
                visible: Machine.battery !== null
                anchors.verticalCenter: parent.verticalCenter
                screen: line.screen
                // Dim while plugged in, lit while it is the battery being spent.
                lit: Machine.battery?.spending ?? false
                color: Machine.battery?.low ? Theme.signal : (lit ? Theme.fg : Theme.dim)
                text: Machine.battery ? "bat " + Machine.battery.percent + (Machine.battery.charging ? "+" : "") : ""
                onHoveredChanged: line.say(batteryWord, Machine.battery ? "Battery " + Machine.battery.percent + " · " + Machine.battery.detail : "")
            }
        }
    }
    PopupWindow {
        anchor.window: line
        anchor.rect.x: Math.round(Math.max(8, Math.min(line.width - implicitWidth - 8, line.tipX - implicitWidth / 2)))
        anchor.rect.y: line.height
        implicitWidth: Math.ceil(name.implicitWidth + 28 * line.u)
        implicitHeight: Math.ceil(name.implicitHeight + 18 * line.u)
        visible: line.tip.length > 0 && ShellState.menuItem === null
        color: Theme.bg
        Rectangle {
            anchors.fill: parent
            color: Theme.bg
            border {
                width: 1
                color: Theme.faint
            }
        }
        Small {
            useFolioLabelSize: true
            id: name
            anchors.centerIn: parent
            screen: line.screen
            text: line.tip
        }
    }
}
