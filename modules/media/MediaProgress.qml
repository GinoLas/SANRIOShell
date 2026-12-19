// Barra di avanzamento del brano + tempi trascorso/totale.
// Fluidità: MPRIS comunica la posizione al massimo una volta al secondo; qui la
// facciamo avanzare noi a ogni fotogramma (FrameAnimation) e ci risincronizziamo col
// lettore ogni secondo, correggendo solo se lo scarto è percepibile.
// "frugal" (widget del desktop, visibile a lungo): niente lavoro a ogni fotogramma su uno schermo a
// 144 Hz; la posizione avanza una volta al secondo e l'onda resta ferma.
import QtQuick
import Quickshell.Services.Mpris
import qs.common
import qs.components
import qs.services

Column {
    id: root

    property bool onImage: false
    property bool frugal: false
    readonly property MprisPlayer player: Media.active
    // Posizione mostrata (secondi), interpolata.
    property real position: 0

    function sync(): void {
        position = player?.position ?? 0;
    }

    visible: Media.length > 0
    spacing: 0
    Component.onCompleted: sync()

    // Brano cambiato, play/pausa, lettore cambiato: si riparte dal valore vero.
    Connections {
        target: Media
        function onTitleChanged(): void {
            root.sync();
        }
        // In pausa NON si rilegge subito: il primo valore che Quickshell dà dopo la pausa può
        // essere 0 (posizione mai chiesta al lettore) e la barra tornava all'inizio. Si tiene
        // quella interpolata (giusta entro 1 s) e la si corregge poco dopo con pauseCheck.
        function onIsPlayingChanged(): void {
            if (Media.isPlaying)
                root.sync();
            else
                pauseCheck.restart();
        }
        function onActiveChanged(): void {
            root.sync();
        }
    }

    // Avanzamento a ogni fotogramma (solo se visibile e in riproduzione).
    FrameAnimation {
        running: Media.isPlaying && root.visible && !root.frugal
        onTriggered: root.position = Math.min(Media.length, root.position + frameTime * (root.player?.rate ?? 1))
    }

    // Dopo la pausa: chiede la posizione vera; uno 0 lontano da quella mostrata è un valore
    // non ancora aggiornato, non un salto all'inizio, e viene ignorato.
    Timer {
        id: pauseCheck

        interval: Motion.mediaPauseCheckDelay
        onTriggered: {
            root.player?.positionChanged();
            const real = root.player?.position ?? 0;
            if (real > 0 || root.position < 1)
                root.position = real;
        }
    }

    // Controllo col lettore: chiede la posizione vera e corregge se lo scarto supera ¼ di secondo.
    Timer {
        running: Media.isPlaying && root.visible
        interval: 1000
        repeat: true
        onTriggered: {
            root.player?.positionChanged();
            const real = root.player?.position ?? 0;
            if (root.frugal || Math.abs(real - root.position) > 0.25)
                root.position = real;
        }
    }

    WavyProgress {
        id: progress

        width: parent.width
        value: Media.length > 0 ? root.position / Media.length : 0
        playing: Media.isPlaying
        still: root.frugal
        interactive: Media.canSeek
        activeColor: root.onImage ? Media.albumLight : Theme.primary
        inactiveColor: root.onImage ? Theme.media.imageTrack : Theme.secondaryContainer
        onSeekRequested: v => {
            Media.seek(v * Media.length);
            root.position = v * Media.length;
        }
    }

    Item {
        width: parent.width
        height: elapsed.implicitHeight

        StyledText {
            id: elapsed

            // Trascinando mostra il tempo del punto scelto.
            text: Media.formatTime(progress.dragValue >= 0 ? progress.dragValue * Media.length : root.position)
            color: root.onImage ? Theme.media.onImageVariant : Theme.onSurfaceVariant
            font.pixelSize: Theme.font.labelMedium
        }

        StyledText {
            anchors.right: parent.right
            text: Media.formatTime(Media.length)
            color: root.onImage ? Theme.media.onImageVariant : Theme.onSurfaceVariant
            font.pixelSize: Theme.font.labelMedium
        }
    }
}
