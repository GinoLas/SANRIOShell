// Angolo dei temi, all'estrema sinistra della barra: a riposo l'icona del personaggio attivo;
// clic (o SUPER+.) = si espande nel pannello con personaggi e sfondi. Rotellina = personaggio
// successivo/precedente al volo. Al cambio di personaggio l'icona fa un piccolo "pop".
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

ExpandingPill {
    id: root

    required property ShellScreen screen

    expanded: GlobalStates.isOpen("themes", screen)
    anchorSide: "left"
    hoverable: true
    padding: Theme.spacing.xxs
    panel: Component {
        ThemesPanel {}
    }
    onPillClicked: GlobalStates.toggle("themes", screen)

    // Il servizio sfondi va creato all'avvio per riapplicare lo sfondo salvato.
    Component.onCompleted: Wallpaper.restore()

    CharacterAvatar {
        id: avatar

        width: Theme.bar.pillHeight - root.padding * 2
        height: width
        characterId: Characters.currentId
        name: Characters.name
        shape: Characters.shape

        // Al cambio di personaggio: piccolo "pop" con rotazione.
        ParallelAnimation {
            id: pop

            NumberAnimation {
                target: avatar
                property: "rotation"
                from: -30
                to: 0
                duration: Motion.spatialSlowDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.spatialSlowCurve
            }
            NumberAnimation {
                target: avatar
                property: "scale"
                from: 0.5
                to: 1
                duration: Motion.spatialFastDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.spatialFastCurve
            }
        }

        Connections {
            target: Characters
            function onCurrentIdChanged(): void {
                pop.restart();
            }
        }
    }

    property real _acc: 0

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            root._acc += event.angleDelta.y;
            const steps = Math.trunc(root._acc / 120);
            if (steps !== 0) {
                root._acc -= steps * 120;
                if (steps > 0)
                    Characters.previous();
                else
                    Characters.next();
            }
        }
    }
}
