#pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Components
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.components.widgets
import qs.services

Item {
    id: root

    property bool initialized: false
    Component.onCompleted: Qt.callLater(() => root.initialized = true)

    property bool panelActive: true
    property bool cavaWarm: false
    property bool showMedia: true
    property bool showClock: false
    property bool showMediaControls: true
    property bool allowLive: true
    property bool compact: false
    property bool expanded: false

    readonly property bool hasMediaControls: showMedia && showMediaControls
    readonly property bool hasControls: hasMediaControls

    readonly property bool live: allowLive && !GameMode.enabled
    readonly property string trackTitle: Players.recentPlayer?.trackTitle ?? ""
    readonly property string trackArtist: Players.recentPlayer?.trackArtist ?? ""

    property real clockProg: showClock ? 1 : 0
    property real mediaProg: showMedia ? 1 : 0
    property real clockMediaDivProg: showClock && showMedia ? 1 : 0
    property real expandProg: expanded && hasControls ? 1 : 0

    Behavior on clockProg {
        enabled: root.initialized
        Anim { type: Anim.DefaultSpatial }
    }
    Behavior on mediaProg {
        enabled: root.initialized
        Anim { type: Anim.DefaultSpatial }
    }
    Behavior on clockMediaDivProg {
        enabled: root.initialized
        Anim { type: Anim.DefaultEffects }
    }
    Behavior on expandProg {
        enabled: root.initialized
        Anim {
            id: expandAnim
            type: Anim.DefaultSpatial
        }
    }

    readonly property int coverSize: compact ? Tokens.padding.large + 4 : Tokens.padding.extraLarge
    readonly property int barCount: Math.max(3, Math.round(root.coverSize / 5))

    readonly property int hPad: compact ? Tokens.padding.medium : Tokens.padding.large
    readonly property int vPad: compact ? 6 : Tokens.padding.small
    readonly property int bottomPad: compact ? 6 : Tokens.padding.small
    readonly property int drawerGap: compact ? Tokens.spacing.small : Tokens.spacing.medium

    property real animatedMediaWidth: mediaRow.implicitWidth
    Behavior on animatedMediaWidth {
        enabled: root.initialized && root.showMedia
        Anim { type: Anim.DefaultSpatial }
    }

    readonly property real baseWidth: layout.implicitWidth + hPad * 2
    readonly property real expandedWidth: Math.max(baseWidth + Tokens.padding.medium, controlsRow.implicitWidth + hPad * 2)
    readonly property real collapsedHeight: layout.implicitHeight + vPad + bottomPad
    readonly property real drawerAddHeight: controlsRow.implicitHeight + drawerGap + 2

    implicitWidth: Math.max(baseWidth * 0.88, baseWidth + (expandedWidth - baseWidth) * expandProg)
    implicitHeight: Math.max(collapsedHeight * 0.86, collapsedHeight + drawerAddHeight * expandProg)
    clip: true

    Item {
        id: mainContainer

        anchors.fill: parent

        RowLayout {
            id: layout

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: root.vPad
            spacing: Tokens.spacing.small + 2

            Item {
                visible: root.clockProg > 0.005
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: clockColumn.implicitWidth * Math.max(0, root.clockProg)
                implicitHeight: clockColumn.implicitHeight
                opacity: Math.max(0, Math.min(1, root.clockProg))
                scale: 0.85 + 0.15 * root.clockProg
                clip: true

                ColumnLayout {
                    id: clockColumn

                    anchors.centerIn: parent
                    spacing: 0

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: Tokens.spacing.extraSmall

                        StyledText {
                            text: `${Time.hourStr}:${Time.minuteStr}`
                            color: Colours.palette.m3primary
                            font: root.compact ? Tokens.font.label.builders.large.weight(Font.DemiBold).build() : Tokens.font.title.builders.small.weight(Font.DemiBold).build()
                        }

                        StyledText {
                            visible: GlobalConfig.services.clockFormat === ClockFormat.TwelveHour
                            text: Time.amPmStr.toLowerCase()
                            color: Colours.palette.m3primary
                            font: Tokens.font.label.small
                        }
                    }

                    StyledText {
                        visible: !root.compact
                        Layout.alignment: Qt.AlignHCenter
                        text: Time.format("ddd d MMM")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.small
                    }
                }
            }

            StyledRect {
                visible: root.clockMediaDivProg > 0.01
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: Math.max(1, Math.round(2 * root.clockMediaDivProg))
                Layout.preferredHeight: Math.round(root.coverSize * 0.65)
                radius: Tokens.rounding.full
                opacity: root.clockMediaDivProg * 0.7
                color: Colours.palette.m3outlineVariant
            }

            Item {
                visible: root.mediaProg > 0.005
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: root.animatedMediaWidth * Math.max(0, root.mediaProg)
                implicitHeight: mediaRow.implicitHeight
                opacity: Math.max(0, Math.min(1, root.mediaProg))
                scale: 0.85 + 0.15 * root.mediaProg
                clip: true

                RowLayout {
                    id: mediaRow

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.small

                    CoverArt {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: root.coverSize
                        Layout.preferredHeight: root.coverSize
                        source: Players.getArtUrl(Players.recentPlayer)
                        spinning: root.live && (Players.recentPlayer?.isPlaying ?? false)
                    }

                    StyledText {
                        id: primaryText

                        Layout.alignment: Qt.AlignVCenter
                        Layout.maximumWidth: root.compact ? Math.min(Config.notch.maxTitleWidth, 200) : Config.notch.maxTitleWidth
                        text: Config.notch.showArtist && Config.notch.artistFirst ? root.trackArtist : root.trackTitle
                        color: Colours.palette.m3onSurface
                        font: root.compact ? Tokens.font.label.large : Tokens.font.title.small
                        elide: Text.ElideRight
                    }

                    StyledText {
                        visible: Config.notch.showArtist && root.trackArtist !== "" && root.trackTitle !== ""
                        Layout.alignment: Qt.AlignVCenter
                        text: "-"
                        color: Colours.palette.m3outlineVariant
                        font: primaryText.font
                    }

                    StyledText {
                        visible: Config.notch.showArtist && root.trackArtist !== "" && root.trackTitle !== ""
                        Layout.alignment: Qt.AlignVCenter
                        Layout.maximumWidth: root.compact ? Math.min(Config.notch.maxTitleWidth, 200) : Config.notch.maxTitleWidth
                        text: Config.notch.artistFirst ? root.trackTitle : root.trackArtist
                        color: Colours.palette.m3onSurface
                        font: primaryText.font
                        elide: Text.ElideRight
                    }

                    Item {
                        id: visualiserWrapper

                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: root.coverSize
                        Layout.preferredHeight: root.coverSize
                        implicitWidth: root.coverSize
                        implicitHeight: root.coverSize

                        SpectrumBars {
                            anchors.fill: parent
                            barCount: root.barCount
                            barColor: Colours.palette.m3primary
                        }
                    }
                }
            }
        }

        Item {
            id: drawerWrapper

            visible: root.expanded || root.expandProg > 0.005 || expandAnim.running
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: layout.bottom
            anchors.topMargin: root.drawerGap * root.expandProg
            width: controlsRow.implicitWidth
            height: controlsRow.implicitHeight
            opacity: Math.max(0, Math.min(1, (root.expandProg - 0.12) / 0.72))
            scale: Math.max(0.75, 0.82 + 0.18 * root.expandProg)

            transform: Translate {
                y: (1 - root.expandProg) * -10
            }

            MouseArea {
                anchors.fill: parent
            }

            RowLayout {
                id: controlsRow

                anchors.centerIn: parent
                spacing: Tokens.spacing.medium

                ButtonRow {
                    id: mediaControlsRow

                    visible: root.hasMediaControls
                    spacing: Tokens.spacing.extraSmall
                    Layout.preferredWidth: implicitWidth + 24
                    Layout.preferredHeight: implicitHeight

                    IconButton {
                        icon: "skip_previous"
                        type: IconButton.Tonal
                        isRound: true
                        shapeMorph: true
                        disabled: !(Players.recentPlayer?.canGoPrevious ?? false)
                        onClicked: Players.recentPlayer?.previous()
                    }

                    IconButton {
                        fillWidth: true
                        icon: (Players.recentPlayer?.isPlaying ?? false) ? "pause" : "play_arrow"
                        type: IconButton.Filled
                        isRound: true
                        shapeMorph: true
                        checked: Players.recentPlayer?.isPlaying ?? false
                        onClicked: Players.recentPlayer?.togglePlaying()
                    }

                    IconButton {
                        icon: "skip_next"
                        type: IconButton.Tonal
                        isRound: true
                        shapeMorph: true
                        disabled: !(Players.recentPlayer?.canGoNext ?? false)
                        onClicked: Players.recentPlayer?.next()
                    }
                }
            }
        }
    }
}
