// Pill con l'icona del personaggio attivo, all'estrema sinistra della barra.
// Clic = personaggio successivo. Delight: si "schiaccia" quando premi (morphing del
// raggio da cerchio a quadrato arrotondato) e fa un piccolo salto quando il personaggio cambia.
import QtQuick
import qs.common
import qs.components

Rectangle {
    id: root

    readonly property int size: Theme.bar.pillHeight

    implicitWidth: size
    implicitHeight: size
    color: Theme.primaryContainer
    // Contrasto di forma: tondo a riposo, quadrato arrotondato quando premuto.
    radius: mouse.pressed ? Theme.shape.medium : size / 2

    Behavior on radius {
        SpatialAnim {
            speed: "fast"
        }
    }

    StateLayer {
        hovered: mouse.containsMouse
        pressed: mouse.pressed
        color: Theme.onPrimaryContainer
    }

    CharacterAvatar {
        id: avatar

        anchors.centerIn: parent
        // Con l'immagine vera quasi tutto il pulsante è foto (resta un alone sottile);
        // il placeholder invece ha bisogno di più respiro attorno alla sua forma.
        width: root.size - (hasImage ? Theme.spacing.xxs : Theme.spacing.xs) * 2
        height: width
        characterId: Characters.currentId
        name: Characters.name
        shape: Characters.shape
        scale: mouse.pressed ? 0.85 : 1

        Behavior on scale {
            SpatialAnim {
                speed: "fast"
            }
        }

        // Al cambio di personaggio: piccolo "pop" con rotazione.
        SequentialAnimation {
            id: pop

            ParallelAnimation {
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
        }

        Connections {
            target: Characters
            function onCurrentIdChanged(): void {
                pop.restart();
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Characters.next()
    }
}
