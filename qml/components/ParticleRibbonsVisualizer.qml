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
    property int ribbonCount: 7
    property int particlesPerRibbon: 16

    function energyAt(index) {
        if (!magnitudes || magnitudes.length === 0) return 0
        return Math.max(0, Math.min(1, magnitudes[index % magnitudes.length] || 0))
    }

    Timer {
        interval: 33
        repeat: true
        running: root.visible
        onTriggered: {
            root.phase += 0.06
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
            if (width <= 0 || height <= 0 || root.magnitudes.length === 0) return
            const bass = root.energyAt(2)
            const mids = root.energyAt(16)
            const highs = root.energyAt(37)
            const span = Math.min(width, height)
            const drift = root.phase * (0.45 + bass * 1.8)
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            for (let ribbon = 0; ribbon < root.ribbonCount; ++ribbon) {
                const lane = (ribbon + 0.5) / root.ribbonCount
                const centerY = height * (0.18 + lane * 0.64)
                const amplitude = span * (0.035 + mids * 0.12) * root.strength
                const phaseOffset = ribbon * 1.37
                const color = ColorUtils.colorAt(lane, root.colorMode, root.visualColor, root.colorPalette, root.colorPhase).toString()
                const particleColors = []
                for (let colorIndex = 0; colorIndex < 8; ++colorIndex)
                    particleColors.push(ColorUtils.colorAt((colorIndex / 7 + lane) / 2, root.colorMode, root.visualColor, root.colorPalette, root.colorPhase).toString())
                ctx.beginPath()
                for (let step = 0; step <= 48; ++step) {
                    const t = step / 48
                    const x = t * width
                    const y = centerY
                        + Math.sin(t * Math.PI * 2.2 + drift + phaseOffset) * amplitude
                        + Math.sin(t * Math.PI * 5.1 - drift * 0.7 + phaseOffset * 0.6) * amplitude * 0.32
                    if (step === 0) ctx.moveTo(x, y)
                    else ctx.lineTo(x, y)
                }
                ctx.strokeStyle = color
                ctx.globalAlpha = 0.10 + mids * 0.22
                ctx.lineWidth = 1.1 + bass * 2.2
                ctx.shadowColor = color
                ctx.shadowBlur = 5 + highs * 12
                ctx.stroke()
                for (let particle = 0; particle < root.particlesPerRibbon; ++particle) {
                    const seed = particle * 0.61803398875 + ribbon * 0.173
                    const energy = root.energyAt((particle * 3 + ribbon * 7) % root.magnitudes.length)
                    const speed = 0.12 + energy * 0.25
                    const t = ((seed + root.phase * speed) % 1 + 1) % 1
                    const x = t * width
                    const y = centerY
                        + Math.sin(t * Math.PI * 2.2 + drift + phaseOffset) * amplitude
                        + Math.sin(t * Math.PI * 5.1 - drift * 0.7 + phaseOffset * 0.6) * amplitude * 0.32
                    const localEnergy = root.energyAt((particle * 5 + ribbon * 11) % root.magnitudes.length)
                    const radius = 0.8 + localEnergy * (1.2 + highs * 2.6) * root.strength
                    ctx.beginPath()
                    ctx.arc(x, y, radius, 0, Math.PI * 2)
                    ctx.globalAlpha = 0.25 + localEnergy * 0.65
                    ctx.fillStyle = particleColors[Math.min(7, Math.floor(particle / root.particlesPerRibbon * 8))]
                    ctx.shadowBlur = 0
                    ctx.fill()
                }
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
