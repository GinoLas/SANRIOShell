// Sfondo del desktop disegnato dalla shell, uno per monitor, sul livello più basso
// (sotto le finestre). Al cambio di immagine la nuova entra in dissolvenza con un leggero
// "zoom indietro" sopra la vecchia; senza immagine resta il colore di superficie del tema.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData

    screen: modelData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    // Livello "Bottom" (sopra "Background", sotto le finestre): così si vede anche se hyprpaper è
    // ancora avviato da hyprland.lua (entrambi su Background, vince l'ultimo arrivato).
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "quickshell:background"
    color: Theme.surface

    readonly property string target: Wallpaper.current !== "" ? `file://${Wallpaper.current}` : ""
    // Le due immagini si alternano: `front` è quella visibile, `back` carica la prossima.
    property Image front: imageA
    property Image back: imageB

    onTargetChanged: {
        if (target === "") {
            fadeOut.restart();
            return;
        }
        back.source = target;
    }
    Component.onCompleted: back.source = target

    function show(): void {
        back.z = 1;
        front.z = 0;
        fadeIn.target = back;
        fadeIn.restart();
    }

    SequentialAnimation {
        id: fadeIn

        property Image target

        ParallelAnimation {
            EffectAnim {
                target: fadeIn.target
                property: "opacity"
                from: 0
                to: 1
                duration: Motion.wallpaperDuration
            }
            NumberAnimation {
                target: fadeIn.target
                property: "scale"
                from: 1.06
                to: 1
                duration: Motion.wallpaperDuration
                easing.type: Easing.OutCubic
            }
        }
        ScriptAction {
            // La vecchia immagine sparisce e libera la memoria; i ruoli si scambiano.
            script: {
                const old = root.front;
                old.opacity = 0;
                old.source = "";
                root.front = root.back;
                root.back = old;
            }
        }
    }

    EffectAnim {
        id: fadeOut

        target: root.front
        property: "opacity"
        to: 0
        duration: Motion.wallpaperDuration
    }

    Image {
        id: imageA

        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        // Decodificata alla misura dello schermo, non a quella del file (3000×2500 = ~30 MB).
        sourceSize: Qt.size(root.width * root.devicePixelRatio, root.height * root.devicePixelRatio)
        opacity: 0
        onStatusChanged: if (this === root.back && status === Image.Ready)
            root.show()
    }

    Image {
        id: imageB

        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        // Decodificata alla misura dello schermo, non a quella del file (3000×2500 = ~30 MB).
        sourceSize: Qt.size(root.width * root.devicePixelRatio, root.height * root.devicePixelRatio)
        opacity: 0
        onStatusChanged: if (this === root.back && status === Image.Ready)
            root.show()
    }
}
