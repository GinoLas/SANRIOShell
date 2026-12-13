// Immagine di un personaggio, oppure — se l'utente non ha messo il file — un placeholder
// originale: la forma M3 del personaggio piena di colore con l'iniziale del nome.
// Cerca assets/characters/<id>/icon.* e si aggiorna da sola quando il file compare.
// L'immagine viene ritagliata a cerchio (riempiendolo) e contornata da un bordino del tema.
// Il tema "Dallo sfondo" (id "wallpaper") mostra lo sfondo stesso.
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell.Widgets
import qs.common

Item {
    id: root

    required property string characterId
    required property string name
    property string shape: "cookie9"
    property color color: Theme.primary
    property color textColor: Theme.onPrimary
    // Bordino attorno all'immagine (non al placeholder, che ha già la sua forma).
    property color ringColor: Theme.primary
    property int ringWidth: Theme.spacing.xxs

    // C'è un file immagine nella cartella (usato anche da chi ci contiene per decidere le misure).
    readonly property bool isWallpaper: characterId === "wallpaper"
    readonly property bool hasImage: isWallpaper ? Settings.wallpaper.path !== "" : icons.count > 0
    // L'immagine c'è ED è leggibile. Tenuto separato da hasImage: se le misure dipendessero
    // dallo stato di caricamento si creerebbe un ciclo (misura → ricarica → stato → misura).
    readonly property bool showsImage: hasImage && image.status !== Image.Error

    // FolderListModel osserva la cartella: niente polling e nessun warning se il file manca.
    FolderListModel {
        id: icons

        folder: "file://" + Characters.assetDir(root.characterId)
        nameFilters: ["icon.png", "icon.webp", "icon.jpg", "icon.jpeg", "icon.svg"]
        showDirs: false
    }

    // ClippingRectangle (Quickshell.Widgets) taglia il contenuto lungo i suoi angoli
    // arrotondati, con antialiasing: con raggio = metà lato diventa un ritaglio circolare.
    ClippingRectangle {
        anchors.fill: parent
        visible: root.showsImage
        radius: width / 2
        color: Theme.primaryContainer
        border.width: root.ringWidth
        border.color: root.ringColor

        Image {
            id: image

            anchors.fill: parent
            source: root.isWallpaper ? (Settings.wallpaper.path !== "" ? `file://${Settings.wallpaper.path}` : "") : icons.count > 0 ? icons.get(0, "fileUrl") : ""
            // Crop: l'immagine riempie tutto il cerchio, le parti in eccesso vengono tagliate.
            fillMode: Image.PreserveAspectCrop
            // Dimensione di decodifica fissa: non dipende dalla misura, quindi niente ricaricamenti.
            sourceSize: Qt.size(256, 256)
            smooth: true
            mipmap: true
        }
    }

    MaterialShape {
        anchors.fill: parent
        visible: !root.showsImage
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
