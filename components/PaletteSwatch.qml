// Anteprima della palette di un personaggio: quattro pallini (primary, secondary, tertiary,
// container) letti da generated/<id>.<light|dark>.json, nella modalità colore in uso.
// Se la palette non è ancora stata generata, un solo pallino col colore "seme" del personaggio.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Row {
    id: root

    required property var character
    // Stessa regola di Theme.dark, ma per questo personaggio.
    readonly property bool dark: Settings.colorMode === "dark" || (Settings.colorMode === "auto" && character.darkMode === true)
    property var colors: []

    spacing: Theme.spacing.xxs

    FileView {
        path: Quickshell.shellPath(`generated/${root.character.id}.${root.dark ? "dark" : "light"}.json`)
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const p = JSON.parse(text());
            root.colors = [p.primary, p.secondary, p.tertiary, p.primary_container];
        }
        onLoadFailed: root.colors = [root.character.seedColor]
    }

    Repeater {
        model: root.colors

        Rectangle {
            required property string modelData

            width: Theme.themes.swatchSize
            height: width
            radius: width / 2
            color: modelData
            border.width: 1
            border.color: Theme.outlineVariant
        }
    }
}
