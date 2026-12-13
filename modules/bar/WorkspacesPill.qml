// Pill dei workspace di Hyprland. Un workspace vuoto è un pallino; uno con finestre mostra le
// icone delle sue app (al massimo Theme.bar.appIcons); quello attivo è una pillola col numero
// (e le icone), che "scivola" sul nuovo workspace. Gli slot hanno quindi larghezze diverse.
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
    // Margine ai lati delle icone: le centra in uno slot quadrato.
    readonly property int iconPad: (slot - Theme.bar.appIconSize) / 2

    // App di ogni workspace, larghezza di ogni slot e posizione: calcolate dalle destinazioni
    // (non dai valori animati), così indicatore e slot arrivano insieme nel punto giusto.
    readonly property var appLists: Array.from({
        length: Workspaces.shownCount
    }, (_, i) => Workspaces.appsIn(i + 1, Theme.bar.appIcons))
    readonly property var widths: appLists.map((apps, i) => slotWidth(i + 1, apps.length))
    readonly property var offsets: widths.map((_, i) => widths.slice(0, i).reduce((a, b) => a + b, 0))

    function slotWidth(wsId: int, apps: int): int {
        const active = wsId === activeId;
        if (apps === 0)
            return active ? activeSlotWidth : slot;
        const icons = apps * Theme.bar.appIconSize + (apps - 1) * Theme.bar.appIconGap;
        const number = active ? Theme.bar.wsNumberWidth + Theme.spacing.xs : 0;
        return Math.max(slot, number + icons + iconPad * 2);
    }

    padding: Theme.spacing.xs
    spacing: 0

    Item {
        id: track

        implicitWidth: root.widths.reduce((a, b) => a + b, 0)
        implicitHeight: root.slot

        // Indicatore dell'attivo: bordi sinistro e destro animati separatamente.
        Rectangle {
            id: indicator

            property real leftEdge: root.offsets[root.activeIndex] ?? 0
            // Calcolato dalla destinazione, non da leftEdge: leftEdge letto qui sarebbe il
            // valore già animato e i due ritardi si sommerebbero.
            property real rightEdge: (root.offsets[root.activeIndex] ?? 0) + (root.widths[root.activeIndex] ?? root.activeSlotWidth)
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
                apps: root.appLists[index] ?? []
                x: root.offsets[index] ?? 0
                width: root.widths[index] ?? root.slot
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
    // (Si confronta con l'indice precedente: le posizioni dipendono a loro volta dall'attivo.)
    property int _lastIndex: activeIndex
    onActiveIndexChanged: {
        indicator.movingRight = activeIndex >= _lastIndex;
        _lastIndex = activeIndex;
    }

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
