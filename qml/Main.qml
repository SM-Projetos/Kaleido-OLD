import QtQuick
import QtQuick.Window
import "components"

Window {
    id: root
    readonly property real pixelScale: Screen.devicePixelRatio > 0 ? Screen.devicePixelRatio : 1.0
    width: Math.round(1920 / root.pixelScale)
    height: Math.round(1080 / root.pixelScale)
    minimumWidth: Math.round(1920 / root.pixelScale)
    minimumHeight: Math.round(1080 / root.pixelScale)
    maximumWidth: Math.round(1920 / root.pixelScale)
    maximumHeight: Math.round(1080 / root.pixelScale)
    visible: true
    title: qsTr("Kaleido Player")
    color: "#090812"
    flags: Qt.Window | Qt.FramelessWindowHint

    property int visualizerMode: 0
    property bool settingsVisible: false
    property bool fullScreenVisual: false
    property real visualStrength: 1.0
    property color visualColor: "#a78bfa"
    property string colorMode: "solid"
    property var colorPalette: ["#ff3b30", "#ffcc00", "#34c759"]
    property real colorSpeed: 0.18
    property real colorPhase: 0

    Timer {
        interval: 33
        repeat: true
        running: root.colorMode === "rgbCycle"
        onTriggered: root.colorPhase = (root.colorPhase + root.colorSpeed * interval / 1000) % 1
    }

    Loader {
        id: activeVisualizer
        anchors.fill: parent
        sourceComponent: {
            switch (root.visualizerMode) {
            case 0: return spectrumVisualizerComponent
            case 1: return radialVisualizerComponent
            case 2: return waveformVisualizerComponent
            case 3: return organicFlowVisualizerComponent
            case 4: return liquidPulseVisualizerComponent
            case 5: return particleRibbonsVisualizerComponent
            default: return spectrumVisualizerComponent
            }
        }
    }

    Component {
        id: spectrumVisualizerComponent
        SpectrumVisualizer {
            anchors.fill: parent
            magnitudes: AudioEngine.spectrum
            strength: root.visualStrength
            visualColor: root.visualColor
            colorMode: root.colorMode
            colorPalette: root.colorPalette
            colorPhase: root.colorPhase
            opacity: root.fullScreenVisual ? 0.88 : 0.28
        }
    }

    Component {
        id: radialVisualizerComponent
        RadialVisualizer {
            anchors.fill: parent
            magnitudes: AudioEngine.spectrum
            strength: root.visualStrength
            visualColor: root.visualColor
            colorMode: root.colorMode
            colorPalette: root.colorPalette
            colorPhase: root.colorPhase
            opacity: root.fullScreenVisual ? 0.88 : 0.35
        }
    }

    Component {
        id: waveformVisualizerComponent
        WaveformVisualizer {
            anchors.fill: parent
            samples: AudioEngine.waveform
            strength: root.visualStrength
            visualColor: root.visualColor
            colorMode: root.colorMode
            colorPalette: root.colorPalette
            colorPhase: root.colorPhase
            opacity: root.fullScreenVisual ? 0.88 : 0.35
        }
    }

    Component {
        id: organicFlowVisualizerComponent
        OrganicFlowVisualizer {
            anchors.fill: parent
            magnitudes: AudioEngine.spectrum
            strength: root.visualStrength
            visualColor: root.visualColor
            colorMode: root.colorMode
            colorPalette: root.colorPalette
            colorPhase: root.colorPhase
            opacity: root.fullScreenVisual ? 0.88 : 0.35
        }
    }

    Component {
        id: liquidPulseVisualizerComponent
        LiquidPulseVisualizer {
            anchors.fill: parent
            magnitudes: AudioEngine.spectrum
            strength: root.visualStrength
            visualColor: root.visualColor
            colorMode: root.colorMode
            colorPalette: root.colorPalette
            colorPhase: root.colorPhase
            opacity: root.fullScreenVisual ? 0.88 : 0.35
        }
    }

    Component {
        id: particleRibbonsVisualizerComponent
        ParticleRibbonsVisualizer {
            anchors.fill: parent
            magnitudes: AudioEngine.spectrum
            strength: root.visualStrength
            visualColor: root.visualColor
            colorMode: root.colorMode
            colorPalette: root.colorPalette
            colorPhase: root.colorPhase
            opacity: root.fullScreenVisual ? 0.88 : 0.35
        }
    }

    Row {
        anchors.fill: parent
        anchors.margins: Math.min(root.width, root.height) * 0.055
        spacing: root.width * 0.045
        visible: !root.fullScreenVisual

        Item {
            width: parent.width * 0.34
            height: parent.height

            Image {
                id: albumCover
                anchors.centerIn: parent
                width: Math.min(parent.width * 0.82, parent.height * 0.78)
                height: width
                source: AudioEngine.coverData
                fillMode: Image.PreserveAspectFit
                smooth: true
                visible: status === Image.Ready
            }

            Rectangle {
                anchors.centerIn: parent
                width: albumCover.width
                height: albumCover.height
                color: "#171326"
                radius: 4
                opacity: 0.6
                visible: albumCover.status !== Image.Ready
            }
        }

        Item {
            width: parent.width * 0.61
            height: parent.height
            clip: true

            ListView {
                id: lyricView
                anchors.fill: parent
                model: AudioEngine.lyricLines
                clip: true
                spacing: height * 0.018
                currentIndex: AudioEngine.currentLyricIndex
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: height * 0.40
                preferredHighlightEnd: height * 0.60
                highlightMoveDuration: 420
                interactive: false
                delegate: Text {
                    required property var modelData
                    required property int index
                    width: lyricView.width
                    text: modelData.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    wrapMode: Text.Wrap
                    font.family: "sans-serif"
                    font.pixelSize: Math.max(22, Math.min(42, root.height * 0.038))
                    font.weight: index === AudioEngine.currentLyricIndex ? Font.DemiBold : Font.Normal
                    color: index === AudioEngine.currentLyricIndex ? "#f4efff" : "#a8a1bd"
                    opacity: AudioEngine.currentLyricIndex < 0 ? 0.75 : Math.max(0.20, 1.0 - Math.abs(index - AudioEngine.currentLyricIndex) * 0.22)
                    height: Math.max(contentHeight, root.height * 0.045)
                    Behavior on opacity { NumberAnimation { duration: 250 } }
                }
            }
        }
    }

    SettingsWindow {
        id: settingsWindow
        mainWindow: root
        visible: root.settingsVisible
        selectedMode: root.visualizerMode
        fullScreenVisual: root.fullScreenVisual
        visualStrength: root.visualStrength
        visualColor: root.visualColor
        colorMode: root.colorMode
        colorPalette: root.colorPalette
        colorSpeed: root.colorSpeed
        onColorSelected: function(color) { root.visualColor = color }
        onColorModeSelected: function(mode) { root.colorMode = mode }
        onPaletteSelected: function(palette) { root.colorPalette = palette }
        onColorSpeedEdited: function(value) { root.colorSpeed = value }
        onModeSelected: function(mode) { root.visualizerMode = mode }
        onFullScreenToggled: function(enabled) { root.fullScreenVisual = enabled }
        onStrengthChanged: function(value) { root.visualStrength = value }
        onVisibleChanged: {
            if (!visible)
                root.settingsVisible = false
        }
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Space) {
                AudioEngine.togglePlayback()
                event.accepted = true
            } else if (event.key === Qt.Key_Right) {
                AudioEngine.seekBy(5000)
                event.accepted = true
            } else if (event.key === Qt.Key_Left) {
                AudioEngine.seekBy(-5000)
                event.accepted = true
            } else if (event.key === Qt.Key_V && (event.modifiers & Qt.ShiftModifier)) {
                root.visualizerMode = (root.visualizerMode + 5) % 6
                event.accepted = true
            } else if (event.key === Qt.Key_V) {
                root.visualizerMode = (root.visualizerMode + 1) % 6
                event.accepted = true
            } else if (event.key === Qt.Key_C) {
                root.settingsVisible = !root.settingsVisible
                event.accepted = true
            } else if (event.key === Qt.Key_Escape && root.settingsVisible) {
                root.settingsVisible = false
                event.accepted = true
            }
        }
    }

    DropArea {
        anchors.fill: parent
        onDropped: function(drop) {
            if (!drop.hasUrls || drop.urls.length === 0)
                return

            for (let i = 0; i < drop.urls.length; ++i) {
                const path = drop.urls[i].toString().toLowerCase()
                if (path.endsWith(".mp3") || path.endsWith(".flac") || path.endsWith(".wav") ||
                    path.endsWith(".ogg") || path.endsWith(".opus") || path.endsWith(".m4a") ||
                    path.endsWith(".mp4") || path.endsWith(".aac") || path.endsWith(".wma") ||
                    path.endsWith(".aiff")) {
                    AudioEngine.load(drop.urls[i])
                }
            }
            for (let i = 0; i < drop.urls.length; ++i) {
                const url = drop.urls[i]
                const path = url.toString().toLowerCase()
                if (path.endsWith(".jpg") || path.endsWith(".jpeg") ||
                    path.endsWith(".png") || path.endsWith(".webp") || path.endsWith(".bmp")) {
                    AudioEngine.loadCover(url)
                } else if (path.endsWith(".lrc") || path.endsWith(".txt")) {
                    AudioEngine.loadLyrics(url)
                }
            }
            drop.accepted = true
        }
    }
}
