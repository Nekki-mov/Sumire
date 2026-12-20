import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root

    implicitWidth: 310
    implicitHeight: 150

    anchors {
        top: true
        right: true
    }

    margins {
        top: 90
        right: 32
    }

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "sumire-optimus-widget"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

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
            return "Telemetry unavailable"

        switch (snapshot.phase) {
        case "suspended":
            return "Suspended"
        case "idle":
            return "Power off in " +
                snapshot.remaining_seconds + "s"
        case "leased":
        case "busy":
            return "In use"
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

    Timer {
        interval: 5000
        repeat: true
        running: true
        triggeredOnStart: true

        onTriggered: {
            root.clock = Date.now()
            telemetry.reload()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 20

        color: Qt.rgba(
            colors.window.r,
            colors.window.g,
            colors.window.b,
            0.90
        )

        border.width: 1
        border.color: Qt.rgba(
            colors.highlight.r,
            colors.highlight.g,
            colors.highlight.b,
            0.40
        )

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 9

            Text {
                text: "O P T I M U S    ↗"
                color: colors.highlight
                font.pixelSize: 11
                font.bold: true
            }

            Item {
                width: parent.width
                height: 22

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Intel UHD 630"
                    color: colors.windowText
                    font.pixelSize: 14
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "PRIMARY"
                    color: colors.highlight
                    font.pixelSize: 11
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: colors.mid
                opacity: 0.5
            }

            Item {
                width: parent.width
                height: 22

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Quadro P1000"
                    color: colors.windowText
                    font.pixelSize: 14
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.valid ?
                        root.snapshot.power_state : "UNKNOWN"
                    color: colors.highlight
                    font.bold: true
                    font.pixelSize: 13
                }
            }

            Text {
                text: root.detail
                color: colors.windowText
                opacity: 0.65
                font.pixelSize: 12
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor

            onClicked: Quickshell.execDetached([
                "/usr/bin/qs",
                "-p",
                Quickshell.env("HOME") +
                    "/.config/quickshell/sumire-optimus/shell.qml"
            ])
        }
    }
}
