#pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Services
import qs.services

Item {
    id: root

    property int barCount: 6
    property color barColor: "white"
    property int rev: 0

    readonly property real slotWidth: width / Math.max(1, barCount)
    readonly property real barSpacing: Math.min(slotWidth * 0.35, 2)
    readonly property real barWidth: Math.max(0.5, slotWidth - barSpacing)

    ServiceRef {
        service: Audio.cava
    }

    Connections {
        function onValuesChanged(): void {
            root.rev++;
        }

        target: Audio.cava
    }

    Repeater {
        model: root.barCount

        delegate: Item {
            id: barSlot

            required property int index

            readonly property real value: {
                const _ = root.rev;
                const values = Audio.cava.values;
                const n = values?.length ?? 0;
                if (n <= 0)
                    return 0.08;
                const src = Math.min(n - 1, Math.floor(index * n / root.barCount));
                return Math.max(0.08, Math.min(1, values[src] * 1.4));
            }

            x: index * root.slotWidth
            width: root.barWidth
            height: root.height

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0.5, barSlot.width)
                height: Math.max(2, barSlot.value * root.height)
                radius: Math.min(width / 2, height / 2)
                color: root.barColor
            }
        }
    }
}
