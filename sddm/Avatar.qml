// Foto profilo (copia di ~/.face, o altra immagine in `source`) ritagliata nella forma scelta nella shell
// (Settings.user.avatarShape); senza foto, l'iniziale del nome su primaryContainer.
import QtQuick
import QtQuick.Effects

Item {
    id: root

    property int size: Theme.login.avatarSize
    property string shape: Theme.colors.avatarShape
    property string initial: ""
    // Immagine da ritagliare: di default la foto profilo.
    property string source: Theme.colors.hasFace ? "assets/face.png" : ""

    implicitWidth: size
    implicitHeight: size

    // Contenuto disegnato in una texture e "ritagliato" dalla maschera.
    Item {
        id: content

        anchors.fill: parent
        visible: false
        layer.enabled: true

        Rectangle {
            anchors.fill: parent
            color: Theme.primaryContainer
        }

        Text {
            anchors.centerIn: parent
            visible: image.status !== Image.Ready
            text: root.initial
            color: Theme.onPrimaryContainerColor
            font.family: Theme.fontFamily
            font.pixelSize: root.size * 0.45
            font.weight: Font.Bold
        }

        Image {
            id: image

            anchors.fill: parent
            source: root.source
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize: Qt.size(root.size * 2, root.size * 2)
        }
    }

    // Maschera: bianco dove il contenuto si vede.
    Item {
        id: mask

        anchors.fill: parent
        visible: false
        layer.enabled: true

        Rectangle {
            anchors.fill: parent
            visible: root.shape === "circle" || root.shape === "square"
            radius: root.shape === "circle" ? width / 2 : width * 0.28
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
