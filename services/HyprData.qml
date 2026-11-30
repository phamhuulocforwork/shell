pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

// Hyprland client/monitor geometry from hyprctl -j (reserved areas, window at/size).
Singleton {
    id: root

    property var windowList: []
    property var windowByAddress: ({})
    property var monitors: []

    function refresh() {
        getClients.running = true
        getMonitors.running = true
    }

    Component.onCompleted: refresh()

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["openlayer", "closelayer", "screencast", "activelayout"].includes(event.name))
                return
            root.refresh()
        }
    }

    Process {
        id: getClients
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            id: clientsCollector
            onStreamFinished: {
                try {
                    root.windowList = JSON.parse(clientsCollector.text)
                    const byAddr = {}
                    for (const w of root.windowList)
                        byAddr[w.address] = w
                    root.windowByAddress = byAddr
                } catch (e) {}
            }
        }
    }

    Process {
        id: getMonitors
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            id: monitorsCollector
            onStreamFinished: {
                try {
                    root.monitors = JSON.parse(monitorsCollector.text)
                } catch (e) {}
            }
        }
    }
}