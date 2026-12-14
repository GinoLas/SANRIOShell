// Calendario mensile: si espande dalla pill dell'orologio.
// Frecce o rotellina per cambiare mese (la griglia scivola nella direzione giusta),
// "Oggi" per tornare al mese corrente. In fondo il timer pomodoro (Spazio: avvia/pausa). Settimana da lunedì, nomi in italiano (locale di sistema).
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

Item {
    id: root

    readonly property date today: clock.date
    // Mese mostrato: primo giorno del mese.
    property date shownMonth: new Date(today.getFullYear(), today.getMonth(), 1)
    readonly property bool isCurrentMonth: shownMonth.getFullYear() === today.getFullYear() && shownMonth.getMonth() === today.getMonth()
    // +1 / -1: direzione dell'ultimo cambio, per l'animazione.
    property int direction: 0

    function changeMonth(delta: int): void {
        direction = delta;
        shownMonth = new Date(shownMonth.getFullYear(), shownMonth.getMonth() + delta, 1);
    }

    function goToday(): void {
        const t = new Date(today.getFullYear(), today.getMonth(), 1);
        direction = t > shownMonth ? 1 : -1;
        shownMonth = t;
    }

    implicitWidth: grid.implicitWidth
    implicitHeight: content.implicitHeight

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Column {
        id: content

        width: parent.width
        spacing: Theme.spacing.md

        PanelHeader {
            width: parent.width
            // "domenica 13 dicembre"
            title: {
                const s = Qt.locale().toString(root.today, "dddd d MMMM");
                return s.charAt(0).toUpperCase() + s.slice(1);
            }
            subtitle: Qt.locale().toString(root.today, Settings.clock.use24h ? "HH:mm · yyyy" : "h:mm AP · yyyy")
            onClicked: GlobalStates.close()
        }

        // Navigazione: mese e anno, "Oggi", frecce.
        Item {
            width: parent.width
            height: Theme.iconButtonSize

            StyledText {
                anchors.left: parent.left
                anchors.leftMargin: Theme.spacing.sm
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    const s = Qt.locale().toString(root.shownMonth, "MMMM yyyy");
                    return s.charAt(0).toUpperCase() + s.slice(1);
                }
                font.pixelSize: Theme.font.titleMedium
                font.weight: Theme.weight.semibold
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacing.xs

                IconButton {
                    visible: !root.isCurrentMonth
                    icon: "today"
                    flat: true
                    onClicked: root.goToday()
                }
                IconButton {
                    icon: "chevron_left"
                    flat: true
                    onClicked: root.changeMonth(-1)
                }
                IconButton {
                    icon: "chevron_right"
                    flat: true
                    onClicked: root.changeMonth(1)
                }
            }
        }

        CalendarGrid {
            id: grid

            month: root.shownMonth
            today: root.today
            direction: root.direction
            onScrolled: steps => root.changeMonth(-steps)
        }

        PomodoroCard {
            width: parent.width
        }
    }

    // Tastiera: frecce sinistra/destra = mese precedente/successivo, Home = oggi.
    focus: true
    Keys.onLeftPressed: changeMonth(-1)
    Keys.onRightPressed: changeMonth(1)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) {
            goToday();
            event.accepted = true;
        } else if (event.key === Qt.Key_Space) {
            Pomodoro.toggle();
            event.accepted = true;
        }
    }
}
