import QtQuick

Rectangle {
    id: root
    property int selectedMode: 0
    property bool fullScreenVisual: false
    property real visualStrength: 1.0
    signal modeSelected(int mode)
    signal fullScreenToggled(bool enabled)
    signal strengthChanged(real value)
    signal closeRequested()

    anchors.centerIn: parent
    width: Math.min(parent.width * 0.72, 620)
    height: Math.min(parent.height * 0.88, 500)
    color: "#171326"
    radius: 16
    border.color: "#51466d"
    border.width: 1
    z: 100
    Column {
        anchors.fill: parent
        anchors.margins: 28
        spacing: 18
        Text {
            text: "Visualização"
            color: "#f4efff"
            font.pixelSize: 28
            font.bold: true
        }
        Text {
            text: "Escolha o estilo do visualizador"
            color: "#aaa1bd"
            font.pixelSize: 16
        }
        Repeater {
            model: ["Spectrum Bars", "Circular Spectrum", "Full-screen Waveform"]
            delegate: Rectangle {
                required property string modelData
                required property int index
                width: parent.width
                height: 48
                radius: 8
                color: root.selectedMode === index ? "#51406f" : "#29223a"
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: "#f4efff"
                    font.pixelSize: 16
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.modeSelected(index)
                }
            }
        }
        Row {
            spacing: 12
            Text {
                text: "Visualizador em tela inteira"
                color: "#ddd5ef"
                font.pixelSize: 16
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
        Row {
            spacing: 12
            Text {
                text: "Intensidade"
                color: "#ddd5ef"
                font.pixelSize: 16
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                width: 220
                height: 5
                radius: 3
                color: "#484052"
                anchors.verticalCenter: parent.verticalCenter
                Rectangle {
                    width: parent.width * (root.visualStrength / 1.5)
                    height: parent.height
                    radius: 3
                    color: "#a78bfa"
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.strengthChanged(Math.max(0.2, Math.min(1.5, mouse.x / width * 1.5)))
                }
            }
        }
        Item { width: 1; height: 1 }
        Rectangle {
            width: 120
            height: 42
            radius: 8
            color: "#51406f"
            anchors.right: parent.right
            Text {
                anchors.centerIn: parent
                text: "Fechar (Esc)"
                color: "#ffffff"
                font.pixelSize: 14
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.closeRequested()
            }
        }
    }
}
