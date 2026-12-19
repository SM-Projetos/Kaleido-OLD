import QtQuick
import QtQuick.Window

Window {
    id: root
    width: 560
    height: 820
    minimumWidth: 480
    minimumHeight: 620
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
    property string colorMode: "solid"
    property var colorPalette: ["#ff3b30", "#ffcc00", "#34c759"]
    property real colorSpeed: 0.18
    signal modeSelected(int mode)
    signal fullScreenToggled(bool enabled)
    signal strengthChanged(real value)
    signal colorSelected(color value)
    signal colorModeSelected(string mode)
    signal paletteSelected(var palette)
    signal colorSpeedChanged(real value)

    function selectMode(mode) { modeSelected(mode) }
    function selectColor(value) { colorSelected(value) }
    function selectColorMode(mode) { colorModeSelected(mode) }
    function selectPalette(index) {
        const palettes = [
            ["#35d0ba", "#4b7bec", "#9b59b6", "#f368e0"],
            ["#ff5f6d", "#ffc371", "#f6d365", "#fda085"],
            ["#00c6ff", "#0072ff", "#00d2ff", "#3a7bd5"],
            ["#ff0000", "#ff9900", "#ffff00", "#00cc44", "#0088ff", "#8b00ff"]
        ]
        paletteSelected(palettes[index])
    }
    function setStrengthAt(x, availableWidth) {
        if (availableWidth <= 0) return
        strengthChanged(Math.max(0.2, Math.min(1.5, x / availableWidth * 1.5)))
    }
    function setSpeedAt(x, availableWidth) {
        if (availableWidth <= 0) return
        colorSpeedChanged(0.05 + Math.max(0, Math.min(1, x / availableWidth)) * 0.75)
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
            spacing: 14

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
                    height: 40
                    radius: 8
                    color: root.selectedMode === index ? "#51406f" : "#29223a"
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        color: "#f4efff"
                        font.pixelSize: 14
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectMode(index)
                    }
                }
            }

            Rectangle { width: parent.width; height: 1; color: "#403650" }
            Text { text: "Sistema de cores"; color: "#f4efff"; font.pixelSize: 19; font.bold: true }
            Grid {
                width: parent.width
                columns: 2
                spacing: 8
                Repeater {
                    model: [
                        { label: "Sólida", value: "solid" },
                        { label: "RGB animado", value: "rgbCycle" },
                        { label: "Gradiente", value: "gradient" },
                        { label: "Multicolorido", value: "multiColor" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        width: (settingsContent.width - 8) / 2
                        height: 40
                        radius: 8
                        color: root.colorMode === modelData.value ? "#51406f" : "#29223a"
                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            color: "#f4efff"
                            font.pixelSize: 14
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.selectColorMode(modelData.value)
                        }
                    }
                }
            }

            Text { text: "Cor sólida"; color: "#ddd5ef"; font.pixelSize: 15 }
            Row {
                spacing: 9
                Repeater {
                    model: ["#268bff", "#ff4545", "#ffffff", "#37d66b", "#ffd629", "#a78bfa", "#22d3ee"]
                    delegate: Rectangle {
                        required property string modelData
                        width: 32
                        height: 32
                        radius: 16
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
            Row {
                spacing: 8
                Rectangle {
                    width: 126
                    height: 36
                    radius: 7
                    color: "#29223a"
                    border.color: "#51466d"
                    TextInput {
                        id: customHex
                        anchors.fill: parent
                        anchors.margins: 9
                        verticalAlignment: TextInput.AlignVCenter
                        text: root.visualColor.toString()
                        color: "#f4efff"
                        selectionColor: "#8b5cf6"
                        selectByMouse: true
                        maximumLength: 7
                        onAccepted: {
                            if (/^#[0-9a-fA-F]{6}$/.test(text))
                                root.selectColor(text)
                        }
                    }
                }
                Text {
                    text: "Digite uma cor HEX (ex.: #a78bfa) e pressione Enter."
                    color: "#aaa1bd"
                    font.pixelSize: 12
                    verticalAlignment: Text.AlignVCenter
                    width: settingsContent.width - 140
                    wrapMode: Text.Wrap
                }
            }

            Text { text: "Paletas para gradiente e multicolorido"; color: "#ddd5ef"; font.pixelSize: 15 }
            Row {
                spacing: 8
                Repeater {
                    model: ["Aurora", "Pôr do sol", "Oceano", "Arco-íris"]
                    delegate: Rectangle {
                        required property string modelData
                        required property int index
                        width: (settingsContent.width - 24) / 4
                        height: 42
                        radius: 7
                        color: "#29223a"
                        border.color: "#51466d"
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: "#f4efff"
                            font.pixelSize: 11
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.selectPalette(index)
                        }
                    }
                }
            }

            Text { text: "Velocidade do RGB"; color: "#ddd5ef"; font.pixelSize: 15 }
            Row {
                width: parent.width
                spacing: 12
                Rectangle {
                    id: speedTrack
                    width: parent.width - 70
                    height: 8
                    radius: 4
                    color: "#484052"
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle {
                        width: parent.width * ((root.colorSpeed - 0.05) / 0.75)
                        height: parent.height
                        radius: 4
                        color: "#a78bfa"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onPressed: root.setSpeedAt(mouse.x, width)
                        onPositionChanged: if (pressed) root.setSpeedAt(mouse.x, width)
                    }
                }
                Text {
                    text: root.colorSpeed.toFixed(2) + "x"
                    color: "#ddd5ef"
                    width: 58
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Rectangle { width: parent.width; height: 1; color: "#403650" }
            Text { text: "Intensidade"; color: "#ddd5ef"; font.pixelSize: 15 }
            Row {
                width: parent.width
                spacing: 12
                Rectangle {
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
                        onPositionChanged: if (pressed) root.setStrengthAt(mouse.x, width)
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
                text: "A janela principal permanece fixa em 1920 × 1080 (Full HD, 16:9). Esta janela de configurações pode ser movida e redimensionada."
                color: "#aaa1bd"
                font.pixelSize: 12
                wrapMode: Text.Wrap
                width: parent.width
            }
        }
    }
}