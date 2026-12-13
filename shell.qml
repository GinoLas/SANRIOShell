// Punto d'ingresso della shell.
// Qui si istanziano soltanto i moduli: tutta la logica vive in common/, services/,
// components/ e modules/.
//@ pragma UseQApplication
// Tema di icone per tray e menu: senza, Qt trova solo "hicolor" e molte icone mancano.
//@ pragma IconTheme breeze

import QtQuick
import Quickshell
import qs.modules
import qs.modules.bar
import qs.modules.osd
import qs.modules.notifications
import qs.modules.lock
import qs.modules.session
import qs.modules.background
import qs.modules.settings

ShellRoot {
    // Sfondo del desktop, uno per monitor (sotto tutte le finestre).
    Variants {
        model: Quickshell.screens

        Background {}
    }

    // Una barra per ogni monitor: Variants crea un BarWindow per ogni elemento del
    // modello (gli schermi) e lo distrugge se il monitor viene scollegato.
    Variants {
        model: Quickshell.screens

        BarWindow {}
    }

    // OSD di volume e luminosità (uno solo, sul monitor col focus).
    Osd {}

    // Toast delle notifiche (sul monitor col focus). Crea anche il server delle notifiche.
    NotificationPopups {}

    // Menu sessione (SUPER+Esc) e blocco schermo (su tutti i monitor).
    SessionMenu {}
    Lockscreen {}

    // Menu della shell (SUPER+,).
    SettingsWindow {}

    ShellIpc {}
}
