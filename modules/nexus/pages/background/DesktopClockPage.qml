pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components.controls
import qs.modules.nexus.common

PageBase {
    id: root

    readonly property var clock: Config.background.desktopClock

    readonly property list<string> positionValues: ["top-left", "top-center", "top-right", "middle-left", "middle-center", "middle-right", "bottom-left", "bottom-center", "bottom-right"]
    readonly property list<MenuItem> positionItems: [
        MenuItem { text: Tr.tr("Top left"); value: "top-left" },
        MenuItem { text: Tr.tr("Top center"); value: "top-center" },
        MenuItem { text: Tr.tr("Top right"); value: "top-right" },
        MenuItem { text: Tr.tr("Middle left"); value: "middle-left" },
        MenuItem { text: Tr.tr("Middle center"); value: "middle-center" },
        MenuItem { text: Tr.tr("Middle right"); value: "middle-right" },
        MenuItem { text: Tr.tr("Bottom left"); value: "bottom-left" },
        MenuItem { text: Tr.tr("Bottom center"); value: "bottom-center" },
        MenuItem { text: Tr.tr("Bottom right"); value: "bottom-right" }
    ]

    readonly property list<MenuItem> styleItems: [
        MenuItem { text: Tr.tr("Classic"); value: "classic" },
        MenuItem { text: Tr.tr("Cookie"); value: "cookie" },
        MenuItem { text: Tr.tr("Pixel"); value: "pixel" },
        MenuItem { text: Tr.tr("Stacked"); value: "stacked" },
        MenuItem { text: Tr.tr("Smooth"); value: "smooth" }
    ]

    readonly property list<MenuItem> surfaceItems: [
        MenuItem { text: Tr.tr("Glass"); value: "glass" },
        MenuItem { text: Tr.tr("Blur"); value: "blur" },
        MenuItem { text: Tr.tr("Frosted"); value: "frosted" },
        MenuItem { text: Tr.tr("Material"); value: "material" }
    ]

    readonly property list<MenuItem> cookieShapeItems: [
        MenuItem { text: Tr.tr("Cookie (9-sided)"); value: "Cookie9Sided" },
        MenuItem { text: Tr.tr("Cookie (12-sided)"); value: "Cookie12Sided" },
        MenuItem { text: Tr.tr("Cookie (7-sided)"); value: "Cookie7Sided" },
        MenuItem { text: Tr.tr("Cookie (6-sided)"); value: "Cookie6Sided" },
        MenuItem { text: Tr.tr("Cookie (4-sided)"); value: "Cookie4Sided" },
        MenuItem { text: Tr.tr("Puffy"); value: "Puffy" },
        MenuItem { text: Tr.tr("Sunny"); value: "Sunny" },
        MenuItem { text: Tr.tr("Very sunny"); value: "VerySunny" },
        MenuItem { text: Tr.tr("Soft burst"); value: "SoftBurst" },
        MenuItem { text: Tr.tr("Circle"); value: "Circle" },
        MenuItem { text: Tr.tr("Pill"); value: "Pill" },
        MenuItem { text: Tr.tr("Gem"); value: "Gem" },
        MenuItem { text: Tr.tr("Heart"); value: "Heart" },
        MenuItem { text: Tr.tr("Flower"); value: "Flower" }
    ]

    readonly property list<MenuItem> hourHandItems: [
        MenuItem { text: Tr.tr("Classic"); value: "classic" },
        MenuItem { text: Tr.tr("Fill"); value: "fill" },
        MenuItem { text: Tr.tr("Hollow"); value: "hollow" },
        MenuItem { text: Tr.tr("Hidden"); value: "hide" }
    ]

    readonly property list<MenuItem> minuteHandItems: [
        MenuItem { text: Tr.tr("Classic"); value: "classic" },
        MenuItem { text: Tr.tr("Thin"); value: "thin" },
        MenuItem { text: Tr.tr("Medium"); value: "medium" },
        MenuItem { text: Tr.tr("Bold"); value: "bold" },
        MenuItem { text: Tr.tr("Hidden"); value: "hide" }
    ]

    readonly property list<MenuItem> secondHandItems: [
        MenuItem { text: Tr.tr("Line"); value: "line" },
        MenuItem { text: Tr.tr("Dot"); value: "dot" },
        MenuItem { text: Tr.tr("Line + dot"); value: "both" },
        MenuItem { text: Tr.tr("Hidden"); value: "hide" }
    ]

    readonly property list<MenuItem> dialItems: [
        MenuItem { text: Tr.tr("Full ticks"); value: "full" },
        MenuItem { text: Tr.tr("Dots"); value: "dots" },
        MenuItem { text: Tr.tr("Numbers"); value: "numbers" },
        MenuItem { text: Tr.tr("None"); value: "none" }
    ]

    readonly property list<MenuItem> dateItems: [
        MenuItem { text: Tr.tr("Bubble"); value: "bubble" },
        MenuItem { text: Tr.tr("Filled pill"); value: "rect" },
        MenuItem { text: Tr.tr("Outlined pill"); value: "border" },
        MenuItem { text: Tr.tr("Hidden"); value: "hide" }
    ]

    function setClockOption(key: string, value: var): void {
        const next = Object.assign({}, root.clock.options || {});
        next[key] = value;
        GlobalConfig.background.desktopClock.options = next;
    }

    title: Tr.tr("Desktop clock")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            text: Tr.trCtx("Enabled", "toggle label")
            checked: root.clock.enabled
            onToggled: GlobalConfig.background.desktopClock.enabled = checked
        }

        SelectRow {
            label: Tr.tr("Style")
            menuItems: root.styleItems
            active: root.styleItems.find(i => i.value === (root.clock.style || "classic")) ?? root.styleItems[0]
            onSelected: item => GlobalConfig.background.desktopClock.style = item.value
        }

        SelectRow {
            label: Tr.tr("Surface")
            menuItems: root.surfaceItems
            active: root.surfaceItems.find(i => i.value === (root.clock.surfaceStyle || "glass")) ?? root.surfaceItems[0]
            onSelected: item => GlobalConfig.background.desktopClock.surfaceStyle = item.value
        }

        SelectRow {
            label: Tr.tr("Position")
            menuItems: root.positionItems
            active: root.positionItems.find(i => i.value === root.clock.position) ?? root.positionItems[8]
            onSelected: item => GlobalConfig.background.desktopClock.position = item.value
        }

        StepperRow {
            label: Tr.tr("Scale")
            value: root.clock.scale
            from: 0.5
            to: 3
            stepSize: 0.1
            onMoved: v => GlobalConfig.background.desktopClock.scale = v
        }

        ToggleRow {
            last: true
            text: Tr.tr("Invert colours")
            checked: root.clock.invertColors
            onToggled: GlobalConfig.background.desktopClock.invertColors = checked
        }

        SectionHeader {
            visible: (root.clock.style || "classic") === "cookie"
            text: Tr.tr("Cookie")
        }

        SelectRow {
            visible: (root.clock.style || "classic") === "cookie"
            label: Tr.tr("Shape")
            menuItems: root.cookieShapeItems
            active: root.cookieShapeItems.find(i => i.value === String(root.clock.options?.shape ?? "Cookie9Sided")) ?? root.cookieShapeItems[0]
            onSelected: item => root.setClockOption("shape", item.value)
        }

        ToggleRow {
            visible: (root.clock.style || "classic") === "cookie"
            text: Tr.tr("Constantly rotate")
            subtext: Tr.tr("Slowly spin the cookie. The hands still sweep on their own.")
            checked: Boolean(root.clock.options?.constantlyRotate ?? false)
            onToggled: root.setClockOption("constantlyRotate", checked)
        }

        SelectRow {
            visible: (root.clock.style || "classic") === "cookie"
            label: Tr.tr("Dial")
            menuItems: root.dialItems
            active: root.dialItems.find(i => i.value === String(root.clock.options?.dialNumberStyle ?? "full")) ?? root.dialItems[0]
            onSelected: item => root.setClockOption("dialNumberStyle", item.value)
        }

        SelectRow {
            visible: (root.clock.style || "classic") === "cookie"
            label: Tr.tr("Hour hand")
            menuItems: root.hourHandItems
            active: root.hourHandItems.find(i => i.value === String(root.clock.options?.hourHandStyle ?? "classic")) ?? root.hourHandItems[0]
            onSelected: item => root.setClockOption("hourHandStyle", item.value)
        }

        SelectRow {
            visible: (root.clock.style || "classic") === "cookie"
            label: Tr.tr("Minute hand")
            menuItems: root.minuteHandItems
            active: root.minuteHandItems.find(i => i.value === String(root.clock.options?.minuteHandStyle ?? "classic")) ?? root.minuteHandItems[0]
            onSelected: item => root.setClockOption("minuteHandStyle", item.value)
        }

        SelectRow {
            visible: (root.clock.style || "classic") === "cookie"
            label: Tr.tr("Second hand")
            menuItems: root.secondHandItems
            active: root.secondHandItems.find(i => i.value === String(root.clock.options?.secondHandStyle ?? "line")) ?? root.secondHandItems[0]
            onSelected: item => root.setClockOption("secondHandStyle", item.value)
        }

        SelectRow {
            visible: (root.clock.style || "classic") === "cookie"
            label: Tr.tr("Date")
            menuItems: root.dateItems
            active: root.dateItems.find(i => i.value === String(root.clock.options?.dateStyle ?? "bubble")) ?? root.dateItems[0]
            onSelected: item => root.setClockOption("dateStyle", item.value)
        }

        SectionHeader {
            text: Tr.tr("Background")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Show background")
            checked: root.clock.background.enabled
            onToggled: GlobalConfig.background.desktopClock.background.enabled = checked
        }

        ToggleRow {
            text: Tr.tr("Blur")
            checked: root.clock.background.blur
            onToggled: GlobalConfig.background.desktopClock.background.blur = checked
        }

        StepperRow {
            last: true
            label: Tr.tr("Opacity")
            value: root.clock.background.opacity
            from: 0
            to: 1
            stepSize: 0.1
            onMoved: v => GlobalConfig.background.desktopClock.background.opacity = v
        }

        SectionHeader {
            text: Tr.tr("Shadow")
        }

        ToggleRow {
            first: true
            last: true
            text: Tr.tr("Show shadow")
            checked: root.clock.shadow.enabled
            onToggled: GlobalConfig.background.desktopClock.shadow.enabled = checked
        }
    }
}
