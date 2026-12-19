import QtQuick

Item {
    id: root

    property var magnitudes: []
    property int bandCount: 48
    property real strength: 1.0
    property color visualColor: "#a78bfa"

    Row {
        anchors.fill: parent
        anchors.margins: parent.width * 0.035
        spacing: width * 0.004

        Repeater {
            model: root.bandCount

            Rectangle {
                width: (parent.width - (root.bandCount - 1) * parent.spacing) / root.bandCount
                height: Math.max(2, Math.min(1, (root.magnitudes[index] || 0) * root.strength) * parent.height * 0.92)
                anchors.bottom: parent.bottom
                radius: width * 0.45
                color: root.visualColor
                opacity: 0.45 + 0.55 * (root.magnitudes[index] || 0)
            }
        }
    }
}
