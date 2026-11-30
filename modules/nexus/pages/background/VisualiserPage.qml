pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components.controls
import qs.modules.nexus.common

PageBase {
    id: root

    readonly property var vis: Config.background.visualiser

    readonly property list<MenuItem> styleItems: [
        MenuItem { text: Tr.tr("Aurora waves"); value: "aurora" },
        MenuItem { text: Tr.tr("Bars"); value: "bars" },
        MenuItem { text: Tr.tr("Smooth wave"); value: "wave" },
        MenuItem { text: Tr.tr("Floating dots"); value: "dots" },
        MenuItem { text: Tr.tr("Ambient edge glow"); value: "glow" }
    ]

    readonly property list<MenuItem> positionItems: [
        MenuItem { text: Tr.tr("Bottom"); value: "bottom" },
        MenuItem { text: Tr.tr("Top"); value: "top" },
        MenuItem { text: Tr.tr("Left"); value: "left" },
        MenuItem { text: Tr.tr("Right"); value: "right" },
        MenuItem { text: Tr.tr("Center"); value: "center" }
    ]

    readonly property list<MenuItem> layoutItems: [
        MenuItem { text: Tr.tr("Split"); value: "split" },
        MenuItem { text: Tr.tr("Full width"); value: "full" }
    ]

    title: Tr.tr("Background visualiser")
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
            checked: root.vis.enabled
            onToggled: GlobalConfig.background.visualiser.enabled = checked
        }

        SelectRow {
            label: Tr.tr("Style")
            menuItems: root.styleItems
            active: root.styleItems.find(i => i.value === (root.vis.style || "aurora")) ?? root.styleItems[0]
            onSelected: item => GlobalConfig.background.visualiser.style = item.value
        }

        SelectRow {
            label: Tr.tr("Position")
            menuItems: root.positionItems
            active: root.positionItems.find(i => i.value === (root.vis.position || "bottom")) ?? root.positionItems[0]
            onSelected: item => GlobalConfig.background.visualiser.position = item.value
        }

        SelectRow {
            label: Tr.tr("Layout")
            menuItems: root.layoutItems
            active: root.layoutItems.find(i => i.value === (root.vis.layout || "split")) ?? root.layoutItems[0]
            onSelected: item => GlobalConfig.background.visualiser.layout = item.value
        }

        ToggleRow {
            text: Tr.tr("Auto hide")
            subtext: Tr.tr("Hide while a window is open on the workspace")
            checked: root.vis.autoHide
            onToggled: GlobalConfig.background.visualiser.autoHide = checked
        }

        ToggleRow {
            text: Tr.tr("Blur the wallpaper behind the visualiser")
            checked: root.vis.blur
            onToggled: GlobalConfig.background.visualiser.blur = checked
        }

        ToggleRow {
            text: Tr.tr("Mirror")
            checked: root.vis.mirrored
            onToggled: GlobalConfig.background.visualiser.mirrored = checked
        }

        StepperRow {
            label: Tr.tr("Opacity")
            value: root.vis.opacity
            from: 0.1
            to: 1
            stepSize: 0.05
            onMoved: v => GlobalConfig.background.visualiser.opacity = v
        }

        StepperRow {
            last: true
            label: Tr.tr("Height")
            value: root.vis.heightScale
            from: 0.1
            to: 1
            stepSize: 0.05
            onMoved: v => GlobalConfig.background.visualiser.heightScale = v
        }
    }
}
