// Griglia dei giorni di un mese (6 settimane × 7 giorni, da lunedì).
// Oggi = cerchio pieno primary; giorni di altri mesi attenuati; weekend in colore terziario.
// Al cambio di mese la griglia scivola e sfuma nella direzione dello spostamento.
import QtQuick
import qs.common
import qs.components

Column {
    id: root

    property date month: new Date()
    property date today: new Date()
    property int direction: 0
    readonly property int cell: Theme.iconButtonSize

    // +1 = rotellina su (→ mese precedente, come scorrere un elenco verso l'alto).
    signal scrolled(int steps)

    // Primo lunedì da mostrare (può cadere nel mese precedente).
    readonly property date start: {
        const first = new Date(month.getFullYear(), month.getMonth(), 1);
        const offset = (first.getDay() + 6) % 7;   // getDay(): 0 = domenica → lunedì = 0
        return new Date(first.getFullYear(), first.getMonth(), 1 - offset);
    }

    spacing: Theme.spacing.xxs

    // Iniziali dei giorni della settimana (dal locale: "lun" → "L").
    Row {
        Repeater {
            model: 7

            StyledText {
                required property int index

                width: root.cell
                horizontalAlignment: Text.AlignHCenter
                // 2024-01-01 era un lunedì: comodo per ricavare i nomi in ordine.
                text: Qt.locale().toString(new Date(2024, 0, 1 + index), "ddd").charAt(0).toUpperCase()
                color: index >= 5 ? Theme.tertiary : Theme.onSurfaceVariant
                font.pixelSize: Theme.font.labelMedium
                font.weight: Theme.weight.semibold
            }
        }
    }

    Grid {
        id: days

        columns: 7

        // Animazione di cambio mese: riparte da spostato+trasparente e torna al posto.
        transform: Translate {
            id: shift
        }

        Connections {
            target: root
            function onMonthChanged(): void {
                slide.restart();
            }
        }

        ParallelAnimation {
            id: slide

            SpatialAnim {
                target: shift
                property: "x"
                from: root.direction * root.cell * 1.5
                to: 0
            }
            EffectAnim {
                target: days
                property: "opacity"
                from: 0
                to: 1
            }
        }

        Repeater {
            model: 42

            Item {
                id: day

                required property int index
                readonly property date date: new Date(root.start.getFullYear(), root.start.getMonth(), root.start.getDate() + index)
                readonly property bool inMonth: date.getMonth() === root.month.getMonth()
                readonly property bool isToday: date.toDateString() === root.today.toDateString()
                readonly property bool weekend: index % 7 >= 5

                width: root.cell
                height: root.cell

                Rectangle {
                    anchors.centerIn: parent
                    width: root.cell - Theme.spacing.xs
                    height: width
                    radius: width / 2
                    color: day.isToday ? Theme.primary : "transparent"
                }

                StyledText {
                    anchors.centerIn: parent
                    text: day.date.getDate()
                    opacity: day.inMonth ? 1 : Theme.opacity.disabled
                    color: day.isToday ? Theme.onPrimary : day.weekend ? Theme.tertiary : Theme.onSurface
                    font.weight: day.isToday ? Theme.weight.bold : Theme.weight.regular
                }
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
                root.scrolled(steps);
            }
        }
    }
}
