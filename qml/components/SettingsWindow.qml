import QtQuick
import QtQuick.Window

Window {
    id: root
    width: 520
    height: 640
    minimumWidth: 440
    minimumHeight: 520
    visible: false
    title: qsTr("Kaleido — Configurações")
    color: "#171326"
    flags: Qt.Window
    modality: Qt.NonModal
    transientParent: mainWindow

    property Window mainWindow
    property int selectedMode: 0
    property bool fullScreenVisual: false
    property real visualStrength: 1.0
    property color visualColor: "#a78bfa"
    signal modeSelected(int mode)
    signal fullScreenToggled(bool enabled)
    signal strengthChanged(real value)
    signal colorSelected(color value)

    function selectMode(mode) { modeSelected(mode) }
    function selectColor(value) { colorSelected(value) }
    function setStrengthAt(x, availableWidth) {
        if (availableWidth <= 0) return
        strengthChanged(Math.max(0.2, Math.min(1.5, x / availableWidth * 1.5)))
    }

    Flickable {
        id: settingsScroll
        anchors.fill: parent
        contentWidth: width
        contentHeight: settingsContent.implicitHeight + 48
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: settingsContent
            x: 24
            y: 24
            width: settingsScroll.width - 48
            spacing: 16

            Text {
                text: "Visualização"
                color: "#f4efff"
                font.pixelSize: 26
                font.bold: true
            }
            Text {
                text: "Escolha um visualizador. A alteração aparece na janela principal imediatamente."
                color: "#aaa1bd"
                font.pixelSize: 14
                wrapMode: Text.Wrap
                width: parent.width
            }
            Repeater {
                model: ["Spectrum Bars", "Radial Spectrum", "Waveform", "Organic Flow", "Liquid Pulse", "Particle Ribbons"]
                delegate: Rectangle {
                    required property string modelData
                    required property int index
                    width: settingsContent.width
                    height: 44
                    radius: 8
                    color: root.selectedMode === index ? "#51406f" : "#29223a"
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        color: "#f4efff"
                        font.pixelSize: 15
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectMode(index)
                    }
                }
            }
            Rectangle { width: parent.width; height: 1; color: "#403650" }
            Text { text: "Cor sólida"; color: "#ddd5ef"; font.pixelSize: 16 }
            Row {
                spacing: 10
                Repeater {
                    model: ["#268bff", "#ff4545", "#ffffff", "#37d66b", "#ffd629", "#a78bfa", "#22d3ee"]
                    delegate: Rectangle {
                        required property string modelData
                        width: 34
                        height: 34
                        radius: 17
                        color: modelData
                        border.width: root.visualColor.toString() === modelData ? 3 : 1
                        border.color: root.visualColor.toString() === modelData ? "#f4efff" : "#6b607b"
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.selectColor(modelData)
                        }
                    }
                }
            }
            Text { text: "Intensidade"; color: "#ddd5ef"; font.pixelSize: 16 }
            Row {
                width: parent.width
                spacing: 12
                Rectangle {
                    id: strengthTrack
                    width: parent.width - 70
                    height: 8
                    radius: 4
                    color: "#484052"
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle {
                        width: parent.width * (root.visualStrength / 1.5)
                        height: parent.height
                        radius: 4
                        color: "#a78bfa"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onPressed: root.setStrengthAt(mouse.x, width)
                        onPositionChanged: {
                            if (pressed) root.setStrengthAt(mouse.x, width)
                        }
                    }
                }
                Text {
                    text: root.visualStrength.toFixed(2)
                    color: "#ddd5ef"
                    width: 58
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            Row {
                spacing: 12
                Text {
                    text: "Visualizador em tela inteira"
                    color: "#ddd5ef"
                    font.pixelSize: 15
                    anchors.verticalCenter: parent.verticalCenter
                }
                Rectangle {
                    width: 52
                    height: 28
                    radius: 14
                    color: root.fullScreenVisual ? "#8b5cf6" : "#484052"
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle {
                        width: 22
                        height: 22
                        radius: 11
                        color: "#ffffff"
                        anchors.verticalCenter: parent.verticalCenter
                        x: root.fullScreenVisual ? parent.width - width - 3 : 3
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.fullScreenToggled(!root.fullScreenVisual)
                    }
                }
            }
            Text {
                text: "Esta janela pode permanecer aberta e ser movida para outro monitor. Fechá-la não interrompe a música."
                color: "#aaa1bd"
                font.pixelSize: 13
                wrapMode: Text.Wrap
                width: parent.width
            }
        }
    }
}