import QtQuick
import "ColorUtils.js" as ColorUtils

Item {
    id: root
    property var magnitudes: []
    property real strength: 0.85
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
            const count = root.magnitudes.length
            if (!count) return
            const cx = width / 2
            const cy = height / 2
            const base = Math.min(width, height) * 0.19
            const maxLen = Math.min(width, height) * 0.28 * root.strength
            ctx.lineCap = "round"
            for (let i = 0; i < count; ++i) {
                const value = Math.max(0, Math.min(1, root.magnitudes[i] || 0))
                const angle = (i / count) * Math.PI * 2 - Math.PI / 2
                const outer = base + Math.max(2, value * maxLen)
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(angle) * base, cy + Math.sin(angle) * base)
                ctx.lineTo(cx + Math.cos(angle) * outer, cy + Math.sin(angle) * outer)
                ctx.strokeStyle = ColorUtils.colorAt(i / count, root.colorMode, root.visualColor, root.colorPalette, root.colorPhase).toString()
                ctx.globalAlpha = 0.35 + value * 0.65
                ctx.lineWidth = Math.max(2, Math.min(8, width / count * 0.55))
                ctx.stroke()
            }
            ctx.globalAlpha = 1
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
