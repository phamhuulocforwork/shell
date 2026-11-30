pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import "Dial.js" as Dial

Item {
    id: root

    property bool flipTextX: false
    property bool flipTextY: false
    property int selected: -1
    property real angle: 0
    property bool immediate: false
    property real displayedAngle: angle

    Behavior on displayedAngle {
        enabled: !root.immediate
        NumberAnimation { duration: 80; easing.type: Easing.OutCubic }
    }
    required property var colours
    property color accent: colours.m3primary
    property color accentForeground: colours.m3onPrimary
    property color optionColour: colours.m3surfaceContainerHigh
    readonly property color primaryColour: colours.m3primary
    readonly property color outlineColour: colours.m3outline
    readonly property color outlineVariantColour: colours.m3outlineVariant
    property string fontFamily: "Google Sans Flex"
    property real reveal: 1
    property real renderScale: 1
    property real centerX: 28
    property real centerY: height - 32

    onPrimaryColourChanged: rings.requestPaint()
    onOutlineColourChanged: rings.requestPaint()
    onOutlineVariantColourChanged: rings.requestPaint()
    onCenterXChanged: rings.requestPaint()
    onCenterYChanged: rings.requestPaint()

    Canvas {
        id: rings
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.translate(root.centerX, root.centerY);
            for (const radius of [188, 225]) {
                ctx.beginPath();
                ctx.arc(0, 0, radius, -Math.PI, Math.PI);
                ctx.strokeStyle = radius === 188 ? Qt.alpha(root.outlineVariantColour, 0.7) : root.outlineVariantColour;
                ctx.lineWidth = radius === 188 ? 1 : 2;
                ctx.stroke();
            }
            for (let angle = 0; angle <= 100; angle += 5) {
                const rad = -angle * Math.PI / 180;
                const major = angle % 45 === 0;
                const medium = angle % 15 === 0;
                ctx.beginPath();
                ctx.moveTo(188 * Math.cos(rad), 188 * Math.sin(rad));
                const inner = 188 - (major ? 20 : medium ? 13 : 7);
                ctx.lineTo(inner * Math.cos(rad), inner * Math.sin(rad));
                ctx.strokeStyle = major ? root.primaryColour : medium ? root.outlineColour : root.outlineVariantColour;
                ctx.lineWidth = major ? 3 : medium ? 2 : 1;
                ctx.stroke();
            }
        }
    }

    Repeater {
        model: Dial.actions

        Item {
            id: option
            required property var modelData
            required property int index
            readonly property bool current: root.selected === index
            readonly property real radians: -modelData.angle * Math.PI / 180
            x: root.centerX
            y: root.centerY
            rotation: -modelData.angle
            opacity: root.reveal

            Rectangle {
                objectName: "powerMenuConnector" + option.index
                x: 225
                y: -height / 2
                width: option.current ? 56 : 49
                height: option.current ? 3 : 2
                radius: height / 2
                antialiasing: true
                color: option.current ? root.accent : root.colours.m3onSurfaceVariant
                Behavior on width { enabled: !root.immediate; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                Behavior on height { enabled: !root.immediate; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                Behavior on color { enabled: !root.immediate; ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
            }

            Rectangle {
                id: pill
                transform: Scale { origin.x: pill.width / 2; origin.y: pill.height / 2; xScale: root.flipTextX ? -1 : 1; yScale: root.flipTextY ? -1 : 1 }
                objectName: "powerMenuDialPill" + option.index
                x: 283
                y: -26
                width: option.current ? label.implicitWidth + 60 : 52
                height: 52
                radius: 17
                antialiasing: true
                color: option.current ? root.accent : root.optionColour
                border.width: 2
                border.pixelAligned: false
                border.color: option.current ? Qt.lighter(root.accent, 1.15) : root.outlineVariantColour

                clip: true
                Behavior on width { enabled: !root.immediate; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                Behavior on color { enabled: !root.immediate; ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Behavior on border.color { enabled: !root.immediate; ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }

                Item {
                    objectName: "powerMenuDialIconSlot" + option.index
                    x: 12
                    width: 28
                    height: 28
                    anchors.verticalCenter: parent.verticalCenter
                    // A directional exit symbol should point right on screen,
                    // even while its containing pill follows the dial's arc.
                    rotation: option.modelData.id === "logout" ? option.modelData.angle : option.current ? 0 : 90
                    Behavior on rotation { enabled: !root.immediate; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

                    TextMetrics {
                        id: iconMetrics
                        font: symbol.font
                        text: symbol.text
                    }

                    Text {
                        id: symbol
                        objectName: "powerMenuDialIcon" + option.index
                        renderType: Text.CurveRendering
                        x: (parent.width - iconMetrics.tightBoundingRect.width) / 2 - iconMetrics.tightBoundingRect.x
                        y: (parent.height - iconMetrics.tightBoundingRect.height) / 2 - iconMetrics.tightBoundingRect.y - baselineOffset
                        text: option.modelData.icon
                        color: option.current ? root.accentForeground : root.colours.m3onSurfaceVariant
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 24
                        font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 24 })
                        // Keep the small, rotated outlines smooth at monitor DPR.
                        layer.enabled: true
                        layer.smooth: true
                        layer.mipmap: true
                        layer.textureSize: Qt.size(Math.ceil(width * 4 * root.renderScale * Screen.devicePixelRatio),
                                                   Math.ceil(height * 4 * root.renderScale * Screen.devicePixelRatio))
                        Behavior on color { enabled: !root.immediate; ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    }
                }

                Text {
                    id: label
                    renderType: Text.CurveRendering
                    x: 46
                    anchors.verticalCenter: parent.verticalCenter
                    text: option.modelData.title
                    color: root.accentForeground
                    font.family: root.fontFamily
                    font.pixelSize: 19
                    opacity: option.current ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { enabled: !root.immediate; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                }
            }
        }
    }

    Rectangle {
        x: root.centerX + 188 * Math.cos(-root.displayedAngle * Math.PI / 180) - 20
        y: root.centerY + 188 * Math.sin(-root.displayedAngle * Math.PI / 180) - 20
        width: 40
        height: 40
        radius: 20
        antialiasing: true
        color: root.primaryColour
        Text {
            id: angleLabel
            renderType: Text.CurveRendering
            anchors.centerIn: parent
            transform: Scale { origin.x: angleLabel.width / 2; origin.y: angleLabel.height / 2; xScale: root.flipTextX ? -1 : 1; yScale: root.flipTextY ? -1 : 1 }
            text: Math.round(root.displayedAngle) + "°"
            color: root.colours.m3onPrimary
            font.family: root.fontFamily
            font.pixelSize: 16
            font.weight: Font.Bold
        }
    }

}
