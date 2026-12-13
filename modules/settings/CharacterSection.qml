// Sezione Personaggio: la stessa griglia dell'angolo dei temi (avatar, nome, palette).
// Clic = tutta la shell cambia colori con una transizione.
import QtQuick
import qs.common
import qs.modules.themes

Column {
    spacing: Theme.spacing.xl

    SectionTitle {
        title: "Personaggio"
        subtitle: "Colori, forme e font della shell seguono il personaggio scelto (anche con SUPER+.)"
    }

    SettingsCard {
        width: parent.width

        Item {
            width: parent.width
            height: grid.height + Theme.spacing.lg * 2

            CharacterGrid {
                id: grid

                anchors.centerIn: parent
                width: parent.width - Theme.spacing.lg * 2
                height: Math.ceil(count / Theme.themes.characterColumns) * cellHeight
                interactive: false
            }
        }
    }
}
