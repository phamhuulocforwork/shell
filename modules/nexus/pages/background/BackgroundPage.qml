pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Background elements")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        NavRow {
            first: true
            icon: "schedule"
            text: Tr.tr("Desktop clock")
            subtext: Config.background.desktopClock.enabled ? Tr.tr("Enabled") : Tr.tr("Disabled")
            onClicked: root.nState.openSubPage(1)
        }

        NavRow {
            last: true
            icon: "equalizer"
            text: Tr.tr("Background visualiser")
            subtext: Config.background.visualiser.enabled ? Tr.tr("Enabled") : Tr.tr("Disabled")
            onClicked: root.nState.openSubPage(2)
        }
    }
}
