#pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components.controls
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Notch")
    isSubPage: true

    readonly property list<string> expandModeValues: ["hover", "click", "none"]
    readonly property list<MenuItem> expandModeItems: [
        MenuItem {
            text: Tr.tr("Hover to expand")
            value: "hover"
        },
        MenuItem {
            text: Tr.tr("Click to expand")
            value: "click"
        },
        MenuItem {
            text: Tr.tr("Disabled")
            value: "none"
        }
    ]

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
            last: true
            text: Tr.trCtx("Enabled", "toggle label")
            subtext: Tr.tr("Show a dynamic notch pill for media and the clock")
            checked: Config.notch.enabled
            onToggled: GlobalConfig.notch.enabled = checked
        }

        SectionHeader {
            text: Tr.tr("Standing notch")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Show on empty workspace")
            subtext: Tr.tr("Keep the notch visible while no tiled windows are open")
            checked: Config.notch.showOnEmptyWorkspace
            onToggled: GlobalConfig.notch.showOnEmptyWorkspace = checked
        }

        ToggleRow {
            text: Tr.tr("Show on workspaces with windows")
            subtext: Tr.tr("Keep the notch visible on workspaces that have windows too")
            checked: Config.notch.showWithWindows
            onToggled: GlobalConfig.notch.showWithWindows = checked
        }

        ToggleRow {
            text: Tr.tr("Always compact")
            subtext: Tr.tr("Always use smaller dimensions even when no windows are open")
            checked: Config.notch.alwaysCompact
            onToggled: GlobalConfig.notch.alwaysCompact = checked
        }

        ToggleRow {
            text: Tr.tr("Compact when windows are open")
            subtext: Tr.tr("Use smaller dimensions when windows are open to preserve screen space")
            checked: Config.notch.compactWithWindows
            enabled: !Config.notch.alwaysCompact
            onToggled: GlobalConfig.notch.compactWithWindows = checked
        }

        ToggleRow {
            text: Tr.tr("Show clock")
            subtext: Tr.tr("Show the time and date in the notch")
            checked: Config.notch.showClock
            onToggled: GlobalConfig.notch.showClock = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Show music")
            subtext: Tr.tr("Show the playing track and album art in the notch")
            checked: Config.notch.showMusic
            onToggled: GlobalConfig.notch.showMusic = checked
        }

        SectionHeader {
            text: Tr.tr("Quick controls")
        }

        SelectRow {
            first: true
            label: Tr.tr("Expand controls")
            subtext: Tr.tr("How quick controls are revealed from the notch")
            menuItems: root.expandModeItems
            active: root.expandModeItems.find(i => i.value === Config.notch.expandMode) ?? root.expandModeItems[0]
            onSelected: item => GlobalConfig.notch.expandMode = item.value
        }

        ToggleRow {
            last: true
            text: Tr.tr("Show media controls")
            subtext: Tr.tr("Show previous, play/pause, and next track buttons when expanded")
            checked: Config.notch.showMediaControls
            enabled: Config.notch.expandMode !== "none"
            onToggled: GlobalConfig.notch.showMediaControls = checked
        }

        SectionHeader {
            text: Tr.tr("Behaviour")
        }

        StepperRow {
            first: true
            last: true
            label: Tr.tr("Show duration")
            subtext: Tr.tr("How long the transient pill stays up after a track change (ms)")
            value: Config.notch.showDuration
            from: 1000
            to: 10000
            stepSize: 500
            onMoved: v => GlobalConfig.notch.showDuration = Math.round(v)
        }

        SectionHeader {
            text: Tr.tr("Content")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Show artist")
            subtext: Tr.tr("Include the artist name alongside the track title")
            checked: Config.notch.showArtist
            onToggled: GlobalConfig.notch.showArtist = checked
        }

        ToggleRow {
            text: Tr.tr("Artist first")
            subtext: Tr.tr("\"Artist - Title\" instead of \"Title - Artist\"")
            checked: Config.notch.artistFirst
            enabled: Config.notch.showArtist
            onToggled: GlobalConfig.notch.artistFirst = checked
        }

        StepperRow {
            last: true
            label: Tr.tr("Max title width")
            subtext: Tr.tr("How wide the title can grow before eliding (px)")
            value: Config.notch.maxTitleWidth
            from: 100
            to: 600
            stepSize: 20
            onMoved: v => GlobalConfig.notch.maxTitleWidth = Math.round(v)
        }
    }
}
