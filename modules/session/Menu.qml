pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services
import qs.modules.bar.components as BarComponents

Item {
    id: root

    required property ScreenState screenState
    required property ShellScreen screen
    required property var bar
    Config.screen: screen.name
    Tokens.screen: screen.name
    readonly property bool opened: screenState.session && Config.session.enabled
    property bool prepared: false
    property bool presenting: false
    property bool cursorReady: false
    property point openingPointer: Qt.point(0, 0)
    property int openGeneration: 0
    property int queryGeneration: -1
    readonly property real reveal: motion.panelReveal
    readonly property alias popoutPanel: popoutPanel
    property matrix4x4 deformMatrix: Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
    property string pendingAction: ""
    readonly property var barContent: bar?.barContent ?? null
    readonly property Item logoSource: barContent ? CUtils.findChild(barContent, "taskbarLogo") : null
    readonly property Item titleSource: barContent ? CUtils.findChild(barContent, "taskbarActiveWindow") : null
    readonly property Item powerSource: barContent ? CUtils.findChild(barContent, "taskbarPowerButton") : null
    readonly property Item powerGlyph: powerSource?.glyph ?? null
    readonly property string actionTitle: (view.item as PowerView)?.action?.title ?? "Power menu"
    readonly property string actionIcon: (view.item as PowerView)?.action?.icon ?? "power_settings_new"
    readonly property color actionColour: (view.item as PowerView)?.accent ?? Colours.palette.m3primary
    readonly property bool horizontalBar: false
    readonly property bool flipDialX: false
    readonly property bool flipDialY: false
    // This shell's bar is a left vertical column and has no Config.bar.position.
    readonly property bool useLiveBar: barContent !== null
    readonly property real railWidth: useLiveBar ? Math.max(bar?.width ?? 0, bar?.contentWidth ?? 56) : 56
    readonly property var menuBar: useLiveBar ? barContent : ({
        isHorizontal: false, width: railWidth, height: height, spacing: Tokens.spacing.medium,
        vPadding: 0, children: [],
        sections: [{ y: 0, height: 100 }, {}, { y: height - 100, height: 100 }]
    })
    property int geometryRevision: 0
    readonly property rect logoGeometry: sourceGeometry(logoSource, Qt.rect(0, Tokens.padding.large, railWidth, 0))
    readonly property rect titleGeometry: sourceGeometry(titleSource, Qt.rect(0, height / 2, railWidth, 0))
    readonly property rect powerGeometry: sourceGeometry(powerSource, Qt.rect(0, height - 32 * Math.min(width / 1920, height / 1200), railWidth, 0))
    readonly property point powerOrigin: Qt.point(powerGeometry.x + powerGeometry.width / 2, powerGeometry.y + powerGeometry.height / 2)

    function sourceGeometry(source: Item, fallback: rect): rect {
        // mapToItem does not notify when an ancestor layout moves. Sample after
        // the bar has laid out, rather than caching its startup coordinates.
        const revision = geometryRevision;
        if (!source || !useLiveBar)
            return fallback;
        const position = source.mapToItem(root, 0, 0);
        return Qt.rect(position.x, position.y, source.width, source.height);
    }

    function refreshGeometry(): void {
        geometryRevision++;
        if (opened && cursorReady && !prepared)
            Qt.callLater(preparePointer);
    }

    function requestCursor(): void {
        if (!opened || cursorQuery.running)
            return;
        queryGeneration = openGeneration;
        cursorQuery.running = true;
    }

    function preparePointer(): void {
        if (!opened || prepared || !cursorReady)
            return;
        const content = view.item as PowerView;
        if (!content || content.width <= 0 || content.height <= 0)
            return;
        refreshGeometry();
        content.initializePointer(openingPointer.x, openingPointer.y);
        prepared = true;
        presenting = true;
    }
    onWidthChanged: Qt.callLater(refreshGeometry)
    onHeightChanged: Qt.callLater(refreshGeometry)
    onBarContentChanged: Qt.callLater(refreshGeometry)

    Connections {
        target: root.bar
        function onWidthChanged(): void { Qt.callLater(root.refreshGeometry); }
        function onHeightChanged(): void { Qt.callLater(root.refreshGeometry); }
    }

    function dismiss(): void {
        screenState.session = false;
    }

    function activate(action: string): void {
        if (!opened || !prepared || motion.animating || pendingAction !== "")
            return;
        pendingAction = action;
        dismiss();
    }

    visible: motion.active

    // The menu renders an exact copy of the normal glyph during the morph.
    // Hide its underlying twin until the handoff is complete to avoid doubling.
    Binding {
        target: root.powerGlyph
        property: "opacity"
        value: 0
        when: root.visible && root.powerGlyph !== null
        restoreMode: Binding.RestoreBindingOrValue
    }

    MenuMotion {
        id: motion
        opened: root.presenting
        onClosed: {
            if (root.pendingAction !== "")
                executeAfterClose.restart();
        }
    }

    onOpenedChanged: {
        openGeneration++;
        prepared = false;
        cursorReady = false;
        if (!opened)
            presenting = false;
        if (opened) {
            refreshGeometry();
            Qt.callLater(refreshGeometry);
            screenState.launcher = false;
            screenState.sidebar = false;
            screenState.dashboard = false;
            executeAfterClose.stop();
            pendingAction = "";
            requestCursor();
        }
    }

    // Prime the angle before starting the reveal. Ignore stale replies when
    // close/reopen overlaps a cursor lookup; query the latest position again.
    Process {
        id: cursorQuery
        command: ["hyprctl", "cursorpos", "-j"]
        stdout: StdioCollector { id: cursorOutput }
        onExited: code => {
            if (!root.opened)
                return;
            if (root.queryGeneration !== root.openGeneration) {
                Qt.callLater(root.requestCursor);
                return;
            }
            try {
                const position = JSON.parse(cursorOutput.text);
                if (code !== 0 || !Number.isFinite(position.x) || !Number.isFinite(position.y))
                    throw new Error("Invalid cursor position");
                root.openingPointer = Qt.point(position.x - root.screen.x, position.y - root.screen.y);
            } catch (error) {
                const area = ShellState.componentsFor(root.screen)?.interactionWrapper;
                root.openingPointer = area ? area.mapToItem(root, area.mouseX, area.mouseY) : root.powerOrigin;
                console.warn("Power menu: cursor lookup failed; using the last pointer position.");
            }
            root.cursorReady = true;
            root.preparePointer();
        }
    }

    Item {
        id: popoutPanel
        readonly property real unit: Math.min(root.width / 1920, root.height / 1200)
        readonly property real radius: 450 * unit
        x: root.horizontalBar ? root.powerOrigin.x - width : root.railWidth
        y: root.horizontalBar ? root.powerOrigin.y : root.height - height
        width: (root.horizontalBar ? radius : Math.max(0, root.powerOrigin.x + radius - x)) * motion.expansion
        height: (root.horizontalBar ? radius : root.height - Math.max(0, root.powerOrigin.y - radius)) * motion.expansion
        visible: root.visible && width > 0
    }

    Loader {
        id: view
        anchors.fill: parent
        // Prepare the view off the opening path and retain its font/shape
        // objects between uses. Its hidden timers and GIF remain stopped.
        active: true
        asynchronous: true
        onLoaded: Qt.callLater(root.preparePointer)
        sourceComponent: PowerView {
            colours: Colours.palette
            baseColour: typeof Colours.surface === "function" ? Colours.surface(Colours.palette.m3surfaceContainerLowest) : Colours.palette.m3surfaceContainerLowest
            panelColour: typeof Colours.surface === "function" ? Colours.surface(Colours.palette.m3surface) : Colours.palette.m3surface
            panelEdgeColour: typeof Colours.surface === "function" ? Colours.surface(Colours.palette.m3surfaceContainerHigh) : Colours.palette.m3surfaceContainerHigh
            optionColour: typeof Colours.surface === "function" ? Colours.surface(Colours.palette.m3surfaceContainerHigh) : Colours.palette.m3surfaceContainerHigh
            appearanceProgress: typeof Appearance === "undefined" ? 0 : Appearance.progress
            railWidth: root.railWidth
            horizontalBar: root.horizontalBar
            flipDialX: root.flipDialX
            flipDialY: root.flipDialY
            dialOrigin: root.powerOrigin
            dialExpansion: motion.expansion
            dialDeformMatrix: root.deformMatrix
            handleMorph: motion.expansion
            normalPowerFont: root.powerGlyph?.font ?? Tokens.font.icon.small
            normalPowerColour: root.powerGlyph?.color ?? Colours.palette.m3error
            reveal: root.reveal
            contentReveal: motion.contentReveal
            dialReveal: motion.dialReveal
            cornerReveal: motion.cornerReveal
            acceptingInput: root.opened && root.prepared && motion.expansion === 1 && !motion.animating
            trackingPointer: root.opened
            onDismissed: root.dismiss()
            onActionRequested: action => root.activate(action)
        }
    }

    // Reuse the real bar components at the real bar's coordinates and scale.
    // They crossfade over their existing counterparts without moving.
    BarComponents.OsIcon {
        enabled: false
        opacity: motion.panelReveal
        x: root.logoGeometry.x + (root.logoGeometry.width - width) / 2
        y: root.logoGeometry.y
        width: root.useLiveBar ? (root.logoSource?.width ?? implicitWidth) : implicitWidth
        height: root.useLiveBar ? (root.logoSource?.height ?? implicitHeight) : implicitHeight
    }

    Loader {
        active: true
        asynchronous: true
        opacity: motion.panelReveal
        sourceComponent: BarComponents.ActiveWindow {
            enabled: false
            bar: root.menuBar
            monitor: Brightness.getMonitorForScreen(root.screen)
            titleOverride: root.actionTitle
            iconOverride: root.actionIcon
            colour: root.actionColour
            x: root.titleGeometry.x + root.titleGeometry.width / 2 - implicitWidth / 2
            y: root.titleGeometry.y + root.titleGeometry.height / 2 - implicitHeight / 2
        }
    }

    Timer {
        id: executeAfterClose
        interval: 16
        onTriggered: {
            const action = root.pendingAction;
            root.pendingAction = "";
            if (Quickshell.env("CAELESTIA_POWER_DRY_RUN") === "1") {
                console.info("Power menu dry run:", action);
                return;
            }
            switch (action) {
            case "logout": {
                const command = Config.session.commands.logout;
                if (command.length > 0 && !SessionManager.exec(command))
                    Quickshell.execDetached(command);
                break;
            }
            case "shutdown": SessionManager.poweroff(); break;
            case "hibernate": SessionManager.hibernate(); break;
            case "reboot": SessionManager.reboot(); break;
            }
        }
    }
}
