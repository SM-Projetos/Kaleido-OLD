import QtQuick

Item {
    property var magnitudes: []
    property real strength: 1.0
    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const count = magnitudes.length
            if (count < 2) return
            const mid = height * 0.5
            const amp = height * 0.42 * strength
            ctx.beginPath()
            for (let i = 0; i < count; ++i) {
                const x = (i / (count - 1)) * width
                const v = Math.max(0, Math.min(1, magnitudes[i] || 0))
                const y = mid - (v * amp)
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            for (let i = count - 1; i >= 0; --i) {
                const x = (i / (count - 1)) * width
                const v = Math.max(0, Math.min(1, magnitudes[i] || 0))
                ctx.lineTo(x, mid + v * amp)
            }
            ctx.closePath()
            ctx.fillStyle = "#a78bfa"
            ctx.globalAlpha = 0.24
            ctx.fill()
            ctx.globalAlpha = 0.85
            ctx.strokeStyle = "#c4b5fd"
            ctx.lineWidth = Math.max(2, height * 0.003)
            ctx.beginPath()
            for (let i = 0; i < count; ++i) {
                const x = (i / (count - 1)) * width
                const v = Math.max(0, Math.min(1, magnitudes[i] || 0))
                const y = mid - v * amp
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.stroke()
            ctx.beginPath()
            for (let i = 0; i < count; ++i) {
                const x = (i / (count - 1)) * width
                const v = Math.max(0, Math.min(1, magnitudes[i] || 0))
                const y = mid + v * amp
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.stroke()
            ctx.globalAlpha = 1
        }
    }
    onMagnitudesChanged: canvas.requestPaint()
    onStrengthChanged: canvas.requestPaint()
}
