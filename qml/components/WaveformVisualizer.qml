import QtQuick
import "ColorUtils.js" as ColorUtils

Item {
    id: root
    property var samples: []
    property real strength: 1.0
    property color visualColor: "#a78bfa"
    property string colorMode: "solid"
    property var colorPalette: ["#ff3b30", "#ffcc00", "#34c759"]
    property real colorPhase: 0

    Canvas {
        id: canvas
        anchors.fill: parent
        renderTarget: Canvas.Image
        renderStrategy: Canvas.Threaded
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const count = root.samples.length
            if (count < 2) return
            const mid = height * 0.5
            const amp = height * 0.44 * root.strength
            const stroke = ColorUtils.canvasGradient(ctx, 0, mid, width, mid, root.colorMode, root.visualColor, root.colorPalette, root.colorPhase)
            ctx.beginPath()
            for (let i = 0; i < count; ++i) {
                const x = (i / (count - 1)) * width
                const sample = Math.max(-1, Math.min(1, root.samples[i] || 0))
                const y = mid - sample * amp
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.lineTo(width, mid)
            ctx.lineTo(0, mid)
            ctx.closePath()
            ctx.fillStyle = stroke
            ctx.globalAlpha = 0.22
            ctx.fill()
            ctx.globalAlpha = 0.9
            ctx.strokeStyle = stroke
            ctx.lineWidth = Math.max(2, height * 0.003)
            ctx.beginPath()
            for (let i = 0; i < count; ++i) {
                const x = (i / (count - 1)) * width
                const sample = Math.max(-1, Math.min(1, root.samples[i] || 0))
                const y = mid - sample * amp
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.stroke()
            ctx.globalAlpha = 1
        }
    }
    onSamplesChanged: if (root.visible) canvas.requestPaint()
    onStrengthChanged: canvas.requestPaint()
    onVisualColorChanged: canvas.requestPaint()
    onColorModeChanged: canvas.requestPaint()
    onColorPaletteChanged: canvas.requestPaint()
    onColorPhaseChanged: canvas.requestPaint()
    onVisibleChanged: if (visible) canvas.requestPaint()
}
