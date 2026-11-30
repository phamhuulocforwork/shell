import QtQuick
import qs.components

// Keep the drawer's layout contract; the session UI now has its own overlay.
Item {
    required property ScreenState screenState
    required property bool sidebarVisible
    readonly property real nonAnimWidth: 0
    readonly property real offsetScale: 1
    implicitWidth: 0
    implicitHeight: 0
    visible: false
}
