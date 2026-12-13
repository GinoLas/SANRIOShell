// Pill della musica al centro della barra: copertina piccola, titolo · artista che scorre
// se troppo lungo, barrette animate mentre suona. Nascosta se non c'è nessun lettore.
// Clic (o SUPER+SHIFT+M) = si espande nel pannello multimediale; rotellina = cambia lettore;
// clic centrale = play/pausa. Mentre un pannello laterale è aperto su questo schermo la pill
// svanisce, perché i pannelli larghi (temi, quick settings) arrivano fino al centro.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

ExpandingPill {
    id: root

    required property ShellScreen screen

    // Pannello aperto su questo schermo che non parte dal centro (media e launcher sono al centro).
    readonly property bool yielding: GlobalStates.openPanel !== "" && GlobalStates.panelScreen === screen && !["media", "launcher"].includes(GlobalStates.openPanel)

    visible: Media.hasPlayer
    opacity: yielding ? 0 : 1
    enabled: !yielding

    Behavior on opacity {
        EffectAnim {}
    }
    expanded: GlobalStates.isOpen("media", screen)
    anchorSide: "center"
    hoverable: true
    padding: Theme.spacing.xs
    panel: Component {
        MediaPanel {}
    }
    // Nel layout "copertina intera" la copertina fa da sfondo all'intera superficie.
    backdrop: Settings.media.layout === "immersive" ? immersiveBackdrop : null

    Component {
        id: immersiveBackdrop

        ImmersiveBackdrop {
            radius: root.surfaceRadius
        }
    }
    onPillClicked: GlobalStates.toggle("media", screen)

    // Se il lettore sparisce a pannello aperto, il pannello si chiude.
    Connections {
        target: Media
        function onHasPlayerChanged(): void {
            if (!Media.hasPlayer && GlobalStates.openPanel === "media")
                GlobalStates.close();
        }
    }

    CoverArt {
        width: Theme.bar.pillHeight - Theme.spacing.xs * 2
        height: width
        radius: Theme.media.coverSmallRadius
        source: Media.artUrl
    }

    MarqueeText {
        anchors.verticalCenter: parent.verticalCenter
        maxWidth: Theme.media.pillTextWidth
        continuous: false
        active: Media.isPlaying
        text: Media.artist !== "" ? `${Media.title} · ${Media.artist}` : Media.title
        font.pixelSize: Theme.font.labelLarge
        font.weight: Theme.weight.medium
    }

    Equalizer {
        anchors.verticalCenter: parent.verticalCenter
        playing: Media.isPlaying
        maxHeight: Theme.icon.small - Theme.spacing.xxs
    }

    // Spaziatura a destra delle barrette, simmetrica alla copertina a sinistra.
    Item {
        width: Theme.spacing.xs
        height: 1
    }

    // Rotellina = lettore successivo/precedente; clic centrale = play/pausa.
    property real _acc: 0

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            root._acc += event.angleDelta.y;
            const steps = Math.trunc(root._acc / 120);
            if (steps !== 0) {
                root._acc -= steps * 120;
                Media.cycle(steps > 0 ? -1 : 1);
            }
        }
    }

    TapHandler {
        acceptedButtons: Qt.MiddleButton
        onTapped: Media.togglePlaying()
    }
}
