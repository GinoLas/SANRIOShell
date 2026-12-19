// Legge da generated/<id>.<mode>.json una palette Material 3 prodotta da matugen
// (vedi scripts/generate-palettes.sh). Se il file manca, chiede a PaletteGenerator di
// crearlo e poi lo rilegge. Usato solo da Theme: i colori "veri" si leggono da Theme.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

FileView {
    id: root

    required property string characterId
    required property bool dark

    path: Quickshell.shellPath(`generated/${characterId}.${dark ? "dark" : "light"}.json`)
    watchChanges: true
    onFileChanged: reload()
    printErrors: false
    onLoadFailed: error => {
        if (error === FileViewError.FileNotFound)
            PaletteGenerator.generate(characterId);
    }

    // FileView mette i figli nel suo `adapter`: Connections va quindi in una proprietà.
    readonly property Connections _generatorWatcher: Connections {
        target: PaletteGenerator
        function onFinished(): void {
            root.reload();
        }
    }

    // Una proprietà per ruolo colore, con lo stesso nome (snake_case) della chiave nel JSON.
    // I valori iniziali (palette chiara di My Melody) evitano il nero prima del caricamento.
    adapter: JsonAdapter {
        property string primary: "#8a4a65"
        property string on_primary: "#ffffff"
        property string primary_container: "#ffd9e5"
        property string on_primary_container: "#390721"
        property string secondary: "#735761"
        property string on_secondary: "#ffffff"
        property string secondary_container: "#ffd9e5"
        property string on_secondary_container: "#2a151e"
        property string tertiary: "#7e5537"
        property string on_tertiary: "#ffffff"
        property string tertiary_container: "#ffdcc5"
        property string on_tertiary_container: "#301400"
        property string error: "#ba1a1a"
        property string on_error: "#ffffff"
        property string error_container: "#ffdad6"
        property string on_error_container: "#410002"
        property string surface: "#fff8f8"
        property string on_surface: "#21191c"
        property string surface_variant: "#f2dee3"
        property string on_surface_variant: "#514347"
        property string surface_dim: "#e6d6da"
        property string surface_bright: "#fff8f8"
        property string surface_container_lowest: "#ffffff"
        property string surface_container_low: "#fff0f3"
        property string surface_container: "#faeaed"
        property string surface_container_high: "#f4e4e8"
        property string surface_container_highest: "#eedfe2"
        property string inverse_surface: "#372e31"
        property string inverse_on_surface: "#fdedf0"
        property string inverse_primary: "#ffb0ce"
        // Ruoli "fixed": uguali in chiaro e scuro (es. orologio del desktop sopra lo sfondo).
        property string primary_fixed: "#ffd9e5"
        property string primary_fixed_dim: "#ffb0ce"
        property string secondary_fixed_dim: "#e1bdc9"
        property string tertiary_fixed: "#ffdcc5"
        property string tertiary_fixed_dim: "#f1bc96"
        property string outline: "#837378"
        property string outline_variant: "#d5c2c7"
        property string shadow: "#000000"
        property string scrim: "#000000"
    }
}
