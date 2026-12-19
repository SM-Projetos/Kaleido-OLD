import QtQuick

Item {
    property var magnitudes: []
    property real strength: 0.85
    property color visualColor: "#a78bfa"
    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const count = magnitudes.length
            if (!count) return
            const cx = width / 2
            const cy = height / 2
            const base = Math.min(width, height) * 0.19
            const maxLen = Math.min(width, height) * 0.28 * strength
            ctx.lineCap = "round"
            for (let i = 0; i < count; ++i) {
                const value = Math.max(0, Math.min(1, magnitudes[i] || 0))
                const angle = (i / count) * Math.PI * 2 - Math.PI / 2
                const inner = base
                const outer = base + Math.max(2, value * maxLen)
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(angle) * inner, cy + Math.sin(angle) * inner)
                ctx.lineTo(cx + Math.cos(angle) * outer, cy + Math.sin(angle) * outer)
                ctx.strokeStyle = visualColor
                ctx.globalAlpha = 0.35 + value * 0.65
                ctx.lineWidth = Math.max(2, Math.min(8, width / count * 0.55))
                ctx.stroke()
            }
            ctx.globalAlpha = 1
        }
    }
    onMagnitudesChanged: canvas.requestPaint()
    onStrengthChanged: canvas.requestPaint()
    onVisualColorChanged: canvas.requestPaint()
}
