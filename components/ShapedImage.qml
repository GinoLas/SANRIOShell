// Immagine ritagliata in una forma, come la foto profilo: "circle", "square" (quadrato
// arrotondato) o una forma M3 Expressive di MaterialShape. Riempie la forma (ritaglio al centro).
// `renderScale`: se un antenato la ingrandisce (widget del desktop), le texture intermedie vanno
// disegnate più grandi, altrimenti l'immagine viene sfocata.
import QtQuick
import QtQuick.Effects
import qs.common

Item {
    id: root

    property string source: ""
    property string shape: "circle"
    property real renderScale: 1
    readonly property bool ready: image.status === Image.Ready
    readonly property size textureSize: Qt.size(width * renderScale * Screen.devicePixelRatio, height * renderScale * Screen.devicePixelRatio)

    Item {
        id: content

        anchors.fill: parent
        visible: false
        layer.enabled: true
        layer.textureSize: root.textureSize

        Image {
            id: image

            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize: root.textureSize
            source: root.source
        }
    }

    // Maschera: bianco dove l'immagine si vede.
    Item {
        id: mask

        anchors.fill: parent
        visible: false
        layer.enabled: true
        layer.textureSize: root.textureSize

        Rectangle {
            anchors.fill: parent
            visible: root.shape === "circle" || root.shape === "square"
            radius: root.shape === "circle" ? width / 2 : width * Theme.shape.avatarSquareRatio
            color: "white"
        }

        MaterialShape {
            anchors.fill: parent
            visible: !(root.shape === "circle" || root.shape === "square")
            shape: root.shape
            color: "white"
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: content
        maskEnabled: true
        maskSource: mask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }
}
