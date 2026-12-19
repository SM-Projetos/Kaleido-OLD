import QtQuick
import QtQuick.Window
import "components"

Window {
    id: root
    width: 1920
    height: 1080
    minimumWidth: 960
    minimumHeight: 540
    visible: true
    title: qsTr("Kaleido Player")
    color: "#090812"
    flags: Qt.Window | Qt.FramelessWindowHint

    SpectrumVisualizer {
        anchors.fill: parent
        magnitudes: AudioEngine.spectrum
        opacity: 0.28
    }

    Row {
        anchors.fill: parent
        anchors.margins: Math.min(root.width, root.height) * 0.055
        spacing: root.width * 0.045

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

    DropArea {
        anchors.fill: parent
        onDropped: function(drop) {
            if (!drop.hasUrls || drop.urls.length === 0)
                return

            // Load audio first so companion files override its embedded art/lyrics
            // regardless of the order in which the desktop supplies dropped URLs.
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
