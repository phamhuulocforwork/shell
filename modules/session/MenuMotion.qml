import QtQuick
import qs.components

Item {
    id: root

    property bool opened: false
    property real panelReveal: 0
    property real contentReveal: 0
    property real dialReveal: 0
    property real spatialReveal: 0
    readonly property real expansion: Math.max(0, Math.min(1, spatialReveal))
    readonly property real cornerReveal: Math.max(0, spatialReveal)
    property bool initialized: false
    readonly property bool animating: enter.running || leave.running
    readonly property bool active: opened || animating || panelReveal > 0 || cornerReveal > 0 || dialReveal > 0

    signal closed()

    // Use the same Anim defaults as bar/popouts/ClipWrapper.qml and the same
    // effects animation as bar/popouts/Wrapper.qml. No private timing curve.
    function transition(): void {
        if (opened) {
            leave.stop();
            enter.restart();
        } else {
            enter.stop();
            leave.restart();
        }
    }

    visible: false
    onOpenedChanged: if (initialized) transition()
    Component.onCompleted: {
        initialized = true;
        if (opened)
            transition();
    }

    ParallelAnimation {
        id: enter
        Anim {
            target: root; property: "panelReveal"; to: 1
            type: Anim.DefaultEffects
        }
        Anim {
            target: root; property: "contentReveal"; to: 1
            type: Anim.DefaultEffects
        }
        Anim {
            target: root; property: "dialReveal"; to: 1
            type: Anim.DefaultEffects
        }
        Anim {
            target: root; property: "spatialReveal"; to: 1
        }
    }

    ParallelAnimation {
        id: leave
        Anim {
            target: root; property: "panelReveal"; to: 0
            type: Anim.DefaultEffects
        }
        Anim {
            target: root; property: "contentReveal"; to: 0
            type: Anim.DefaultEffects
        }
        Anim {
            target: root; property: "spatialReveal"; to: 0
        }
        // Like the tray popout's surface, the corner must remain visible while
        // its spatial viewport retracts. Only unload it once that is finished.
        onFinished: {
            if (!root.opened) {
                root.dialReveal = 0;
                root.closed();
            }
        }
    }
}
