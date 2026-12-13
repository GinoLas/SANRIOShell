// Pill dei workspace di Hyprland. Ogni workspace è un pallino (pieno se ha finestre);
// quello attivo è una pillola allungata col numero, che "scivola" sul nuovo workspace.
// Delight: i due bordi della pillola si muovono a velocità diverse (effetto bruco).
// Clic = vai al workspace; rotellina su = successivo, giù = precedente.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

Pill {
    id: root

    required property ShellScreen screen

    readonly property int slot: height - Theme.spacing.xs * 2
    readonly property int activeSlotWidth: Math.round(slot * 1.8)
    readonly property int activeId: Workspaces.activeIdFor(screen)
    readonly property int activeIndex: activeId - 1

    padding: Theme.spacing.xs
    spacing: 0

    Item {
        id: track

        implicitWidth: (Workspaces.shownCount - 1) * root.slot + root.activeSlotWidth
        implicitHeight: root.slot

        // Indicatore dell'attivo: bordi sinistro e destro animati separatamente.
        Rectangle {
            id: indicator

            property real leftEdge: root.activeIndex * root.slot
            // Calcolato dalla destinazione, non da leftEdge: leftEdge letto qui sarebbe il
            // valore già animato e i due ritardi si sommerebbero.
            property real rightEdge: root.activeIndex * root.slot + root.activeSlotWidth
            // Direzione dell'ultimo spostamento: decide quale bordo è "in testa".
            property bool movingRight: true

            x: leftEdge
            width: rightEdge - leftEdge
            height: root.slot
            radius: height / 2
            color: Theme.primary

            Behavior on leftEdge {
                SpatialAnim {
                    speed: indicator.movingRight ? "slow" : "fast"
                }
            }
            Behavior on rightEdge {
                SpatialAnim {
                    speed: indicator.movingRight ? "fast" : "slow"
                }
            }
        }

        Repeater {
            model: Workspaces.shownCount

            WorkspaceSlot {
                required property int index

                wsId: index + 1
                active: wsId === root.activeId
                occupied: Workspaces.isOccupied(wsId)
                x: index * root.slot + (index > root.activeIndex ? root.activeSlotWidth - root.slot : 0)
                width: active ? root.activeSlotWidth : root.slot
                height: root.slot
                onClicked: Workspaces.focus(wsId)

                Behavior on x {
                    SpatialAnim {}
                }
                Behavior on width {
                    SpatialAnim {}
                }
            }
        }
    }

    // La direzione va calcolata PRIMA che i Behavior partano: per questo la
    // impostiamo quando cambia l'attivo, confrontando con la posizione corrente.
    onActiveIndexChanged: indicator.movingRight = activeIndex * slot >= indicator.x

    // Le rotelline "a scatti" danno 120 per tacca; i touchpad tanti valori piccoli;
    // scorrendo veloce un solo evento può valere più tacche (240, 360…).
    // Accumuliamo e consumiamo TUTTE le tacche intere, non una sola per evento.
    property real _wheelAcc: 0
    // Destinazione dell'ultimo scroll, non ancora confermata da Hyprland. Scorrendo veloce
    // arrivano eventi prima che `activeId` si aggiorni: partire da qui evita di "perdere" passi.
    property int _pendingId: -1

    Timer {
        id: pendingReset

        interval: 400
        onTriggered: root._pendingId = -1
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            root._wheelAcc += event.angleDelta.y;
            const steps = Math.trunc(root._wheelAcc / 120);
            if (steps === 0)
                return;
            root._wheelAcc -= steps * 120;
            // Rotellina in su (delta positivo) = workspace con numero più alto.
            // Niente giro dall'ultimo al primo; in su si può creare UN workspace nuovo
            // dopo l'ultimo con finestre (vedi Workspaces.scrollLimit).
            const base = root._pendingId > 0 ? root._pendingId : root.activeId;
            const target = Math.max(1, Math.min(Workspaces.scrollLimit, base + steps));
            if (target !== base) {
                root._pendingId = target;
                Workspaces.focus(target);
            }
            pendingReset.restart();
        }
    }
}
