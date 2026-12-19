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

    function bandEnergy(start, end) {
        if (!magnitudes || magnitudes.length === 0) return 0
        let sum = 0
        const last = Math.min(end, magnitudes.length)
        for (let i = start; i < last; ++i)
            sum += Math.max(0, Math.min(1, magnitudes[i] || 0))
        return last > start ? sum / (last - start) : 0
    }

    Timer {
        interval: 33
        repeat: true
        running: root.visible
        onTriggered: {
            root.phase += 0.025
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
            if (width <= 0 || height <= 0) return
            const bass = root.bandEnergy(0, 9)
            const mids = root.bandEnergy(9, 29)
            const highs = root.bandEnergy(29, 48)
            const cx = width * 0.5
            const cy = height * 0.5
            const base = Math.min(width, height) * (0.19 + bass * 0.12 * root.strength)
            const layers = 4
            ctx.lineJoin = "round"
            for (let layer = layers - 1; layer >= 0; --layer) {
                const scale = 1 + layer * 0.115
                const points = 100
                ctx.beginPath()
                for (let i = 0; i <= points; ++i) {
                    const angle = i / points * Math.PI * 2
                    const a = Math.sin(angle * 3 + root.phase * (0.8 + layer * 0.07))
                    const b = Math.sin(angle * 5 - root.phase * 0.63 + layer * 0.8)
                    const c = Math.sin(angle * 9 + root.phase * 0.42)
                    const audioShape = (a * bass * 0.19 + b * mids * 0.13 + c * highs * 0.055) * root.strength
                    const radius = base * scale * (1 + audioShape)
                    const x = cx + Math.cos(angle) * radius * (1 + 0.13 * Math.sin(root.phase * 0.31 + layer))
                    const y = cy + Math.sin(angle) * radius * (0.72 + 0.08 * Math.cos(root.phase * 0.27 + layer))
                    if (i === 0) ctx.moveTo(x, y)
                    else ctx.lineTo(x, y)
                }
                ctx.closePath()
                const color = ColorUtils.colorAt(layer / (layers - 1), root.colorMode, root.visualColor, root.colorPalette, root.colorPhase).toString()
                ctx.strokeStyle = color
                ctx.globalAlpha = 0.16 + (layers - layer) * 0.105
                ctx.lineWidth = 2 + layer * 1.1
                ctx.shadowColor = color
                ctx.shadowBlur = 8 + layer * 3 + highs * 14
                ctx.stroke()
            }
            const pulseRadius = base * (0.28 + bass * 0.3 * root.strength)
            ctx.beginPath()
            ctx.arc(cx, cy, pulseRadius, 0, Math.PI * 2)
            ctx.strokeStyle = ColorUtils.colorAt(0.5, root.colorMode, root.visualColor, root.colorPalette, root.colorPhase).toString()
            ctx.globalAlpha = 0.18 + bass * 0.55
            ctx.lineWidth = 1.5 + bass * 5
            ctx.shadowBlur = 14 + bass * 20
            ctx.stroke()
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
