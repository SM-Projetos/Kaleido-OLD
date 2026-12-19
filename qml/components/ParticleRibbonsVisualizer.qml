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
 property real bass: magnitudes.length > 0 ? Math.max(0, Math.min(1, magnitudes[2] || 0)) : 0
 property real mids: magnitudes.length > 16 ? Math.max(0, Math.min(1, magnitudes[16] || 0)) : 0
 property real highs: magnitudes.length > 37 ? Math.max(0, Math.min(1, magnitudes[37] || 0)) : 0
 property color colorA: ColorUtils.colorAt(0.12, colorMode, visualColor, colorPalette, colorPhase)
 property color colorB: ColorUtils.colorAt(0.52, colorMode, visualColor, colorPalette, colorPhase)
 property color colorC: ColorUtils.colorAt(0.88, colorMode, visualColor, colorPalette, colorPhase)
 Timer { interval: 16; repeat: true; running: root.visible; onTriggered: root.phase += 0.035 }
 ShaderEffect {
  anchors.fill: parent
  property real phase: root.phase
  property real strength: root.strength
  property real bass: root.bass
  property real mids: root.mids
  property real highs: root.highs
  property color colorA: root.colorA
  property color colorB: root.colorB
  property color colorC: root.colorC
  fragmentShader: "qrc:/shaders/particleribbons.frag.qsb"
 }
}
