import QtQuick
import QtQuick.Window
import "components"

Window {
    id: root

    width: 1280
    height: 720
    minimumWidth: 960
    minimumHeight: 540
    visible: true
    title: qsTr("Kaleido Player")
    color: "#090812"
    flags: Qt.Window | Qt.FramelessWindowHint
    focus: true

    SpectrumVisualizer {
        anchors.fill: parent
        magnitudes: AudioEngine.spectrum
    }

    DropArea {
        anchors.fill: parent
        onDropped: function(drop) {
            if (drop.hasUrls && drop.urls.length > 0)
                AudioEngine.load(drop.urls[0])
        }
    }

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
        }
    }

    // Window remains undecorated. A strict 16:9 resize policy depends on the compositor
    // and is intentionally not claimed until verified on KDE Plasma Wayland and X11.
}
