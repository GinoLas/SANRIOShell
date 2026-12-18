// Personaggio attivo della shell in basso a destra, come nel blocco schermo: immagine nel
// cerchio con un bordino primary, oppure la forma del personaggio con l'iniziale.
import QtQuick

Item {
    id: root

    Avatar {
        id: picture

        anchors.fill: parent
        size: width
        shape: "circle"
        visible: Theme.colors.hasCharacter
        source: Theme.colors.hasCharacter ? "assets/character.png" : ""
    }

    // Bordino sopra l'immagine.
    Rectangle {
        anchors.fill: parent
        visible: picture.visible
        radius: width / 2
        color: "transparent"
        border.width: Theme.spacing.xxs
        border.color: Theme.primary
    }

    MaterialShape {
        anchors.fill: parent
        visible: !picture.visible
        shape: Theme.colors.characterShape
        color: Theme.primary

        Text {
            anchors.centerIn: parent
            text: Theme.colors.characterName.charAt(0).toUpperCase()
            color: Theme.onPrimaryColor
            font.family: Theme.fontFamily
            font.pixelSize: parent.height * 0.5
            font.weight: Font.Bold
        }
    }
}
