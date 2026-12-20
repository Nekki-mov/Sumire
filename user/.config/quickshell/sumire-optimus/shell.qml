import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

FloatingWindow {
    id: root

    title: "Sumire - Optimus"
    implicitWidth: 460
    implicitHeight: 560
    minimumSize: Qt.size(420, 340)
    color: colors.window
    onClosed: Qt.quit()

    property real clock: Date.now()

    readonly property var snapshot: {
        try {
            return JSON.parse(telemetry.text())
        } catch (e) {
            return null
        }
    }

    readonly property bool valid:
        snapshot !== null &&
        Math.abs(clock / 1000 - snapshot.updated_at) < 20

    readonly property string detail: {
        if (!valid)
            return "Telemetry unavailable or outdated"

        switch (snapshot.phase) {
        case "suspended":
            return "Suspended"
        case "leased":
            return "GPU reserved by an application"
        case "busy":
            return "GPU in use"
        case "idle":
            return "Power off in " +
                snapshot.remaining_seconds + " seconds"
        case "poweroff-requested":
            return "Powering off"
        case "deferred":
            return "Power off deferred"
        default:
            return snapshot.phase
        }
    }

    SystemPalette {
        id: colors
        colorGroup: SystemPalette.Active
    }

    FileView {
        id: telemetry
        path: "/run/nvidia-idle-poweroff/status.json"
        printErrors: false
    }


    property var clients: []
    property bool clientsKnown: false

    Process {
        id: clientsProcess
        command: [
            "/usr/bin/python3",
            Quickshell.env("HOME") +
                "/.config/quickshell/sumire-optimus/clients.py"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.clients = root.valid &&
                        root.snapshot.power_state !== "D3cold"
                        ? JSON.parse(text) : []
                    root.clientsKnown = true
                } catch (e) {
                    root.clients = []
                    root.clientsKnown = false
                }
            }
        }
    }

    Timer {
        interval: 5000
        repeat: true
        running: root.visible
        triggeredOnStart: true

        onTriggered: {
            root.clock = Date.now()
            telemetry.reload()
            if (root.valid &&
                root.snapshot.power_state !== "D3cold") {
                if (!clientsProcess.running)
                    clientsProcess.running = true
            } else {
                root.clients = []
                root.clientsKnown = false
            }

        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 12

        Label {
            text: "Optimus"
            font.pixelSize: 26
            font.bold: true
        }

        Label {
            text: "Intel UHD Graphics 630"
            font.pixelSize: 16
        }

        Label {
            text: "Default GPU"
            opacity: 0.65
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: colors.mid
        }

        RowLayout {
            Layout.fillWidth: true

            Label {
                text: "NVIDIA Quadro P1000"
                font.pixelSize: 16
                Layout.fillWidth: true
            }

            Label {
                text: root.valid ?
                    root.snapshot.power_state : "UNKNOWN"
                color: colors.highlight
                font.bold: true
            }
        }

        Label {
            text: root.detail
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
        }

        Label {
            text: root.valid ?
                "Runtime: " + root.snapshot.runtime_status :
                "Runtime: unavailable"
        }

        Label {
            text: root.valid ?
                "Loaded modules: " +
                root.snapshot.modules.length :
                "Loaded modules: unavailable"
        }

        Label {
            text: root.valid ?
                "Idle timeout: " +
                root.snapshot.timeout_seconds + " s" :
                "Idle timeout: unavailable"
        }


        ProgressBar {
            Layout.fillWidth: true
            visible: root.valid &&
                root.snapshot.phase === "idle"
            from: 0
            to: root.valid ?
                root.snapshot.timeout_seconds : 60
            value: root.valid ?
                (root.snapshot.remaining_seconds || 0) : 0
        }

        Label {
            text: "NVIDIA clients"
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: !root.valid ? "Unavailable" :
                root.snapshot.power_state === "D3cold"
                ? "GPU suspended" :
                !root.clientsKnown ? "Checking devices..." :
                root.clients.length === 0
                ? "No detected clients" :
                root.clients.slice(0, 3).map(
                    c => c.name + " (" + c.pid + ")"
                ).join(", ") +
                (root.clients.length > 3
                    ? " +" + (root.clients.length - 3)
                    : "")
        }

        Label {
            text: "Launch with NVIDIA"
            font.bold: true
        }

        RowLayout {
            Layout.fillWidth: true

            Button {
                text: "Blender"
                Layout.fillWidth: true
                enabled: root.valid
                onClicked: Quickshell.execDetached([
                    "/usr/bin/systemd-run",
                    "--user", "--scope", "--quiet",
                    "/usr/local/bin/nvidia-run",
                    "/usr/bin/blender"
                ])
            }

            Button {
                text: "Vulkan test"
                Layout.fillWidth: true
                enabled: root.valid
                onClicked: Quickshell.execDetached([
                    "/usr/bin/systemd-run",
                    "--user", "--scope", "--quiet",
                    "/usr/local/bin/nvidia-run",
                    "/usr/bin/vkcube"
                ])
            }
        }

        Item {
            Layout.fillHeight: true
        }

        Button {
            text: "Close"
            Layout.alignment: Qt.AlignRight
            onClicked: Qt.quit()
        }
    }
}
