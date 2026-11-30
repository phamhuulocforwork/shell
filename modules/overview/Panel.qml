import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import Caelestia.Config
import qs.components
import qs.services

// Workspace overview: live window previews (Screencopy), drag between workspaces.
// Toggle: CustomShortcut "overview" / qs ipc call overview toggle (Alt+Tab)
PanelWindow {
    id: root

    visible: ShellState.overviewOpen && onFocusedMonitor

    onVisibleChanged: {
        if (visible) {
            HyprData.refresh()
            selWs = focusedWs
        }
    }

    required property var modelData
    screen: modelData

    readonly property bool onFocusedMonitor: {
        const f = HyprData.monitors.find(m => m.focused)
        const myName = root.screen?.name ?? ""
        return f ? f.name === myName : (Quickshell.screens[0]?.name ?? "") === myName
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "qs-overview"

    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    color: "transparent"

    readonly property int rows: 2
    readonly property int cols: 5
    readonly property real pScale: 0.16
    readonly property real cellSpacing: 6

    readonly property var mon: {
        const name = root.screen?.name ?? ""
        return HyprData.monitors.find(m => m.name === name) ?? HyprData.monitors[0] ?? null
    }
    readonly property var reserved: mon?.reserved ?? [0, 36, 0, 0]
    readonly property real monW: mon?.width ?? 1920
    readonly property real monH: mon?.height ?? 1080
    readonly property real monX: mon?.x ?? 0
    readonly property real monY: mon?.y ?? 0
    readonly property real cellW: (monW - reserved[0] - reserved[2]) * pScale
    readonly property real cellH: (monH - reserved[1] - reserved[3]) * pScale

    readonly property int focusedWs: Math.max(1, Math.min(rows * cols, Hyprland.focusedWorkspace?.id ?? 1))

    property int selWs: 1

    property int dragFromWs: -1
    property int dragTargetWs: -1

    function wsRow(ws) { return Math.floor((ws - 1) / cols) }
    function wsCol(ws) { return (ws - 1) % cols }

    function moveSel(dx, dy) {
        const n = rows * cols
        if (dx !== 0)
            selWs = ((selWs - 1 + dx + n) % n) + 1
        if (dy !== 0) {
            const r = (wsRow(selWs) + dy + rows) % rows
            selWs = r * cols + wsCol(selWs) + 1
        }
    }

    function go(ws) {
        ShellState.overviewOpen = false
        Hypr.focusWorkspace(ws)
    }

    Rectangle {
        anchors.fill: parent
        color: "#47000000"
        MouseArea { anchors.fill: parent; onClicked: ShellState.overviewOpen = false }
    }

    Rectangle {
        id: board

        anchors.centerIn: parent
        width: root.cols * root.cellW + (root.cols - 1) * root.cellSpacing + 20
        height: root.rows * root.cellH + (root.rows - 1) * root.cellSpacing + 20
        radius: Tokens.rounding.large
        color: Qt.rgba(Colours.palette.m3surface.r, Colours.palette.m3surface.g, Colours.palette.m3surface.b, 0.22)
        border.color: Colours.palette.m3outlineVariant
        border.width: 1

        MouseArea { anchors.fill: parent }

        Item {
            id: grid

            anchors.centerIn: parent
            width: root.cols * root.cellW + (root.cols - 1) * root.cellSpacing
            height: root.rows * root.cellH + (root.rows - 1) * root.cellSpacing

            Repeater {
                model: root.rows * root.cols

                delegate: Rectangle {
                    id: cell

                    required property int index
                    readonly property int wsId: index + 1
                    property bool dropHover: false

                    x: root.wsCol(wsId) * (root.cellW + root.cellSpacing)
                    y: root.wsRow(wsId) * (root.cellH + root.cellSpacing)
                    width: root.cellW
                    height: root.cellH
                    radius: Tokens.rounding.medium
                    color: dropHover ? Qt.rgba(Colours.palette.m3outline.r, Colours.palette.m3outline.g, Colours.palette.m3outline.b, 0.45)
                                     : Qt.rgba(Colours.palette.m3surfaceContainerLow.r, Colours.palette.m3surfaceContainerLow.g, Colours.palette.m3surfaceContainerLow.b, 0.12)
                    border.color: dropHover ? Colours.palette.m3primary : Colours.palette.m3outlineVariant
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {
                        anchors.centerIn: parent
                        text: cell.wsId
                        font: Tokens.font.body.builders.large.size(Math.round(root.cellH * 0.55)).weight(Font.Bold).build()
                        color: Qt.rgba(Colours.palette.m3onSurface.r, Colours.palette.m3onSurface.g, Colours.palette.m3onSurface.b, 0.10)
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: { if (root.dragTargetWs === -1) root.go(cell.wsId) }
                    }

                    DropArea {
                        anchors.fill: parent
                        onEntered: {
                            root.dragTargetWs = cell.wsId
                            if (root.dragFromWs !== cell.wsId)
                                cell.dropHover = true
                        }
                        onExited: {
                            cell.dropHover = false
                            if (root.dragTargetWs === cell.wsId)
                                root.dragTargetWs = -1
                        }
                        onDropped: cell.dropHover = false
                    }
                }
            }

            Rectangle {
                x: root.wsCol(root.selWs) * (root.cellW + root.cellSpacing)
                y: root.wsRow(root.selWs) * (root.cellH + root.cellSpacing)
                z: 40
                width: root.cellW
                height: root.cellH
                radius: Tokens.rounding.medium
                color: Qt.rgba(Colours.palette.m3primary.r, Colours.palette.m3primary.g, Colours.palette.m3primary.b, 0.14)
                border.color: Qt.rgba(Colours.palette.m3primary.r, Colours.palette.m3primary.g, Colours.palette.m3primary.b, 0.6)
                border.width: 1
                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }
                Behavior on y { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }
            }

            Rectangle {
                x: root.wsCol(root.focusedWs) * (root.cellW + root.cellSpacing)
                y: root.wsRow(root.focusedWs) * (root.cellH + root.cellSpacing)
                z: 50
                width: root.cellW
                height: root.cellH
                radius: Tokens.rounding.medium
                color: "transparent"
                border.color: Colours.palette.m3primary
                border.width: 2
                Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }
                Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }
            }

            Repeater {
                model: ToplevelManager.toplevels

                delegate: Item {
                    id: win

                    required property var modelData

                    readonly property string address: {
                        const a = "" + (modelData.HyprlandToplevel?.address ?? "")
                        if (a === "")
                            return ""
                        return a.startsWith("0x") ? a : "0x" + a
                    }
                    readonly property var wd: {
                        if (address !== "" && HyprData.windowByAddress[address])
                            return HyprData.windowByAddress[address]
                        const list = HyprData.windowList
                        return list.find(w => w.class === modelData.appId && w.title === modelData.title)
                            ?? list.find(w => w.class === modelData.appId)
                    }
                    readonly property int wsId: wd?.workspace?.id ?? -1
                    visible: wd !== undefined && wsId >= 1 && wsId <= root.rows * root.cols

                    readonly property var winMon: HyprData.monitors.find(m => m.id === (wd?.monitor ?? -1)) ?? root.mon
                    readonly property var winReserved: winMon?.reserved ?? [0, 0, 0, 0]

                    readonly property real cellX: root.wsCol(Math.max(1, wsId)) * (root.cellW + root.cellSpacing)
                    readonly property real cellY: root.wsRow(Math.max(1, wsId)) * (root.cellH + root.cellSpacing)
                    readonly property real targetX: cellX + Math.max(0, Math.min(
                        ((wd?.at[0] ?? 0) - (winMon?.x ?? 0) - winReserved[0]) * root.pScale,
                        root.cellW - width))
                    readonly property real targetY: cellY + Math.max(0, Math.min(
                        ((wd?.at[1] ?? 0) - (winMon?.y ?? 0) - winReserved[1]) * root.pScale,
                        root.cellH - height))

                    x: targetX
                    y: targetY
                    width: Math.min((wd?.size[0] ?? 100) * root.pScale, root.cellW)
                    height: Math.min((wd?.size[1] ?? 100) * root.pScale, root.cellH)
                    readonly property bool onThisMonitor: (winMon?.id ?? -1) === (root.mon?.id ?? -2)
                    z: Drag.active ? 100 : ((wd?.floating ?? false) ? 3 : 1)
                    opacity: Drag.active ? 0.85 : (onThisMonitor ? 1.0 : 0.55)

                    function resetPosition() {
                        x = Qt.binding(() => win.targetX)
                        y = Qt.binding(() => win.targetY)
                    }

                    Drag.hotSpot.x: width / 2
                    Drag.hotSpot.y: height / 2

                    Timer {
                        id: resetTimer
                        interval: 150
                        onTriggered: win.resetPosition()
                    }

                    ScreencopyView {
                        id: preview

                        anchors.fill: parent
                        captureSource: root.visible ? win.modelData : null
                        live: true

                        Rectangle {
                            anchors.fill: parent
                            radius: 3
                            color: dragArea.pressed ? Qt.rgba(Colours.palette.m3primary.r, Colours.palette.m3primary.g, Colours.palette.m3primary.b, 0.25)
                                 : dragArea.containsMouse ? Qt.rgba(1, 1, 1, 0.08)
                                 : "transparent"
                            border.color: win.modelData.activated ? Colours.palette.m3primary : Colours.palette.m3outline
                            border.width: win.modelData.activated ? 2 : 1
                            Behavior on color { ColorAnimation { duration: 100 } }
                        }

                        Image {
                            id: cornerIcon

                            readonly property real sz: Math.max(14, Math.min(win.width, win.height) * 0.22)
                            anchors { top: parent.top; left: parent.left; margins: 3 }
                            width: sz
                            height: sz
                            sourceSize { width: 48; height: 48 }
                            smooth: true
                            source: {
                                const _dep = DesktopEntries.applications.values
                                const e = DesktopEntries.heuristicLookup(win.modelData.appId ?? "")
                                return e ? Quickshell.iconPath(e.icon, "application-x-executable")
                                         : Quickshell.iconPath("application-x-executable", true)
                            }
                            onStatusChanged: { if (status === Image.Error) visible = false }
                        }

                        Image {
                            anchors.centerIn: parent
                            visible: !preview.hasContent
                            width: Math.min(win.width, win.height) * 0.5
                            height: width
                            sourceSize { width: 96; height: 96 }
                            smooth: true
                            source: cornerIcon.source
                        }
                    }

                    MouseArea {
                        id: dragArea

                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        drag.target: win
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor

                        onPressed: mouse => {
                            root.dragFromWs = win.wsId
                            win.Drag.hotSpot.x = mouse.x
                            win.Drag.hotSpot.y = mouse.y
                            win.Drag.source = win
                            win.Drag.active = true
                        }

                        onReleased: {
                            const target = root.dragTargetWs
                            win.Drag.active = false
                            root.dragFromWs = -1
                            root.dragTargetWs = -1

                            if (target !== -1 && target !== win.wsId) {
                                Hypr.moveWindowToWorkspaceSilent(win.address, target)
                            } else if (win.wd?.floating) {
                                const px = (win.x - win.cellX) / root.pScale + (win.winMon?.x ?? 0) + win.winReserved[0]
                                const py = (win.y - win.cellY) / root.pScale + (win.winMon?.y ?? 0) + win.winReserved[1]
                                Hypr.moveWindowToPixels(win.address, Math.round(px), Math.round(py))
                            }
                            resetTimer.restart()
                        }

                        onClicked: mouse => {
                            if (mouse.button === Qt.LeftButton) {
                                ShellState.overviewOpen = false
                                Hypr.focusWindow(win.address)
                            } else if (mouse.button === Qt.MiddleButton) {
                                Hypr.closeWindow(win.address)
                            }
                        }
                    }

                    Rectangle {
                        visible: dragArea.containsMouse && !win.Drag.active
                        anchors { bottom: parent.top; bottomMargin: 4; horizontalCenter: parent.horizontalCenter }
                        width: Math.min(titleTxt.implicitWidth + 16, 280)
                        height: 20
                        radius: 10
                        color: Colours.palette.m3surfaceContainerLowest
                        border.color: Colours.palette.m3outlineVariant
                        border.width: 1
                        z: 200

                        Text {
                            id: titleTxt

                            anchors.centerIn: parent
                            width: Math.min(implicitWidth, 264)
                            text: win.modelData.title
                            elide: Text.ElideRight
                            font: Tokens.font.body.builders.small.size(9).build()
                            color: Colours.palette.m3onSurface
                        }
                    }
                }
            }
        }
    }

    Text {
        anchors { top: board.bottom; topMargin: 14; horizontalCenter: parent.horizontalCenter }
        text: "click → focus   ·   drag → move workspace   ·   middle click → close   ·   1-9,0 → jump   ·   arrows / hjkl → move   ·   Enter → go   ·   Esc close"
        font: Tokens.font.body.builders.small.size(10).build()
        color: Colours.palette.m3onSurfaceVariant
    }

    Item {
        anchors.fill: parent
        focus: root.visible
        Keys.onEscapePressed: ShellState.overviewOpen = false
        Keys.onPressed: function(e) {
            switch (e.key) {
            case Qt.Key_Left:  case Qt.Key_H: root.moveSel(-1, 0); break
            case Qt.Key_Right: case Qt.Key_L: root.moveSel(+1, 0); break
            case Qt.Key_Up:    case Qt.Key_K: root.moveSel(0, -1); break
            case Qt.Key_Down:  case Qt.Key_J: root.moveSel(0, +1); break
            case Qt.Key_Return: case Qt.Key_Enter: case Qt.Key_Space:
                root.go(root.selWs); break
            case Qt.Key_0:
                root.go(10); break
            default:
                if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9)
                    root.go(e.key - Qt.Key_0)
                else
                    return
            }
            e.accepted = true
        }
    }
}