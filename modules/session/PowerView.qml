pragma ComponentBehavior: Bound

import QtQuick
import "Dial.js" as Dial

Item {
    id: root

    signal dismissed
    signal actionRequested(string action)

    required property var colours

    property real reveal: 1
    property real contentReveal: 1
    property real dialReveal: contentReveal
    property real cornerReveal: 1
    property real dialExpansion: 1
    property real handleMorph: Math.max(0, Math.min(1, cornerReveal))
    property font normalPowerFont: Qt.font({ family: "Material Symbols Rounded", pixelSize: 22 })
    property color normalPowerColour: colours.m3error
    property matrix4x4 dialDeformMatrix: Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
    property bool acceptingInput: true
    property bool trackingPointer: acceptingInput
    property bool pointerInitialized: false
    property bool initializingPointer: false
    property int selected: -1
    property real angle: 0
    property bool dragging: false
    property bool clockRunning: true
    property date now: new Date()
    readonly property real unit: Math.min(width / 1920, height / 1200)
    property bool horizontalBar: false
    property bool flipDialX: false
    property bool flipDialY: false
    readonly property real logicalCenterX: flipDialX ? width - centerX : centerX
    readonly property real logicalCenterY: flipDialY ? height - centerY : centerY
    property real railWidth: 58 * unit
    property point dialOrigin: Qt.point(28 * unit, height - 32 * unit)
    readonly property real centerX: dialOrigin.x
    readonly property real centerY: dialOrigin.y
    readonly property real handleScale: Math.min(unit, Math.max(1, railWidth - 4) / 54)
    readonly property color accent: selected === 1 ? colours.m3error : colours.m3primary
    readonly property color accentForeground: selected === 1 ? colours.m3onError : colours.m3onPrimary
    property color baseColour: colours.m3surfaceContainerLowest
    property color panelColour: colours.m3surface
    property color panelEdgeColour: colours.m3surfaceContainerHigh
    property color optionColour: colours.m3surfaceContainerHigh
    property real appearanceProgress: 0
    readonly property color outlineColour: colours.m3outlineVariant
    property color glowColor: accent
    property color displayAccent: accent
    property color displayForeground: accentForeground
    readonly property color foreground: colours.m3onSurface
    readonly property var action: selected >= 0 ? Dial.actions[selected] : null
    readonly property string fontFamily: face.name

    function reset(): void {
        selected = -1;
        angle = 0;
        dragging = false;
        pointerInitialized = false;
        now = new Date();
        if (visible)
            forceActiveFocus();
    }

    function initializePointer(x: real, y: real): void {
        initializingPointer = true;
        reset();
        updatePointer(x, y);
        pointerInitialized = true;
        details.show(selected, false);
        initializingPointer = false;
    }

    function updatePointer(x: real, y: real): void {
        const dx = (x - centerX) * (flipDialX ? -1 : 1), dy = (y - centerY) * (flipDialY ? -1 : 1);
        const distance = Math.sqrt(dx * dx + dy * dy) / unit;
        selected = Dial.selectionAt(dx, dy, unit);
        angle = distance < 64 ? 0 : Math.max(0, Math.min(90, Dial.angleAt(dx, dy)));
    }

    function step(direction: int): void {
        selected = selected < 0 ? (direction > 0 ? 0 : Dial.actions.length - 1) : (selected + direction + Dial.actions.length) % Dial.actions.length;
        angle = Dial.actions[selected].angle;
    }

    function activate(): void {
        if (selected >= 0)
            actionRequested(Dial.actions[selected].id);
    }

    focus: visible
    onVisibleChanged: if (visible) forceActiveFocus()
    Component.onCompleted: reset()

    Behavior on glowColor {
        enabled: !root.initializingPointer
        ColorAnimation {
            duration: 180
        }
    }
    Behavior on displayAccent {
        enabled: !root.initializingPointer
        ColorAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
    Behavior on displayForeground {
        enabled: !root.initializingPointer
        ColorAnimation { duration: 200; easing.type: Easing.OutCubic }
    }

    FontLoader {
        id: face
        source: Qt.resolvedUrl("../../assets/google-sans-flex/GoogleSansFlex-VariableFont_GRAD,ROND,opsz,slnt,wdth,wght.ttf")
    }

    Timer {
        interval: 1000
        running: root.visible && root.clockRunning
        repeat: true
        onTriggered: root.now = new Date()
    }

    // This disc outlives the panel crossfade. The desktop returns around the
    // shrinking cutout, as in the reference, instead of the whole window fading.
    Rectangle {
        width: 526 * root.unit
        height: width
        x: root.centerX - width / 2
        y: root.centerY - height / 2
        radius: width / 2
        color: root.baseColour
        antialiasing: true
        scale: root.cornerReveal
        transformOrigin: Item.Center
    }

    Item {
        id: surface
        objectName: "powerMenuSurface"
        anchors.fill: parent
        opacity: root.reveal
        // Only allocate the fullscreen compositing layer while fading. Once
        // open, action animations can render directly without this extra pass.
        layer.enabled: root.reveal > 0 && root.reveal < 1

        Rectangle {
            anchors.fill: parent
            color: root.baseColour
            opacity: 1 - root.appearanceProgress
        }

        PowerBackdrop {
            anchors.fill: parent
            unit: root.unit
            centerX: root.centerX
            centerY: root.centerY
            railWidth: root.railWidth
            horizontalBar: root.horizontalBar
            topBar: root.flipDialY
            cornerReveal: root.cornerReveal
            panelColour: root.panelColour
            panelEdgeColour: root.panelEdgeColour
            outlineColour: root.outlineColour
            glowColour: root.glowColor
        }

        // A fixed reference-sized canvas keeps the proportions on other monitors.
        Item {
            width: root.width / root.unit
            height: root.height / root.unit
            scale: root.unit
            transformOrigin: Item.TopLeft

            Item {
                id: clock
                objectName: "powerMenuClock"
                x: parent.width / 2 - width / 2
                y: parent.height * 0.1083
                width: timeRow.implicitWidth
                height: 220
                opacity: root.contentReveal

                Row {
                    id: timeRow
                    spacing: 8
                    Text {
                        renderType: Text.CurveRendering
                        text: Qt.formatDateTime(root.now, "hh ap").split(" ")[0]
                        color: root.foreground
                        font.family: root.fontFamily
                        font.pixelSize: 190
                        font.variableAxes: ({
                                "wght": 950,
                                "wdth": 137,
                                "ROND": 0
                            })
                    }
                    Text {
                        renderType: Text.CurveRendering
                        y: -20
                        text: ":"
                        color: root.colours.m3primary
                        font.family: root.fontFamily
                        font.pixelSize: 190
                        font.variableAxes: ({
                                "wght": 900,
                                "wdth": 125,
                                "ROND": 0
                            })
                    }
                    Text {
                        renderType: Text.CurveRendering
                        text: Qt.formatDateTime(root.now, "mm")
                        color: root.foreground
                        font.family: root.fontFamily
                        font.pixelSize: 190
                        font.variableAxes: ({
                                "wght": 950,
                                "wdth": 137,
                                "ROND": 0
                            })
                    }
                    Text {
                        renderType: Text.CurveRendering
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 32
                        text: Qt.formatDateTime(root.now, "ap")
                        color: root.colours.m3primary
                        font.family: root.fontFamily
                        font.pixelSize: 48
                        font.variableAxes: ({
                                "wght": 800,
                                "wdth": 125,
                                "ROND": 0
                            })
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.32
                opacity: root.contentReveal
                Text {
                    renderType: Text.CurveRendering
                    text: Qt.formatDateTime(root.now, "dddd")
                    color: root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: 34
                    font.variableAxes: ({
                            "wght": 800,
                            "ROND": 0
                        })
                }
                Text {
                    renderType: Text.CurveRendering
                    text: " · " + Qt.formatDateTime(root.now, "MMMM d")
                    color: root.colours.m3onSurfaceVariant
                    font.family: root.fontFamily
                    font.pixelSize: 34
                }
            }

            ActionDetails {
                id: details
                objectName: "powerMenuDetails"
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.401
                width: 620
                height: implicitHeight
                opacity: root.contentReveal
                colours: root.colours
                fontFamily: root.fontFamily
                selected: root.selected
                immediate: root.initializingPointer || !root.visible
                dragging: root.dragging
            }

        }
    }

    // Only this local viewport uses the tray-popout slide and deformation.
    // The clock and fullscreen surface above have no spatial transform.
    Item {
        id: dialViewport
        objectName: "powerMenuDialPopout"
        readonly property real fullWidth: root.logicalCenterX + 450 * root.unit
        // Expanded labels extend past the old 390px top edge, especially the
        // almost-vertical Logout pill. Match the horizontal radial allowance.
        readonly property real fullY: Math.max(0, root.logicalCenterY - 450 * root.unit)
        readonly property real fullHeight: root.height - fullY
        x: root.flipDialX ? root.width : 0
        y: root.flipDialY ? height : root.height - height
        transform: Scale { xScale: root.flipDialX ? -1 : 1; yScale: root.flipDialY ? -1 : 1 }
        width: fullWidth * root.dialExpansion
        height: fullHeight * root.dialExpansion
        clip: true
        opacity: root.dialReveal

        Item {
            objectName: "powerMenuDialSlide"
            x: -(dialViewport.fullWidth + 5 * root.unit) * (1 - root.dialExpansion)
            y: 5 * root.unit * (1 - root.dialExpansion)
            width: dialViewport.fullWidth
            height: dialViewport.fullHeight
            transform: Matrix4x4 { matrix: root.dialDeformMatrix }

            PowerDial {
                colours: root.colours
                renderScale: root.unit
                width: parent.width / root.unit
                height: parent.height / root.unit
                scale: root.unit
                transformOrigin: Item.TopLeft
                centerX: root.logicalCenterX / root.unit
                centerY: (root.logicalCenterY - dialViewport.fullY) / root.unit
                flipTextX: root.flipDialX
                flipTextY: root.flipDialY
                selected: root.selected
                angle: root.angle
                accent: root.displayAccent
                accentForeground: root.displayForeground
                optionColour: root.optionColour
                immediate: root.initializingPointer
                fontFamily: root.fontFamily
                reveal: root.dialReveal
            }
        }
    }

    AnimatedImage {
        objectName: "powerMenuMascot"
        x: root.flipDialX ? root.centerX - 84 * root.unit : root.centerX + 20 * root.unit
        y: root.flipDialY ? root.centerY + 20 * root.unit : root.centerY - 84 * root.unit
        width: 64 * root.unit
        height: 64 * root.unit
        source: Qt.resolvedUrl("../../assets/kurukuru.gif")
        asynchronous: true
        fillMode: AnimatedImage.PreserveAspectFit
        smooth: true
        opacity: root.dialReveal * root.handleMorph
        visible: opacity > 0
        playing: visible
    }

    // The handle is anchored to the real taskbar button, outside the dial's
    // sliding, clipping and deformation hierarchy.
    Item {
        objectName: "powerMenuPowerAnchor"
        x: root.centerX - 27 * root.handleScale
        y: root.centerY - 27 * root.handleScale
        width: 54
        height: 54
        scale: root.handleScale
        transformOrigin: Item.TopLeft
        // Remain present for the entire handoff, including the normal endpoint.
        // The original bar glyph is restored when this view is unloaded.
        opacity: 1

        PowerFlower {
            objectName: "powerMenuPowerFlower"
            anchors.fill: parent
            scale: 0.5 + root.handleMorph * 0.5
            opacity: root.handleMorph
            transformOrigin: Item.Center
            colour: root.displayAccent
        }

        Text {
            id: normalGlyph
            objectName: "powerMenuNormalPowerGlyph"
            anchors.centerIn: parent
            text: "power_settings_new"
            font: root.normalPowerFont
            color: root.normalPowerColour
            renderType: Text.NativeRendering
            scale: 1 / root.handleScale
            transformOrigin: Item.Center
            opacity: 1 - root.handleMorph
        }

        TextMetrics {
            id: glyphMetrics
            font: materialGlyph.font
            text: materialGlyph.text
        }

        Text {
            id: materialGlyph
            objectName: "powerMenuMaterialPowerGlyph"
            // restart_alt's font bounds include extra space below the arrow.
            readonly property real opticalYOffset: root.action?.id === "reboot" ? font.pixelSize * 2.5 / 29 : 0
            // Center the visible ink, rather than the font's line box/baseline.
            x: (parent.width - glyphMetrics.tightBoundingRect.width) / 2 - glyphMetrics.tightBoundingRect.x
            y: (parent.height - glyphMetrics.tightBoundingRect.height) / 2 - glyphMetrics.tightBoundingRect.y - baselineOffset + opticalYOffset
            text: root.action ? root.action.icon : "power_settings_new"
            color: root.displayForeground
            font.family: "Material Symbols Rounded"
            font.pixelSize: 29
            // Scale cached outlines around their optical center, rather than
            // reshaping a different font size on every frame of the morph.
            transform: Scale {
                origin.x: glyphMetrics.tightBoundingRect.x + glyphMetrics.tightBoundingRect.width / 2
                origin.y: materialGlyph.baselineOffset + glyphMetrics.tightBoundingRect.y + glyphMetrics.tightBoundingRect.height / 2 - materialGlyph.opticalYOffset
                xScale: 0.7 + root.handleMorph * 0.3
                yScale: xScale
            }
            renderType: Text.CurveRendering
            opacity: root.handleMorph
        }
    }

    MouseArea {
        id: pointer
        property bool entering: false
        anchors.fill: parent
        enabled: root.trackingPointer
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true
        preventStealing: true
        cursorShape: root.dragging || root.selected >= 0 || Math.hypot(mouseX - root.centerX, mouseY - root.centerY) < 64 * root.unit ? Qt.PointingHandCursor : Qt.ArrowCursor

        onEntered: {
            // Qt can deliver a cached hover position as the surface appears.
            // Keep the seeded cursor until the next actual motion event.
            entering = true;
            Qt.callLater(() => entering = false);
            if (root.acceptingInput || !root.pointerInitialized)
                root.updatePointer(mouseX, mouseY);
        }
        onExited: {
            if (root.acceptingInput && !root.dragging) {
                root.selected = -1;
                root.angle = 0;
            }
        }

        onPressed: mouse => {
            if (!root.acceptingInput)
                return;
            if (mouse.button === Qt.RightButton) {
                root.dragging = false;
                root.dismissed();
                return;
            }
            const dx = mouse.x - root.centerX, dy = mouse.y - root.centerY;
            root.updatePointer(mouse.x, mouse.y);
            root.dragging = root.selected >= 0 || Math.hypot(dx, dy) < 64 * root.unit;
            if (!root.dragging)
                root.dismissed();
        }
        onPositionChanged: mouse => {
            if (!entering)
                root.updatePointer(mouse.x, mouse.y);
        }
        onReleased: mouse => {
            if (!root.acceptingInput) {
                root.dragging = false;
                return;
            }
            if (!root.dragging)
                return;
            root.updatePointer(mouse.x, mouse.y);
            root.dragging = false;
            root.activate();
        }
        onCanceled: {
            root.dragging = false;
            if (root.acceptingInput)
                root.selected = -1;
        }
        onWheel: wheel => wheel.accepted = true
    }

    Keys.onEscapePressed: {
        root.dragging = false;
        root.dismissed();
    }
    Keys.onReturnPressed: if (root.acceptingInput)
        root.activate()
    Keys.onEnterPressed: if (root.acceptingInput)
        root.activate()
    Keys.onPressed: event => {
        if ([Qt.Key_Right, Qt.Key_Down, Qt.Key_Tab, Qt.Key_J, Qt.Key_L].includes(event.key)) {
            root.step(1);
            event.accepted = true;
        } else if ([Qt.Key_Left, Qt.Key_Up, Qt.Key_Backtab, Qt.Key_K, Qt.Key_H].includes(event.key)) {
            root.step(-1);
            event.accepted = true;
        }
    }
}
