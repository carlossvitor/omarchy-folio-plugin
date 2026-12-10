pragma Singleton
import QtQuick

// Omarchy already owns the notification server. Folio's desktop view only
// needs this count; registering a second server would break notifications.
QtObject {
    readonly property int missed: 0
}
