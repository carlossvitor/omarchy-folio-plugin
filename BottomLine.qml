pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "platform"

Surface {
    id: line
    layer: "bar"
    required property var notifications
    readonly property real u: Theme.unit(screen)
    readonly property bool quiet: notifications?.doNotDisturb === true

    function toggleQuiet(): void {
        notifications?.setDoNotDisturb(!quiet);
    }

    anchors { left: true; right: true; bottom: true }
    implicitHeight: Math.ceil(60 * u)
    exclusiveZone: height
    color: "transparent"
    mask: Region { item: quietControl.visible ? quietControl : null }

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
        color: Theme.bg
    }

    Plate { around: where }
    Plate { around: quietControl }

    Row {
        id: where
        x: 36 * line.u
        anchors.verticalCenter: parent.verticalCenter
        spacing: 38 * line.u
        Small {
            useFolioLabelSize: true
            screen: line.screen
            lit: false
            text: Theme.who.place || Theme.who.city || ""
            visible: text.length > 0
        }
        Small {
            useFolioLabelSize: true
            screen: line.screen
            lit: false
            text: Qt.locale("C").toString(clock.date, "ddd d MMM")
        }
        Small {
            useFolioLabelSize: true
            screen: line.screen
            text: Qt.formatDateTime(clock.date, "HH:mm:ss")
        }
    }

    Row {
        id: quietControl
        visible: !!line.notifications
        anchors {
            right: parent.right
            rightMargin: 36 * line.u
            verticalCenter: parent.verticalCenter
        }
        spacing: 12 * line.u
        Small {
            useFolioLabelSize: true
            screen: line.screen
            lit: line.quiet
            text: "quiet"
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 40 * line.u
            height: 20 * line.u
            radius: height / 2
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
        anchors.fill: quietControl
        enabled: quietControl.visible
        cursorShape: Qt.PointingHandCursor
        onClicked: line.toggleQuiet()
    }
}
