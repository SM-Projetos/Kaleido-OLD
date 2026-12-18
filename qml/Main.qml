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
    color: "#000000"
    flags: Qt.Window | Qt.FramelessWindowHint

    // Keep the visual composition at 16:9 inside the available window area.
    // On ultrawide displays, the unused horizontal space remains black.
    Item {
        id: visualCanvas

        width: Math.min(root.width, root.height * 16 / 9)
        height: Math.min(root.height, root.width * 9 / 16)
        anchors.centerIn: parent

        Rectangle {
            anchors.fill: parent
            color: "#090812"
        }

        SpectrumVisualizer {
            anchors.fill: parent
            magnitudes: AudioEngine.spectrum
        }
    }

    // Keyboard handling belongs to an Item, not the Window object.
    // Keep it over the full window so the shortcuts work regardless of canvas size.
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
            }
        }
    }

    // Drag-and-drop remains available across the entire window.
    DropArea {
        anchors.fill: parent
        onDropped: function(drop) {
            if (drop.hasUrls && drop.urls.length > 0) {
                AudioEngine.load(drop.urls[0])
                drop.accepted = true
            }
        }
    }
}
