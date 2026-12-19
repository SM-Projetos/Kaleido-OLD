.pragma library

function clamp(value, minValue, maxValue) {
    return Math.max(minValue, Math.min(maxValue, value))
}

function colorAt(position, mode, solidColor, palette, phase) {
    const colors = palette && palette.length ? palette : ["#a78bfa", "#22d3ee"]
    const p = ((position % 1) + 1) % 1

    if (mode === "rgbCycle") {
        const hue = ((p + (phase || 0)) % 1 + 1) % 1
        return Qt.hsva(hue, 0.88, 1.0, 1.0)
    }

    if (mode === "multiColor") {
        const index = Math.min(colors.length - 1, Math.floor(p * colors.length))
        return Qt.color(colors[index])
    }

    if (mode === "gradient") {
        if (colors.length === 1)
            return Qt.color(colors[0])
        const scaled = p * (colors.length - 1)
        const index = Math.min(colors.length - 2, Math.floor(scaled))
        const t = scaled - index
        const a = Qt.color(colors[index])
        const b = Qt.color(colors[index + 1])
        return Qt.rgba(a.r + (b.r - a.r) * t,
                       a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t,
                       a.a + (b.a - a.a) * t)
    }

    return Qt.color(solidColor)
}

function canvasGradient(ctx, x1, y1, x2, y2, mode, solidColor, palette, phase) {
    const gradient = ctx.createLinearGradient(x1, y1, x2, y2)
    const stops = 32
    for (let i = 0; i <= stops; ++i) {
        const p = i / stops
        gradient.addColorStop(p, colorAt(p, mode, solidColor, palette, phase).toString())
    }
    return gradient
}
