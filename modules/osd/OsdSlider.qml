// Il contenuto dell'OSD: una pillola verticale che si riempie dal basso col colore
// primario, con l'icona in fondo e la percentuale in alto.
// Il riempimento non scende mai sotto un cerchio, così l'icona resta sempre leggibile.
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    property string kind: "volume"
    readonly property bool isVolume: kind === "volume"
    readonly property real value: isVolume ? (Audio.muted ? 0 : Audio.volume) : Brightness.brightness
    readonly property string icon: isVolume ? Audio.icon : Brightness.icon

    width: Theme.osd.width
    height: Theme.osd.height
    radius: width / 2
    color: Theme.surfaceContainerHigh

    // Riempimento: almeno un cerchio (= larghezza), poi proporzionale al valore.
    Rectangle {
        id: fill

        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        height: width + (parent.height - width) * root.value
        radius: width / 2
        color: root.isVolume && Audio.muted ? Theme.surfaceContainerHighest : Theme.primary

        Behavior on height {
            SpatialAnim {
                speed: "fast"
            }
        }
        Behavior on color {
            ColorAnim {}
        }
    }

    MaterialIcon {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: (parent.width - height) / 2
        icon: root.icon
        fill: 1
        size: Theme.icon.medium
        color: root.isVolume && Audio.muted ? Theme.onSurfaceVariant : Theme.onPrimary
    }

    StyledText {
        anchors.top: parent.top
        anchors.topMargin: Theme.spacing.md
        anchors.horizontalCenter: parent.horizontalCenter
        text: Math.round(root.value * 100)
        // Se il riempimento arriva fin qui, il testo va sul colore primario.
        color: fill.height > parent.height - Theme.spacing.xxl ? Theme.onPrimary : Theme.onSurfaceVariant
        font.pixelSize: Theme.font.labelLarge
        font.weight: Theme.weight.bold
    }
}
