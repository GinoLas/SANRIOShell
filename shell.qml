// Punto d'ingresso della shell.
// Qui si istanziano soltanto i moduli: tutta la logica vive in common/, services/,
// components/ e modules/.
//@ pragma UseQApplication

import QtQuick
import Quickshell
import qs.modules
import qs.modules.bar

ShellRoot {
    // Una barra per ogni monitor: Variants crea un BarWindow per ogni elemento del
    // modello (gli schermi) e lo distrugge se il monitor viene scollegato.
    Variants {
        model: Quickshell.screens

        BarWindow {}
    }

    ShellIpc {}
}
