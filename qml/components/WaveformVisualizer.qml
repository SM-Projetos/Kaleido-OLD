import QtQuick

Item {
    property var samples: []
    property real strength: 1.0
    property color visualColor: "#a78bfa"
    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const count = samples.length
            if (count < 2) return
            const mid = height * 0.5
            const amp = height * 0.44 * strength
            ctx.beginPath()
            for (let i = 0; i < count; ++i) {
                const x = (i / (count - 1)) * width
                const sample = Math.max(-1, Math.min(1, samples[i] || 0))
                const y = mid - sample * amp
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.lineTo(width, mid)
            ctx.lineTo(0, mid)
            ctx.closePath()
            ctx.fillStyle = visualColor
            ctx.globalAlpha = 0.22
            ctx.fill()
            ctx.globalAlpha = 0.9
            ctx.strokeStyle = visualColor
            ctx.lineWidth = Math.max(2, height * 0.003)
            ctx.beginPath()
            for (let i = 0; i < count; ++i) {
                const x = (i / (count - 1)) * width
                const sample = Math.max(-1, Math.min(1, samples[i] || 0))
                const y = mid - sample * amp
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.stroke()
            ctx.globalAlpha = 1
        }
    }
    onSamplesChanged: canvas.requestPaint()
    onStrengthChanged: canvas.requestPaint()
    onVisualColorChanged: canvas.requestPaint()
}
