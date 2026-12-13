// Grafica del blocco schermo (separata dalla superficie per poterla provare in una finestra
// normale): sfondo sfocato, orologio grande, foto profilo e nome sopra il campo password,
// personaggio in basso a destra.
import QtQuick
import QtQuick.Effects
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    color: Theme.surface

    // Sfondo: lo stesso del desktop, sfocato e scurito. Senza sfondo resta il colore del tema.
    Image {
        id: wallpaper

        anchors.fill: parent
        source: Wallpaper.current !== "" ? `file://${Wallpaper.current}` : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        // Tanto verrà sfocata: basta un'immagine piccola.
        sourceSize: Qt.size(width / 2, height / 2)
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        visible: wallpaper.status === Image.Ready
        blurEnabled: true
        blur: 1
        blurMax: Theme.lock.blur
        autoPaddingEnabled: false
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.scrim
        opacity: Theme.lock.scrimOpacity
    }

    // Tutto il contenuto entra salendo e svanisce allo sblocco.
    Item {
        id: content

        anchors.fill: parent
        opacity: 0
        scale: 0.96

        states: State {
            name: "shown"
            when: !LockService.unlocking

            PropertyChanges {
                content.opacity: 1
                content.scale: 1
            }
        }
        transitions: Transition {
            EffectAnim {
                property: "opacity"
                speed: "slow"
            }
            SpatialAnim {
                property: "scale"
                speed: "slow"
            }
        }

        // Finita la dissolvenza dello sblocco, si toglie davvero il blocco.
        onOpacityChanged: if (LockService.unlocking && opacity === 0)
            LockService.finishUnlock()

        LockClock {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.12
        }

        LockPrompt {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.height * 0.18
        }

        CharacterAvatar {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Theme.spacing.xxl
            width: Theme.lock.characterSize
            height: width
            characterId: Characters.currentId
            name: Characters.name
            shape: Characters.shape
        }
    }
}
