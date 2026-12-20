import QtQuick
import shell.services as RyokuServices

Item {
    id: root

    property string kind: "volume"
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    readonly property string placement: "bottom"
    property real reveal: shown ? 1 : 0

    readonly property bool silenced:
        kind !== "brightness" && muted

    readonly property real fraction:
        Math.max(0, Math.min(1,
            value / Math.max(0.01, maxValue)))

    readonly property string heading:
        kind === "brightness" ? "Brightness" :
        kind === "mic" ? "Microphone" : "Volume"

    implicitWidth: Math.ceil(340 * us)
    implicitHeight: Math.ceil(76 * us)

    Behavior on reveal {
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }
    }

    QtObject {
        id: colors

        readonly property color window:
            RyokuServices.Theme.surface

        readonly property color windowText:
            RyokuServices.Theme.onSurface

        readonly property color highlight:
            RyokuServices.Theme.primary
    }

    Rectangle {
        id: glass

        anchors.fill: parent
        radius: height / 2
        opacity: root.reveal
        scale: 0.94 + 0.06 * root.reveal

        border.width: 1
        border.color: Qt.rgba(
            colors.highlight.r,
            colors.highlight.g,
            colors.highlight.b,
            0.60
        )

        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.rgba(
                    Math.min(1, colors.window.r + 0.13),
                    Math.min(1, colors.window.g + 0.13),
                    Math.min(1, colors.window.b + 0.13),
                    0.93
                )
            }

            GradientStop {
                position: 1
                color: Qt.rgba(
                    colors.window.r,
                    colors.window.g,
                    colors.window.b,
                    0.90
                )
            }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: height / 2
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
        }

        Rectangle {
            id: iconDisc

            anchors.left: parent.left
            anchors.leftMargin: 13 * root.us
            anchors.verticalCenter: parent.verticalCenter

            width: 46 * root.us
            height: width
            radius: width / 2

            color: Qt.rgba(
                colors.highlight.r,
                colors.highlight.g,
                colors.highlight.b,
                0.17
            )
            border.width: 1
            border.color: Qt.rgba(
                colors.highlight.r,
                colors.highlight.g,
                colors.highlight.b,
                0.38
            )

            Canvas {
                id: symbol

                anchors.centerIn: parent
                width: 25 * root.us
                height: width

                property color ink: colors.highlight
                property string iconKind: root.kind
                property bool silent: root.silenced
                property real level: root.value

                onInkChanged: requestPaint()
                onIconKindChanged: requestPaint()
                onSilentChanged: requestPaint()
                onLevelChanged: requestPaint()

                onPaint: {
                    const ctx = getContext("2d")

                    ctx.clearRect(0, 0, width, height)
                    ctx.save()
                    ctx.scale(width / 24, height / 24)
                    ctx.strokeStyle = ink
                    ctx.fillStyle = ink
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"

                    function line(x1, y1, x2, y2) {
                        ctx.beginPath()
                        ctx.moveTo(x1, y1)
                        ctx.lineTo(x2, y2)
                        ctx.stroke()
                    }

                    if (iconKind === "brightness") {
                        ctx.beginPath()
                        ctx.arc(12, 12, 4.5, 0, Math.PI * 2)
                        ctx.stroke()

                        for (let i = 0; i < 8; i++) {
                            const a = i * Math.PI / 4

                            line(
                                12 + Math.cos(a) * 8,
                                12 + Math.sin(a) * 8,
                                12 + Math.cos(a) * 10,
                                12 + Math.sin(a) * 10
                            )
                        }
                    } else if (iconKind === "mic") {
                        ctx.beginPath()
                        ctx.arc(12, 6, 3, Math.PI, 0)
                        ctx.lineTo(15, 12)
                        ctx.arc(12, 12, 3, 0, Math.PI)
                        ctx.closePath()
                        ctx.stroke()

                        ctx.beginPath()
                        ctx.arc(12, 12, 6, 0, Math.PI)
                        ctx.stroke()

                        line(12, 18, 12, 22)
                        line(9, 22, 15, 22)

                        if (silent)
                            line(3, 3, 21, 21)
                    } else {
                        ctx.beginPath()
                        ctx.moveTo(3, 9)
                        ctx.lineTo(7, 9)
                        ctx.lineTo(12, 5)
                        ctx.lineTo(12, 19)
                        ctx.lineTo(7, 15)
                        ctx.lineTo(3, 15)
                        ctx.closePath()
                        ctx.stroke()

                        if (silent) {
                            line(16, 9, 21, 15)
                            line(21, 9, 16, 15)
                        } else {
                            ctx.beginPath()
                            ctx.arc(12, 12, 5,
                                -Math.PI / 4, Math.PI / 4)
                            ctx.stroke()

                            if (level > 0.33) {
                                ctx.beginPath()
                                ctx.arc(12, 12, 9,
                                    -Math.PI / 4, Math.PI / 4)
                                ctx.stroke()
                            }
                        }
                    }

                    ctx.restore()
                }
            }
        }

        Text {
            anchors.left: iconDisc.right
            anchors.leftMargin: 13 * root.us
            anchors.top: parent.top
            anchors.topMargin: 15 * root.us

            text: root.heading
            font.pixelSize: 13 * root.us
            font.weight: Font.Medium
            color: colors.windowText
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 20 * root.us
            anchors.top: parent.top
            anchors.topMargin: 12 * root.us

            text: root.silenced ? "Muted" :
                Math.round(root.value * 100) + "%"

            color: colors.highlight
            font.pixelSize: 22 * root.us
            font.weight: Font.DemiBold
        }

        Rectangle {
            id: track

            anchors.left: iconDisc.right
            anchors.leftMargin: 13 * root.us
            anchors.right: parent.right
            anchors.rightMargin: 20 * root.us
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 19 * root.us

            height: 8 * root.us
            radius: height / 2
            color: Qt.rgba(1, 1, 1, 0.15)
            clip: true

            Rectangle {
                height: parent.height
                width: parent.width *
                    (root.silenced ? 0 : root.fraction)
                radius: height / 2

                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: Qt.lighter(colors.highlight, 1.15)
                    }

                    GradientStop {
                        position: 1
                        color: colors.highlight
                    }
                }

                Behavior on width {
                    NumberAnimation {
                        duration: 160
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Rectangle {
                visible: root.maxValue > 1
                x: parent.width / Math.max(1, root.maxValue)
                width: 1
                height: parent.height
                color: colors.windowText
                opacity: 0.65
            }
        }
    }
}
