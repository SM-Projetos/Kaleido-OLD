import QtQuick
import "ColorUtils.js" as ColorUtils

Item {
    id: root
    property var magnitudes: []
    property real strength: 1.0
    property color visualColor: "#a78bfa"
    property string colorMode: "solid"
    property var colorPalette: ["#ff3b30", "#ffcc00", "#34c759"]
    property real colorPhase: 0
    property real phase: 0

    Timer {
        interval: 33
        repeat: true
        running: root.visible
        onTriggered: {
            root.phase += 0.035
            canvas.requestPaint()
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        renderTarget: Canvas.Image
        renderStrategy: Canvas.Threaded
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (root.magnitudes.length < 2) return
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            for (let lane = 0; lane < 6; ++lane) {
                ctx.beginPath()
                const laneOffset = (lane - 2.5) * height * 0.055
                for (let step = 0; step <= 100; ++step) {
                    const t = step / 100
                    const x = t * width
                    const band = Math.min(root.magnitudes.length - 1, Math.floor(t * (root.magnitudes.length - 1)))
                    const energy = Math.max(0, Math.min(1, root.magnitudes[band] || 0))
                    const waveA = Math.sin(t * Math.PI * 3.2 + root.phase + lane * 0.72)
                    const waveB = Math.sin(t * Math.PI * 7.0 - root.phase * 0.67 + lane * 0.41)
                    const y = height * 0.5 + laneOffset + waveA * height * 0.12 + waveB * height * 0.055 + (energy - 0.12) * height * 0.18 * root.strength
                    if (step === 0) ctx.moveTo(x, y)
                    else ctx.lineTo(x, y)
                }
                const color = ColorUtils.colorAt(lane / 5, root.colorMode, root.visualColor, root.colorPalette, root.colorPhase).toString()
                ctx.strokeStyle = color
                ctx.globalAlpha = 0.18 + lane * 0.075
                ctx.lineWidth = 1.4 + lane * 0.45 + root.strength * 0.8
                ctx.shadowColor = color
                ctx.shadowBlur = 7 + lane * 2
                ctx.stroke()
            }
            ctx.globalAlpha = 1
            ctx.shadowBlur = 0
        }
    }
    onMagnitudesChanged: if (root.visible) canvas.requestPaint()
    onStrengthChanged: canvas.requestPaint()
    onVisualColorChanged: canvas.requestPaint()
    onColorModeChanged: canvas.requestPaint()
    onColorPaletteChanged: canvas.requestPaint()
    onColorPhaseChanged: canvas.requestPaint()
    onVisibleChanged: if (visible) canvas.requestPaint()
}
