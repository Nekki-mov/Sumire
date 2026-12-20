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

        color: "transparent"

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
                GradientStop { position: 0; color: root.blend(root.base, root.accent, 0.07, 0.97) }
                GradientStop { position: 1; color: root.glass(root.base, 0.985) }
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

        function glass(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
        function blend(a, b, t, opacity) {
            return Qt.rgba(a.r + (b.r-a.r)*t, a.g + (b.g-a.g)*t,
                           a.b + (b.b-a.b)*t, opacity)
        }
        onReportChanged: {
            if (!report || selectedIndex >= report.cards.length)
                selectedIndex = 0
        }

        component GlassPane: Rectangle {
            id: pane
            radius: 24
            border.color: root.glass(root.accent, 0.26)
            gradient: Gradient {
                GradientStop { position: 0; color: root.blend(root.panel, root.accent, 0.09, 0.98) }
                GradientStop { position: 1; color: root.blend(root.base, root.panel, 0.32, 0.98) }
            }
            Rectangle {
                anchors.fill: parent; anchors.margins: 1
                radius: pane.radius - 1; color: "transparent"
                border.color: root.glass(root.ink, 0.06)
            }
            Rectangle {
                anchors.top: parent.top; anchors.topMargin: 1
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width - 46; height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 0.5; color: root.glass(root.accent, 0.48) }
                    GradientStop { position: 1; color: "transparent" }
                }
            }
        }

        component IconButton: Button {
            id: action
            property string symbol: ""
            implicitWidth: 42; implicitHeight: 42; padding: 11
            hoverEnabled: true
            Accessible.name: text
            ToolTip.visible: hovered; ToolTip.delay: 450; ToolTip.text: text
            contentItem: Glyph {
                symbol: action.symbol
                ink: action.enabled ? root.accent : root.mutedInk
                opacity: action.enabled ? 1 : 0.55
            }
            background: Rectangle {
                radius: width / 2
                color: root.glass(root.accent, action.down ? 0.24 : action.hovered ? 0.15 : 0.07)
                border.color: root.glass(root.accent, action.activeFocus ? 0.8 : 0.30)
                Behavior on color { ColorAnimation { duration: 130 } }
            }
        }

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 19; spacing: 13
            RowLayout {
                Layout.fillWidth: true; spacing: 10
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 3
                    Text {
                        text: "Makoto"; color: root.ink
                        font.pixelSize: 29; font.weight: Font.DemiBold
                    }
                    Text {
                        Layout.fillWidth: true; elide: Text.ElideRight
                        text: collector.running ? "Checking system…" : root.errorText !== "" ? root.errorText
                            : !root.report || !root.report.cards.length ? "No diagnostic report"
                            : root.attentionCount ? root.attentionCount + " sections require review"
                            : "No reported issues"
                        color: root.errorText !== "" ? root.stateColor("warn") : root.mutedInk
                        font.pixelSize: 12; textFormat: Text.PlainText
                    }
                }
                IconButton {
                    symbol: "Refresh"; text: "Refresh diagnostics"
                    enabled: !collector.running; onClicked: root.refresh(false)
                }
                IconButton {
                    symbol: "Export"; text: "Export JSON report"
                    enabled: !collector.running && !!root.report; onClicked: root.refresh(true)
                }
            }

            GlassPane {
                Layout.fillWidth: true; Layout.fillHeight: true
                RowLayout {
                    anchors.fill: parent; anchors.margins: 9; spacing: 0
                    Rectangle {
                        Layout.preferredWidth: Math.max(184, Math.min(214, root.width * 0.27))
                        Layout.fillHeight: true; radius: 17
                        color: root.glass(root.base, 0.45)
                        ListView {
                            id: navigation
                            anchors.fill: parent; anchors.margins: 5
                            clip: true; spacing: 3; boundsBehavior: Flickable.StopAtBounds
                            model: root.report ? root.report.cards : []
                            currentIndex: root.selectedIndex; keyNavigationEnabled: false
                            Keys.onUpPressed: {
                                if (count > 0) root.selectedIndex = Math.max(0, root.selectedIndex - 1)
                            }
                            Keys.onDownPressed: {
                                if (count > 0) root.selectedIndex = Math.min(count - 1, root.selectedIndex + 1)
                            }
                            onCurrentIndexChanged: {
                                if (currentIndex >= 0) positionViewAtIndex(currentIndex, ListView.Contain)
                            }
                            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                            delegate: ItemDelegate {
                                id: entry
                                required property var modelData
                                required property int index
                                readonly property bool chosen: index === root.selectedIndex
                                width: navigation.width - 4; height: 47; padding: 9
                                hoverEnabled: true
                                Accessible.name: modelData.title + ", " + modelData.value
                                onClicked: { root.selectedIndex = index; navigation.forceActiveFocus() }
                                background: Rectangle {
                                    radius: 14
                                    color: root.glass(root.accent, entry.chosen ? 0.13 : entry.hovered ? 0.055 : 0)
                                    border.color: root.glass(root.accent, entry.chosen ? 0.34 : 0)
                                    Behavior on color { ColorAnimation { duration: 130 } }
                                }
                                contentItem: RowLayout {
                                    spacing: 10
                                    Glyph {
                                        symbol: entry.modelData.title
                                        ink: entry.chosen ? root.accent : root.mutedInk
                                        Layout.preferredWidth: 22; Layout.preferredHeight: 22
                                    }
                                    ColumnLayout {
                                        Layout.fillWidth: true; spacing: 2
                                        Text {
                                            Layout.fillWidth: true; elide: Text.ElideRight
                                            text: entry.modelData.title; color: root.ink
                                            font.pixelSize: 13; font.weight: Font.Medium
                                            textFormat: Text.PlainText
                                        }
                                        Text {
                                            Layout.fillWidth: true; elide: Text.ElideRight
                                            text: entry.modelData.value; color: root.mutedInk
                                            font.pixelSize: 11; textFormat: Text.PlainText
                                        }
                                    }
                                    Rectangle {
                                        visible: entry.modelData.status !== "ok"
                                        Layout.preferredWidth: 6; Layout.preferredHeight: 6; radius: 3
                                        color: root.stateColor(entry.modelData.status)
                                    }
                                }
                            }
                        }
                    }
                    Flickable {
                        id: detailView
                        Layout.fillWidth: true; Layout.fillHeight: true
                        Layout.margins: 20; clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        contentWidth: width; contentHeight: detailColumn.implicitHeight
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                        ColumnLayout {
                            id: detailColumn
                            width: Math.max(0, detailView.width - 8); spacing: 15
                            RowLayout {
                                Layout.fillWidth: true; spacing: 13
                                Rectangle {
                                    Layout.preferredWidth: 52; Layout.preferredHeight: 52; radius: 18
                                    color: root.glass(root.accent, 0.13)
                                    border.color: root.glass(root.accent, 0.30)
                                    visible: !!root.selected
                                    Glyph {
                                        anchors.centerIn: parent; width: 27; height: 27
                                        symbol: root.selected ? root.selected.title : ""
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 4
                                    Text {
                                        Layout.fillWidth: true
                                        text: root.selected ? root.selected.title : "Diagnostics"
                                        color: root.mutedInk; font.pixelSize: 13
                                        textFormat: Text.PlainText
                                    }
                                    Text {
                                        Layout.fillWidth: true; Layout.minimumWidth: 0
                                        text: root.selected ? root.selected.value : collector.running ? "Checking…" : "No report"
                                        color: root.accent; font.pixelSize: 30; font.weight: Font.DemiBold
                                        wrapMode: Text.Wrap; textFormat: Text.PlainText
                                    }
                                }
                            }
                            Text {
                                Layout.fillWidth: true; visible: !!root.selected
                                text: !root.selected ? "" : root.selected.status === "ok" ? "Reported checks passed"
                                    : root.selected.status === "warn" ? "Review required" : "Unverified"
                                color: root.selected ? root.stateColor(root.selected.status) : root.mutedInk
                                font.pixelSize: 12; textFormat: Text.PlainText
                            }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 6; radius: 3
                                readonly property real fraction: root.selected ? Math.max(0, Math.min(1, (parseFloat(root.selected.value) || 0) / 100)) : 0
                                visible: !!root.selected && root.selected.title === "Power" && /^\d+(\.\d+)?%$/.test(root.selected.value)
                                color: root.glass(root.accent, 0.13)
                                Rectangle {
                                    width: parent.width * parent.fraction; height: parent.height; radius: 3
                                    color: root.accent
                                    Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 1
                                color: root.glass(root.ink, 0.13); visible: !!root.selected
                            }
                            Repeater {
                                model: root.selected ? String(root.selected.detail || "").split("\n").filter(s => s.trim().length) : []
                                delegate: RowLayout {
                                    id: detailRow
                                    required property string modelData
                                    readonly property int colon: modelData.indexOf(":")
                                    Layout.fillWidth: true; spacing: 12
                                    Text {
                                        Layout.fillWidth: true; Layout.minimumWidth: 0
                                        Layout.preferredWidth: detailColumn.width * 0.44
                                        text: detailRow.colon < 0 ? detailRow.modelData : detailRow.modelData.slice(0, detailRow.colon)
                                        color: root.mutedInk; font.pixelSize: 13
                                        wrapMode: Text.Wrap; textFormat: Text.PlainText
                                    }
                                    Text {
                                        Layout.fillWidth: true; Layout.minimumWidth: 0
                                        Layout.preferredWidth: detailColumn.width * 0.56
                                        visible: detailRow.colon >= 0
                                        text: detailRow.modelData.slice(detailRow.colon + 1).trim()
                                        color: root.ink; font.pixelSize: 13; horizontalAlignment: Text.AlignRight
                                        wrapMode: Text.Wrap; textFormat: Text.PlainText
                                    }
                                }
                            }
                        }
                        Connections {
                            target: root
                            function onSelectedIndexChanged() { detailView.contentY = 0; sectionFade.restart() }
                        }
                        NumberAnimation {
                            id: sectionFade; target: detailColumn; property: "opacity"
                            from: 0.62; to: 1; duration: 160; easing.type: Easing.OutCubic
                        }
                    }
                }
            }
            Text {
                id: exportLabel
                Layout.fillWidth: true; visible: root.exportPath !== ""
                text: "Saved: " + root.exportPath; color: root.accent
                font.pixelSize: 11; elide: Text.ElideMiddle; textFormat: Text.PlainText
                HoverHandler { id: exportHover }
                ToolTip.visible: exportHover.hovered; ToolTip.text: root.exportPath
            }
            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true; elide: Text.ElideRight
                    text: root.nativeColors ? "Ryoku palette" : "Qt palette · Ryoku colors unavailable"
                    color: root.mutedInk; font.pixelSize: 11
                }
                Text {
                    text: root.report ? "Last check: " + new Date(root.report.timestamp).toLocaleTimeString(Qt.locale(), "hh:mm") : ""
                    color: root.mutedInk; font.pixelSize: 11
                }
            }
        }
    }
}
