// La finestra della barra E dei pannelli che si espandono dalla barra: una per monitor.
// È alta quanto lo schermo ma quasi tutta trasparente. Tre accorgimenti la rendono
// "invisibile" quando serve:
//  - exclusiveZone riserva solo la fascia della barra (le finestre non ci finiscono sotto);
//  - la maschera di input (mask) copre solo le pill e i pannelli: altrove i clic passano
//    alle finestre sotto;
//  - con un pannello aperto, HyprlandFocusGrab dà tastiera e focus alla finestra e la
//    avvisa quando clicchi fuori (→ chiude il pannello).
// Perché così: docs/ARCHITETTURA.md, sezione "Espansione dalla barra".
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common

PanelWindow {
    id: root

    // Fornito da Variants: lo schermo su cui sta questa barra.
    required property ShellScreen modelData
    readonly property bool panelOpen: GlobalStates.openPanel !== "" && GlobalStates.panelScreen === modelData

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    // Non ancoriamo anche il fondo: ancorata a tutti e quattro i lati la zona esclusiva
    // verrebbe ignorata. L'altezza la diamo noi: tutto lo schermo solo mentre un pannello è
    // aperto (o si sta chiudendo), altrimenti una striscia alta quanto la barra. Qt ridisegna
    // l'intera finestra a ogni fotogramma di animazione: a schermo intero anche il solo titolo
    // che scorre costava ~25% di CPU.
    property bool tall: false
    implicitHeight: tall ? modelData.height : Theme.bar.height + Theme.spacing.md

    onPanelOpenChanged: {
        if (panelOpen) {
            shrinkDelay.stop();
            tall = true;
        } else {
            shrinkDelay.restart();
        }
    }

    // Dopo la chiusura si aspetta la fine dell'animazione (col rimbalzo) prima di rimpicciolire.
    Timer {
        id: shrinkDelay

        interval: Motion.panelCloseDuration + Motion.effectsDefaultDuration
        onTriggered: root.tall = false
    }
    exclusiveZone: Theme.bar.exclusiveZone
    color: "transparent"
    WlrLayershell.namespace: "quickshell:bar"
    // La tastiera serve solo a pannello aperto (Esc, frecce…), mai a barra "a riposo".
    WlrLayershell.keyboardFocus: panelOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // Solo questi tre gruppi ricevono il mouse; seguono le misure (anche durante l'animazione).
    mask: Region {
        Region {
            item: bar.leftGroup
        }
        Region {
            item: bar.centerGroup
        }
        Region {
            item: bar.rightGroup
        }
    }

    HyprlandFocusGrab {
        windows: [root]
        active: root.panelOpen
        onCleared: GlobalStates.close()
    }

    Bar {
        id: bar

        anchors.fill: parent
        screen: root.modelData
    }
}
