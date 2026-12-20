import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ShellRoot {
    ApplicationWindow {
        id: root

        title: "Makoto - Sumire"
        visible: true
        width: 800
        height: 550
        minimumWidth: 650
        minimumHeight: 440

        property var report: null
        property string errorText: ""
        property string exportPath: ""

        readonly property string home: Quickshell.env("HOME")
        readonly property string configHome:
            Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"
        readonly property string cacheHome:
            Quickshell.env("XDG_CACHE_HOME") || home + "/.cache"

        function decode(raw) {
            try {
                return JSON.parse(raw)
            } catch (_) {
                return ({})
            }
        }

        function getRoles(obj) {
            if (!obj || typeof obj !== "object")
                return null

            if (obj.primary && obj.surface &&
                    (obj.onSurface || obj.on_surface))
                return obj

            return getRoles(obj.roles)
                || getRoles(obj.default)
                || getRoles(obj.colors)
                || getRoles(obj.dark)
        }

        readonly property var settingsData:
            decode(settingsFile.text())

        readonly property var nativeColors:
            getRoles(settingsData.themePalette)
            || getRoles(decode(wallpaperFile.text()))

        function role(name, fallback) {
            if (!nativeColors)
                return fallback

            const snake = name.replace(
                /[A-Z]/g, c => "_" + c.toLowerCase()
            )

            return nativeColors[name]
                || nativeColors[snake]
                || fallback
        }

        readonly property color accent:
            role("primary", systemColors.highlight)

        readonly property color base:
            role("surface", systemColors.window)

        readonly property color ink:
            role("onSurface", systemColors.windowText)

        readonly property color mutedInk:
            role("onSurfaceVariant", systemColors.mid)

        readonly property color panel:
            role("surfaceContainer", Qt.lighter(base, 1.15))

        readonly property color rim:
            Qt.rgba(accent.r, accent.g, accent.b, 0.30)

        readonly property int attentionCount:
            report ? report.cards.filter(
                c => c.status !== "ok"
            ).length : 0

        color: base

        SystemPalette {
            id: systemColors
            colorGroup: SystemPalette.Active
        }

        FileView {
            id: settingsFile
            path: root.configHome + "/ryoku/shell.json"
            watchChanges: true
            blockLoading: true
            printErrors: false
            onFileChanged: reload()
        }

        FileView {
            id: wallpaperFile
            path: root.cacheHome + "/ryoku/colors.json"
            watchChanges: true
            blockLoading: true
            printErrors: false
            onFileChanged: reload()
        }

        function refresh(exportReport) {
            if (collector.running)
                return

            errorText = ""
            exportPath = ""

            collector.command = [
                "/usr/bin/python3",
                configHome + "/quickshell/makoto/diagnostics.py"
            ].concat(exportReport ? ["--export"] : [])

            collector.running = true
        }

        Process {
            id: collector

            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        const data = JSON.parse(text)

                        if (data.schema !== 1 ||
                            !Array.isArray(data.cards))
                            throw new Error("Unsupported report")

                        root.report = data
                        root.exportPath = data.export_path || ""
                    } catch (_) {
                        root.errorText =
                            "Could not read diagnostic report."
                    }
                }
            }

            stderr: StdioCollector {
                onStreamFinished: {
                    if (text.trim().length)
                        console.warn("Makoto:", text)
                }
            }

            onExited: (exitCode, exitStatus) => {
                if (exitCode !== 0 || exitStatus !== 0)
                    root.errorText =
                        "Diagnostic process failed."
            }
        }

        Component.onCompleted: refresh(false)
        onClosing: Qt.quit()

        background: Rectangle {
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: Qt.lighter(root.base, 1.12)
                }
                GradientStop {
                    position: 1
                    color: root.base
                }
            }
        }

        property int selectedIndex: 0

        readonly property var selected:
            report && report.cards.length > selectedIndex
            ? report.cards[selectedIndex] : null

        function stateColor(state) {
            if (state === "ok")
                return accent

            if (state === "warn")
                return role("error", "#e7a99e")

            return mutedInk
        }

        component Glyph: Canvas {
            id: glyph

            property string symbol: ""
            property color ink: root.accent

            implicitWidth: 22
            implicitHeight: 22

            onSymbolChanged: requestPaint()
            onInkChanged: requestPaint()

            onPaint: {
                const c = getContext("2d")

                c.clearRect(0, 0, width, height)
                c.save()
                c.scale(width / 24, height / 24)

                c.strokeStyle = glyph.ink
                c.fillStyle = glyph.ink
                c.lineWidth = 1.65
                c.lineCap = "round"
                c.lineJoin = "round"

                c.beginPath()

                switch (glyph.symbol) {
                case "Security":
                    c.moveTo(12, 3)
                    c.lineTo(20, 6)
                    c.lineTo(20, 12)
                    c.quadraticCurveTo(20, 17, 12, 21)
                    c.quadraticCurveTo(4, 17, 4, 12)
                    c.lineTo(4, 6)
                    c.closePath()
                    c.moveTo(8, 12)
                    c.lineTo(11, 15)
                    c.lineTo(16, 9)
                    break

                case "DangoNet":
                    c.moveTo(12, 7)
                    c.lineTo(12, 11)
                    c.moveTo(5, 15)
                    c.lineTo(5, 11)
                    c.lineTo(19, 11)
                    c.lineTo(19, 15)
                    c.strokeRect(9, 2, 6, 5)
                    c.strokeRect(2, 15, 6, 6)
                    c.strokeRect(16, 15, 6, 6)
                    break

                case "Optimus":
                    c.strokeRect(3, 5, 17, 13)
                    c.moveTo(20, 10)
                    c.lineTo(22, 10)
                    c.lineTo(22, 15)
                    c.lineTo(20, 15)
                    c.moveTo(7, 18)
                    c.lineTo(7, 21)
                    c.moveTo(11, 18)
                    c.lineTo(11, 21)
                    c.moveTo(15, 18)
                    c.lineTo(15, 21)
                    c.moveTo(14.5, 11.5)
                    c.arc(11, 11.5, 3.5, 0, Math.PI * 2)
                    break

                case "Power":
                    c.strokeRect(3, 7, 17, 10)
                    c.moveTo(21, 10)
                    c.lineTo(21, 14)
                    c.moveTo(7, 10)
                    c.lineTo(7, 14)
                    c.moveTo(10, 10)
                    c.lineTo(10, 14)
                    c.moveTo(13, 10)
                    c.lineTo(13, 14)
                    break

                case "Storage":
                    c.strokeRect(3, 4, 18, 7)
                    c.strokeRect(3, 14, 18, 7)
                    c.moveTo(7, 7.5)
                    c.lineTo(9, 7.5)
                    c.moveTo(7, 17.5)
                    c.lineTo(9, 17.5)
                    c.moveTo(15, 7.5)
                    c.lineTo(18, 7.5)
                    c.moveTo(15, 17.5)
                    c.lineTo(18, 17.5)
                    break

                case "Virtualization":
                    c.moveTo(12, 3)
                    c.lineTo(21, 8)
                    c.lineTo(21, 17)
                    c.lineTo(12, 22)
                    c.lineTo(3, 17)
                    c.lineTo(3, 8)
                    c.closePath()
                    c.moveTo(3, 8)
                    c.lineTo(12, 13)
                    c.lineTo(21, 8)
                    c.moveTo(12, 13)
                    c.lineTo(12, 22)
                    break

                case "System":
                    c.moveTo(2, 12)
                    c.lineTo(6, 12)
                    c.lineTo(9, 5)
                    c.lineTo(13, 20)
                    c.lineTo(16, 12)
                    c.lineTo(22, 12)
                    break

                case "Refresh":
                    c.arc(12, 12, 8, 0.25, 5.5)
                    c.moveTo(19, 3)
                    c.lineTo(19, 7)
                    c.lineTo(15, 7)
                    break

                case "Export":
                    c.moveTo(12, 3)
                    c.lineTo(12, 15)
                    c.moveTo(7, 10)
                    c.lineTo(12, 15)
                    c.lineTo(17, 10)
                    c.moveTo(4, 16)
                    c.lineTo(4, 21)
                    c.lineTo(20, 21)
                    c.lineTo(20, 16)
                    break
                }

                c.stroke()
                c.restore()
            }
        }

        component IconButton: Button {
            id: control

            property string symbol: ""

            implicitWidth: 40
            implicitHeight: 40
            padding: 10
            hoverEnabled: true

            Accessible.name: text

            ToolTip.visible: hovered
            ToolTip.delay: 450
            ToolTip.text: text

            contentItem: Glyph {
                symbol: control.symbol
                ink: control.enabled
                    ? root.accent : root.mutedInk
            }

            background: Rectangle {
                radius: 20

                color: Qt.rgba(
                    root.accent.r,
                    root.accent.g,
                    root.accent.b,
                    control.down ? 0.25 :
                    control.hovered ? 0.14 : 0.05
                )

                border.color: root.rim

                Behavior on color {
                    ColorAnimation { duration: 130 }
                }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 19
            spacing: 13

            RowLayout {
                Layout.fillWidth: true
                spacing: 9

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: "Makoto"
                        color: root.ink
                        font.pixelSize: 26
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: collector.running
                            ? "Running diagnostics..."
                            : root.errorText !== ""
                            ? root.errorText
                            : !root.report
                            ? "Waiting for report"
                            : root.report.cards.length
                                + " sections · "
                                + root.attentionCount
                                + " require review"

                        color: root.mutedInk
                        font.pixelSize: 12
                    }
                }

                Item { Layout.fillWidth: true }

                IconButton {
                    symbol: "Refresh"
                    text: "Refresh diagnostics"
                    enabled: !collector.running
                    onClicked: root.refresh(false)
                }

                IconButton {
                    symbol: "Export"
                    text: "Export JSON report"
                    enabled: !collector.running && !!root.report
                    onClicked: root.refresh(true)
                }
            }

            Rectangle {
                id: enclosure

                Layout.fillWidth: true
                Layout.fillHeight: true

                radius: 20
                border.width: 1
                border.color: root.rim
                clip: true

                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: Qt.tint(
                            root.panel,
                            Qt.rgba(
                                root.accent.r,
                                root.accent.g,
                                root.accent.b,
                                0.045
                            )
                        )
                    }

                    GradientStop {
                        position: 1
                        color: root.base
                    }
                }

                Rectangle {
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width - 55
                    height: 1

                    gradient: Gradient {
                        orientation: Gradient.Horizontal

                        GradientStop {
                            position: 0
                            color: "transparent"
                        }
                        GradientStop {
                            position: 0.5
                            color: root.rim
                        }
                        GradientStop {
                            position: 1
                            color: "transparent"
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 14

                    ListView {
                        id: navigation

                        Layout.preferredWidth: 220
                        Layout.minimumWidth: 200
                        Layout.fillHeight: true

                        clip: true
                        spacing: 3
                        currentIndex: root.selectedIndex

                        model: root.report
                            ? root.report.cards : []

                        Keys.onUpPressed: {
                            root.selectedIndex = Math.max(
                                0, root.selectedIndex - 1
                            )
                        }

                        Keys.onDownPressed: {
                            root.selectedIndex = Math.min(
                                count - 1, root.selectedIndex + 1
                            )
                        }

                        delegate: ItemDelegate {
                            id: entry

                            required property var modelData
                            required property int index

                            width: navigation.width
                            height: 46
                            padding: 9
                            hoverEnabled: true

                            readonly property bool chosen:
                                index === root.selectedIndex

                            onClicked: {
                                root.selectedIndex = index
                                navigation.forceActiveFocus()
                            }

                            background: Rectangle {
                                radius: 11

                                color: Qt.rgba(
                                    root.accent.r,
                                    root.accent.g,
                                    root.accent.b,
                                    entry.chosen ? 0.13 :
                                    entry.hovered ? 0.055 : 0
                                )

                                border.width: entry.chosen ? 1 : 0
                                border.color: root.rim

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 120
                                    }
                                }
                            }

                            contentItem: RowLayout {
                                spacing: 10

                                Glyph {
                                    symbol: entry.modelData.title
                                    ink: entry.chosen
                                        ? root.accent
                                        : root.mutedInk

                                    Layout.preferredWidth: 21
                                    Layout.preferredHeight: 21
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        Layout.fillWidth: true
                                        text: entry.modelData.title
                                        color: root.ink
                                        font.pixelSize: 13
                                        font.weight: Font.Medium
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: entry.modelData.value
                                        color: root.mutedInk
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                    }
                                }

                                Rectangle {
                                    width: 5
                                    height: 5
                                    radius: 3
                                    color: root.stateColor(
                                        entry.modelData.status
                                    )
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        color: root.rim
                        opacity: 0.50
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.leftMargin: 8
                        Layout.rightMargin: 8
                        Layout.topMargin: 9
                        spacing: 11

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                Layout.fillWidth: true
                                text: root.selected
                                    ? root.selected.title : ""
                                color: root.mutedInk
                                font.pixelSize: 13
                            }

                            Text {
                                text: !root.selected ? "" :
                                    root.selected.status === "ok"
                                    ? "Checks passed" :
                                    root.selected.status === "warn"
                                    ? "Review required" :
                                      "Unverified"

                                color: root.selected
                                    ? root.stateColor(
                                        root.selected.status
                                    ) : root.mutedInk

                                font.pixelSize: 11
                            }
                        }

                        Text {
                            Layout.fillWidth: true

                            text: root.selected
                                ? root.selected.value
                                : "Waiting for diagnostics"

                            color: root.accent
                            font.pixelSize: 32
                            font.weight: Font.DemiBold
                            wrapMode: Text.Wrap
                            textFormat: Text.PlainText
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 5
                            radius: 3

                            visible: root.selected
                                && root.selected.title === "Power"
                                && !isNaN(parseFloat(
                                    root.selected.value
                                ))

                            color: Qt.rgba(
                                root.accent.r,
                                root.accent.g,
                                root.accent.b,
                                0.13
                            )

                            Rectangle {
                                radius: 3
                                height: parent.height

                                width: parent.width * Math.min(
                                    1, Math.max(
                                        0,
                                        root.selected
                                        ? (parseFloat(
                                            root.selected.value
                                        ) || 0) / 100 : 0
                                    )
                                )

                                color: root.accent
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 1
                            color: root.rim
                        }

                        Repeater {
                            model: root.selected
                                ? root.selected.detail.split("\n")
                                : []

                            delegate: RowLayout {
                                id: detailRow

                                required property string modelData

                                readonly property int colon:
                                    modelData.indexOf(":")

                                Layout.fillWidth: true
                                spacing: 12

                                Text {
                                    Layout.fillWidth: true

                                    text: detailRow.colon < 0
                                        ? detailRow.modelData
                                        : detailRow.modelData.slice(
                                            0, detailRow.colon
                                        )

                                    color: root.mutedInk
                                    font.pixelSize: 13
                                    wrapMode: Text.Wrap
                                    textFormat: Text.PlainText
                                }

                                Text {
                                    visible: detailRow.colon >= 0

                                    text: detailRow.modelData.slice(
                                        detailRow.colon + 1
                                    ).trim()

                                    color: root.ink
                                    font.pixelSize: 13
                                    textFormat: Text.PlainText
                                }
                            }
                        }

                        Item {
                            Layout.fillHeight: true
                        }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: root.exportPath !== ""
                text: "Saved: " + root.exportPath
                color: root.accent
                font.pixelSize: 11
                elide: Text.ElideMiddle
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: root.nativeColors
                        ? "Ryoku palette"
                        : "Qt palette · Ryoku colors unavailable"

                    color: root.mutedInk
                    font.pixelSize: 11
                }

                Text {
                    text: root.report
                        ? "Last check: "
                            + new Date(root.report.timestamp)
                                .toLocaleTimeString(Qt.locale(), "hh:mm")
                        : ""

                    color: root.mutedInk
                    font.pixelSize: 11
                }
            }
        }
    }
}
