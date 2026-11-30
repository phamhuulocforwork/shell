pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes

Item {
    id: root

    required property color panelColour
    required property color panelEdgeColour
    required property color outlineColour
    required property color glowColour
    required property real unit
    required property real centerX
    required property real centerY
    required property real railWidth
    property bool horizontalBar: false
    property bool topBar: false
    property real cornerReveal: 1
    readonly property real cornerRadius: 263 * cornerReveal

    // Keep the original silhouette, but update a small vector path rather than
    // rasterizing and uploading a full-screen gradient texture on every frame.
    readonly property string outline: {
        const w = width / unit, h = height / unit;
        const cx = centerX / unit, cy = centerY / unit;
        if (horizontalBar) {
            const top = topBar ? railWidth / unit : 8;
            const bottom = topBar ? h - 8 : h - railWidth / unit;
            return ["M", 32, top, "L", w - 32, top, "Q", w - 8, top, w - 8, top + 24, "L", w - 8, bottom - 24, "Q", w - 8, bottom, w - 32, bottom, "L", 32, bottom, "Q", 8, bottom, 8, bottom - 24, "L", 8, top + 24, "Q", 8, top, 32, top, "Z"].join(" ");
        }
        const left = railWidth / unit, r = cornerRadius;
        const path = ["M", left + 25, 8, "L", w - 36, 8,
                      "Q", w - 10, 8, w - 10, 34, "L", w - 10, h - 34,
                      "Q", w - 10, h - 10, w - 34, h - 10];
        if (r > left - cx) {
            const rounding = Math.min(24, (r - (left - cx)) / 4);
            const end = -Math.acos((left + rounding * 2 / 3 - cx) / r);
            const arcX = cx + r * Math.cos(end), arcY = cy + r * Math.sin(end);
            path.push("L", cx + r + 20, h - 10,
                      "Q", cx + r, h - 10, cx + r, cy,
                      "A", r, r, 0, 0, 0, arcX, arcY,
                      "Q", left, arcY, left, arcY - rounding);
        } else {
            path.push("L", left + 24, h - 10,
                      "Q", left, h - 10, left, h - 34);
        }
        path.push("L", left, 34, "Q", left, 8, left + 25, 8, "Z");
        return path.join(" ");
    }

    Shape {
        width: root.width / root.unit
        height: root.height / root.unit
        scale: root.unit
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: root.width / root.unit * 0.46
                centerY: root.height / root.unit * 0.58
                centerRadius: root.width / root.unit * 0.72
                focalX: centerX
                focalY: centerY
                focalRadius: 100
                GradientStop { position: 0; color: root.panelColour }
                GradientStop { position: 1; color: root.panelEdgeColour }
            }
            PathSvg { path: root.outline }
        }

        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: root.centerX / root.unit
                centerY: root.centerY / root.unit
                centerRadius: 700
                focalX: centerX
                focalY: centerY
                focalRadius: Math.max(0, root.cornerRadius - 33)
                GradientStop { position: 0; color: Qt.alpha(root.glowColour, 0.45) }
                GradientStop { position: 0.15; color: Qt.alpha(root.glowColour, 0.27) }
                GradientStop { position: 0.55; color: Qt.alpha(root.glowColour, 0.12) }
                GradientStop { position: 1; color: "transparent" }
            }
            PathSvg { path: root.outline }
        }

        ShapePath {
            fillColor: "transparent"
            strokeWidth: 2
            strokeColor: Qt.alpha(root.outlineColour, 0.3)
            PathSvg { path: root.outline }
        }
    }
}
