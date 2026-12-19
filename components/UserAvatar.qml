// Foto profilo dell'utente (~/.face) ritagliata nella forma scelta nel menu della shell
// (Settings.user.avatarShape: cerchio, quadrato arrotondato o una forma M3 Expressive);
// senza foto, l'iniziale del nome su primaryContainer. Si ricarica da sola se il file cambia.
// `overlayOpacity` / `overlayIcon`: velo con icona dentro la forma (es. matita al passaggio del mouse).
import QtQuick
import QtQuick.Effects
import qs.common
import qs.services

Item {
    id: root

    property int size: Theme.quickSettings.avatarSize
    property string shape: Settings.user.avatarShape
    // Sorgente alternativa (anteprima del ritaglio); vuota = ~/.face.
    property string previewSource: ""
    property real overlayOpacity: 0
    property string overlayIcon: ""

    implicitWidth: size
    implicitHeight: size

    // Il contenuto viene disegnato in una texture e "ritagliato" dalla maschera.
    Item {
        id: content

        anchors.fill: parent
        visible: false
        layer.enabled: true

        Rectangle {
            anchors.fill: parent
            color: Theme.primaryContainer
        }

        StyledText {
            anchors.centerIn: parent
            visible: image.status !== Image.Ready
            text: User.initial
            color: Theme.onPrimaryContainer
            font.family: Theme.titleFontFamily
            font.pixelSize: root.size * 0.45
            font.weight: Theme.weight.bold
        }

        Image {
            id: image

            readonly property string wanted: root.previewSource !== "" ? root.previewSource : User.hasAvatar ? `file://${User.avatarPath}` : ""

            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            sourceSize: Qt.size(root.size * 2, root.size * 2)
            source: wanted

            // File cambiato: si svuota e si reimposta la sorgente per forzare la rilettura.
            Connections {
                target: User
                function onAvatarVersionChanged(): void {
                    image.source = "";
                    image.source = Qt.binding(() => image.wanted);
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.scrim
            opacity: root.overlayOpacity

            MaterialIcon {
                anchors.centerIn: parent
                visible: root.overlayIcon !== ""
                icon: root.overlayIcon
                fill: 1
                size: Math.max(Theme.icon.small, root.size * 0.3)
                color: Theme.media.onImage
            }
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
        // Bordo morbido (antialiasing) della maschera.
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }
}
