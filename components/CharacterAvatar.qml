// Immagine di un personaggio, oppure — se l'utente non ha messo il file — un placeholder
// originale: la forma M3 del personaggio piena di colore con l'iniziale del nome.
// Cerca assets/characters/<id>/icon.* e si aggiorna da sola quando il file compare.
import QtQuick
import Qt.labs.folderlistmodel
import qs.common

Item {
    id: root

    required property string characterId
    required property string name
    property string shape: "cookie9"
    property color color: Theme.primary
    property color textColor: Theme.onPrimary

    readonly property bool hasImage: icons.count > 0 && image.status !== Image.Error

    // FolderListModel osserva la cartella: niente polling e nessun warning se il file manca.
    FolderListModel {
        id: icons

        folder: "file://" + Characters.assetDir(root.characterId)
        nameFilters: ["icon.png", "icon.webp", "icon.jpg", "icon.jpeg", "icon.svg"]
        showDirs: false
    }

    Image {
        id: image

        anchors.fill: parent
        visible: root.hasImage
        source: icons.count > 0 ? icons.get(0, "fileUrl") : ""
        fillMode: Image.PreserveAspectFit
        sourceSize: Qt.size(width * 2, height * 2)
        smooth: true
        mipmap: true
    }

    MaterialShape {
        anchors.fill: parent
        visible: !root.hasImage
        shape: root.shape
        color: root.color

        StyledText {
            anchors.centerIn: parent
            text: root.name.charAt(0).toUpperCase()
            color: root.textColor
            font.family: Theme.titleFontFamily
            font.pixelSize: parent.height * 0.5
            font.weight: Theme.weight.bold
        }
    }
}
