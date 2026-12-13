// Copertina di un brano, ritagliata con angoli arrotondati. Al cambio di brano la nuova
// copertina compare in dissolvenza sopra la vecchia; senza copertina, una nota musicale
// su primaryContainer. Funziona con file locali e URL web (https).
import QtQuick
import Quickshell.Widgets
import qs.common

ClippingRectangle {
    id: root

    property string source: ""
    // Copertina già pronta da mostrare (dopo la dissolvenza).
    readonly property bool hasArt: front.status === Image.Ready || back.status === Image.Ready

    color: Theme.primaryContainer

    MaterialIcon {
        anchors.centerIn: parent
        visible: !root.hasArt
        icon: "music_note"
        fill: 1
        size: Math.max(Theme.icon.small, root.height * 0.45)
        color: Theme.onPrimaryContainer
        animateChanges: false
    }

    // Quella "vecchia", sotto: resta visibile mentre la nuova si carica e sfuma sopra.
    Image {
        id: back

        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(512, 512)
    }

    Image {
        id: front

        anchors.fill: parent
        source: root.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(512, 512)
        opacity: 0
        onStatusChanged: if (status === Image.Ready)
            fadeIn.restart()
    }

    SequentialAnimation {
        id: fadeIn

        EffectAnim {
            target: front
            property: "opacity"
            from: 0
            to: 1
            speed: "slow"
        }
        // Finita la dissolvenza, la nuova diventa la "vecchia" per il prossimo cambio.
        ScriptAction {
            script: back.source = front.source
        }
    }
}
