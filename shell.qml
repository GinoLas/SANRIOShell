// Punto d'ingresso della shell.
// Qui si istanziano soltanto i moduli: tutta la logica vive in common/, services/,
// components/ e modules/.
//@ pragma UseQApplication
// Tema di icone per tray e menu: senza, Qt trova solo "hicolor" e molte icone mancano.
//@ pragma IconTheme breeze
// Disegna con la grafica integrata (Mesa/Intel), come Hyprland: senza, la libreria EGL sceglie
// il driver NVIDIA, che tiene sveglia la scheda dedicata e porta la memoria da ~0,5 a ~1,5 GB.
//@ pragma Env __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json

import QtQuick
import Quickshell
import qs.common
import qs.services
import qs.modules
import qs.modules.bar
import qs.modules.osd
import qs.modules.notifications
import qs.modules.lock
import qs.modules.session
import qs.modules.background
import qs.modules.settings

ShellRoot {
    // Schermata di accesso SDDM allineata a tema, sfondo e foto (singleton: va "toccato" per crearlo).
    readonly property bool sddmSync: SddmSync.state !== ""

    // Sfondo del desktop, uno per monitor (sotto tutte le finestre).
    Variants {
        model: Quickshell.screens

        Background {}
    }

    // Widget del desktop (orologio, meteo, musica) nei workspace vuoti, sopra lo sfondo.
    Variants {
        model: Quickshell.screens

        DesktopWidgets {}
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

    // Panoramica dei workspace (SUPER+Tab): creata solo mentre è aperta.
    LazyLoader {
        active: GlobalStates.overviewOpen

        OverviewWindow {}
    }

    // Selezione dello screenshot (Stamp, SUPER+SHIFT+P).
    ScreenshotOverlay {}

    // Agente polkit: finestra della password quando un programma chiede i permessi di amministratore.
    PolkitDialog {}

    // Menu della shell (SUPER+,): creato solo mentre è aperto (risparmia memoria).
    LazyLoader {
        active: GlobalStates.settingsOpen

        SettingsWindow {}
    }

    ShellIpc {}
}
