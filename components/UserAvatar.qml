// Foto profilo dell'utente (~/.face) ritagliata in un cerchio; senza foto, l'iniziale del
// nome su primaryContainer. Si ricarica da sola se il file cambia (User.avatarVersion).
// La scelta della forma (cookie, fiore…) arriverà col menu della shell (Fase 9).
import QtQuick
import Quickshell.Widgets
import qs.common
import qs.services

ClippingRectangle {
    id: root

    property int size: Theme.quickSettings.avatarSize

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    color: Theme.primaryContainer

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

        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        source: User.hasAvatar ? `file://${User.avatarPath}` : ""

        // File cambiato: si svuota e si reimposta la sorgente per forzare la rilettura.
        Connections {
            target: User
            function onAvatarVersionChanged(): void {
                image.source = "";
                image.source = Qt.binding(() => User.hasAvatar ? `file://${User.avatarPath}` : "");
            }
        }
    }
}
