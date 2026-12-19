pragma Singleton
// Il tema della shell: colori M3 del personaggio attivo + token di forma, spazio e testo.
// Tutti i componenti prendono da qui i valori di design (mai numeri o colori scritti a mano).
// I colori hanno un Behavior: quando cambia personaggio sfumano verso la nuova palette.

import QtQuick
import Quickshell

Singleton {
    id: root

    // Scuro se forzato dalle impostazioni, oppure (in "auto") se lo prevede il personaggio.
    readonly property bool dark: Settings.colorMode === "dark" || (Settings.colorMode === "auto" && Characters.darkMode)

    PaletteData {
        id: paletteData
        characterId: Characters.currentId
        dark: root.dark
    }

    // ── Ruoli colore Material 3 ────────────────────────────────────────────
    // Ogni ruolo ha una copia interna "_ruolo" che si anima (Behavior) verso il valore
    // della palette; la proprietà pubblica "ruolo" la rispecchia.
    // Perché non un Behavior direttamente sul ruolo? In QML un nome "on" + Maiuscola
    // (onPrimary…) viene letto come gestore di segnale: un Behavior o un valore iniziale
    // su quelle proprietà non funzionano (il Behavior manda addirittura in crash il motore).
    // Per questo i ruoli "on…" vengono collegati in Component.onCompleted.
    property color _primary: paletteData.adapter.primary
    Behavior on _primary {
        ThemeColorAnim {}
    }
    property color _onPrimary: paletteData.adapter.on_primary
    Behavior on _onPrimary {
        ThemeColorAnim {}
    }
    property color _primaryContainer: paletteData.adapter.primary_container
    Behavior on _primaryContainer {
        ThemeColorAnim {}
    }
    property color _onPrimaryContainer: paletteData.adapter.on_primary_container
    Behavior on _onPrimaryContainer {
        ThemeColorAnim {}
    }
    property color _secondary: paletteData.adapter.secondary
    Behavior on _secondary {
        ThemeColorAnim {}
    }
    property color _onSecondary: paletteData.adapter.on_secondary
    Behavior on _onSecondary {
        ThemeColorAnim {}
    }
    property color _secondaryContainer: paletteData.adapter.secondary_container
    Behavior on _secondaryContainer {
        ThemeColorAnim {}
    }
    property color _onSecondaryContainer: paletteData.adapter.on_secondary_container
    Behavior on _onSecondaryContainer {
        ThemeColorAnim {}
    }
    property color _tertiary: paletteData.adapter.tertiary
    Behavior on _tertiary {
        ThemeColorAnim {}
    }
    property color _onTertiary: paletteData.adapter.on_tertiary
    Behavior on _onTertiary {
        ThemeColorAnim {}
    }
    property color _tertiaryContainer: paletteData.adapter.tertiary_container
    Behavior on _tertiaryContainer {
        ThemeColorAnim {}
    }
    property color _onTertiaryContainer: paletteData.adapter.on_tertiary_container
    Behavior on _onTertiaryContainer {
        ThemeColorAnim {}
    }
    property color _error: paletteData.adapter.error
    Behavior on _error {
        ThemeColorAnim {}
    }
    property color _onError: paletteData.adapter.on_error
    Behavior on _onError {
        ThemeColorAnim {}
    }
    property color _errorContainer: paletteData.adapter.error_container
    Behavior on _errorContainer {
        ThemeColorAnim {}
    }
    property color _onErrorContainer: paletteData.adapter.on_error_container
    Behavior on _onErrorContainer {
        ThemeColorAnim {}
    }
    property color _surface: paletteData.adapter.surface
    Behavior on _surface {
        ThemeColorAnim {}
    }
    property color _onSurface: paletteData.adapter.on_surface
    Behavior on _onSurface {
        ThemeColorAnim {}
    }
    property color _surfaceVariant: paletteData.adapter.surface_variant
    Behavior on _surfaceVariant {
        ThemeColorAnim {}
    }
    property color _onSurfaceVariant: paletteData.adapter.on_surface_variant
    Behavior on _onSurfaceVariant {
        ThemeColorAnim {}
    }
    property color _surfaceDim: paletteData.adapter.surface_dim
    Behavior on _surfaceDim {
        ThemeColorAnim {}
    }
    property color _surfaceBright: paletteData.adapter.surface_bright
    Behavior on _surfaceBright {
        ThemeColorAnim {}
    }
    property color _surfaceContainerLowest: paletteData.adapter.surface_container_lowest
    Behavior on _surfaceContainerLowest {
        ThemeColorAnim {}
    }
    property color _surfaceContainerLow: paletteData.adapter.surface_container_low
    Behavior on _surfaceContainerLow {
        ThemeColorAnim {}
    }
    property color _surfaceContainer: paletteData.adapter.surface_container
    Behavior on _surfaceContainer {
        ThemeColorAnim {}
    }
    property color _surfaceContainerHigh: paletteData.adapter.surface_container_high
    Behavior on _surfaceContainerHigh {
        ThemeColorAnim {}
    }
    property color _surfaceContainerHighest: paletteData.adapter.surface_container_highest
    Behavior on _surfaceContainerHighest {
        ThemeColorAnim {}
    }
    property color _inverseSurface: paletteData.adapter.inverse_surface
    Behavior on _inverseSurface {
        ThemeColorAnim {}
    }
    property color _inverseOnSurface: paletteData.adapter.inverse_on_surface
    Behavior on _inverseOnSurface {
        ThemeColorAnim {}
    }
    property color _inversePrimary: paletteData.adapter.inverse_primary
    Behavior on _inversePrimary {
        ThemeColorAnim {}
    }
    property color _primaryFixed: paletteData.adapter.primary_fixed
    Behavior on _primaryFixed {
        ThemeColorAnim {}
    }
    property color _primaryFixedDim: paletteData.adapter.primary_fixed_dim
    Behavior on _primaryFixedDim {
        ThemeColorAnim {}
    }
    property color _secondaryFixedDim: paletteData.adapter.secondary_fixed_dim
    Behavior on _secondaryFixedDim {
        ThemeColorAnim {}
    }
    property color _tertiaryFixed: paletteData.adapter.tertiary_fixed
    Behavior on _tertiaryFixed {
        ThemeColorAnim {}
    }
    property color _tertiaryFixedDim: paletteData.adapter.tertiary_fixed_dim
    Behavior on _tertiaryFixedDim {
        ThemeColorAnim {}
    }
    property color _outline: paletteData.adapter.outline
    Behavior on _outline {
        ThemeColorAnim {}
    }
    property color _outlineVariant: paletteData.adapter.outline_variant
    Behavior on _outlineVariant {
        ThemeColorAnim {}
    }
    property color _shadow: paletteData.adapter.shadow
    Behavior on _shadow {
        ThemeColorAnim {}
    }
    property color _scrim: paletteData.adapter.scrim
    Behavior on _scrim {
        ThemeColorAnim {}
    }

    readonly property color primary: _primary
    property color onPrimary
    readonly property color primaryContainer: _primaryContainer
    property color onPrimaryContainer
    readonly property color secondary: _secondary
    property color onSecondary
    readonly property color secondaryContainer: _secondaryContainer
    property color onSecondaryContainer
    readonly property color tertiary: _tertiary
    property color onTertiary
    readonly property color tertiaryContainer: _tertiaryContainer
    property color onTertiaryContainer
    readonly property color error: _error
    property color onError
    readonly property color errorContainer: _errorContainer
    property color onErrorContainer
    readonly property color surface: _surface
    property color onSurface
    readonly property color surfaceVariant: _surfaceVariant
    property color onSurfaceVariant
    readonly property color surfaceDim: _surfaceDim
    readonly property color surfaceBright: _surfaceBright
    readonly property color surfaceContainerLowest: _surfaceContainerLowest
    readonly property color surfaceContainerLow: _surfaceContainerLow
    readonly property color surfaceContainer: _surfaceContainer
    readonly property color surfaceContainerHigh: _surfaceContainerHigh
    readonly property color surfaceContainerHighest: _surfaceContainerHighest
    readonly property color inverseSurface: _inverseSurface
    readonly property color inverseOnSurface: _inverseOnSurface
    readonly property color inversePrimary: _inversePrimary
    readonly property color primaryFixed: _primaryFixed
    readonly property color primaryFixedDim: _primaryFixedDim
    readonly property color secondaryFixedDim: _secondaryFixedDim
    readonly property color tertiaryFixed: _tertiaryFixed
    readonly property color tertiaryFixedDim: _tertiaryFixedDim
    readonly property color outline: _outline
    readonly property color outlineVariant: _outlineVariant
    readonly property color shadow: _shadow
    readonly property color scrim: _scrim

    Component.onCompleted: {
        onPrimary = Qt.binding(() => _onPrimary);
        onPrimaryContainer = Qt.binding(() => _onPrimaryContainer);
        onSecondary = Qt.binding(() => _onSecondary);
        onSecondaryContainer = Qt.binding(() => _onSecondaryContainer);
        onTertiary = Qt.binding(() => _onTertiary);
        onTertiaryContainer = Qt.binding(() => _onTertiaryContainer);
        onError = Qt.binding(() => _onError);
        onErrorContainer = Qt.binding(() => _onErrorContainer);
        onSurface = Qt.binding(() => _onSurface);
        onSurfaceVariant = Qt.binding(() => _onSurfaceVariant);
    }

    // ── Forma: raggi degli angoli (dp) ───────────────────────────────────
    readonly property QtObject shape: QtObject {
        readonly property int none: 0
        readonly property int extraSmall: 4
        readonly property int small: 8
        readonly property int medium: 12
        readonly property int large: 16
        readonly property int largeIncreased: 20
        readonly property int extraLarge: 28
        readonly property int extraLargeIncreased: 32
        readonly property int extraExtraLarge: 48
        // "full" = pillola/cerchio: il raggio viene limitato a metà del lato più corto.
        readonly property int full: 9999
        // Forma "square" di foto profilo e santino: raggio = questa frazione del lato.
        readonly property real avatarSquareRatio: 0.28
    }
    // Forme offerte per foto profilo e santino.
    readonly property var avatarShapes: ["circle", "square", "cookie9", "cookie12", "flower", "clover"]

    // ── Spaziature (dp) ──────────────────────────────────────────────────
    readonly property QtObject spacing: QtObject {
        readonly property int xxs: 2
        readonly property int xs: 4
        readonly property int sm: 8
        readonly property int md: 12
        readonly property int lg: 16
        readonly property int xl: 24
        readonly property int xxl: 32
    }

    // ── Tipografia ───────────────────────────────────────────────────────
    readonly property string fontFamily: "Roboto Flex"
    // I titoli usano il font del personaggio, se ne definisce uno.
    readonly property string titleFontFamily: Characters.font !== "" ? Characters.font : fontFamily
    readonly property string iconFontFamily: "Material Symbols Rounded"

    // Scala tipografica M3 (dimensioni in px logici).
    readonly property QtObject font: QtObject {
        readonly property int displayLarge: 57
        readonly property int displayMedium: 45
        readonly property int displaySmall: 36
        readonly property int headlineLarge: 32
        readonly property int headlineMedium: 28
        readonly property int headlineSmall: 24
        readonly property int titleLarge: 22
        readonly property int titleMedium: 16
        readonly property int titleSmall: 14
        readonly property int bodyLarge: 16
        readonly property int bodyMedium: 14
        readonly property int bodySmall: 12
        readonly property int labelLarge: 14
        readonly property int labelMedium: 12
        readonly property int labelSmall: 11
    }

    readonly property QtObject weight: QtObject {
        readonly property int regular: Font.Normal
        readonly property int medium: Font.Medium
        readonly property int semibold: Font.DemiBold
        readonly property int bold: Font.Bold
    }

    // ── Icone ────────────────────────────────────────────────────────────
    readonly property QtObject icon: QtObject {
        readonly property int small: 18
        readonly property int medium: 22
        readonly property int large: 28
    }

    // ── Pannelli espansi dalla barra ───────────────────────────────────────
    readonly property QtObject panel: QtObject {
        readonly property int padding: root.spacing.lg
        readonly property int radius: root.shape.extraLarge
        // Spazio verticale tra le sezioni di un pannello.
        readonly property int sectionGap: root.spacing.lg
        // Distanza minima del pannello dal fondo dello schermo.
        readonly property int screenMargin: root.spacing.xl
    }

    // ── Slider M3 Expressive ──────────────────────────────────────────────
    readonly property QtObject slider: QtObject {
        readonly property int trackHeight: 40
        readonly property int handleWidth: 4
        readonly property int handlePressedWidth: 2
        readonly property int handleGap: 6
        readonly property int trackRadius: root.shape.medium
        // Angoli "interni", vicino alla maniglia: piccoli, per il contrasto di forma Expressive.
        readonly property int innerRadius: root.shape.extraSmall / 2
    }

    // ── Musica ────────────────────────────────────────────────────────────
    // Quick settings e pagine collegate (Suono, Wi-Fi, Bluetooth): stessa larghezza, così
    // passando da una pagina all'altra cambia solo l'altezza.
    readonly property QtObject quickSettings: QtObject {
        readonly property int width: 380
        readonly property int tileHeight: 68
        readonly property int tileIconSize: 40
        readonly property int avatarSize: 48
        readonly property int rowHeight: 56
        // Altezza massima delle liste (reti, dispositivi) prima di scorrere.
        readonly property int listMaxHeight: 320
        readonly property int switchWidth: 52
        readonly property int switchHeight: 32
        readonly property int fieldHeight: 48
        // Pagina "Foto profilo".
        readonly property int avatarLargeSize: 96
        readonly property int avatarColumns: 4
        readonly property int avatarGridHeight: 260
        // Lato del quadrato salvato in ~/.face.
        readonly property int avatarSaveSize: 512
        // Pagina "Prestazioni": riquadri con il valore, barretta di riempimento, storico della CPU.
        readonly property int meterHeight: 6
        readonly property int historyHeight: 56
        readonly property int historyBarGap: 2
        readonly property int processValueWidth: 64
    }

    // Blocco schermo.
    readonly property QtObject lock: QtObject {
        readonly property int clockSize: 120
        readonly property int avatarSize: 128
        readonly property int characterSize: 132
        readonly property int fieldWidth: 340
        readonly property int fieldHeight: 56
        readonly property int blur: 64
        readonly property real scrimOpacity: 0.35
        // Ampiezza (px) della "scossa" del campo dopo una password sbagliata.
        readonly property int shake: 14
    }

    // Menu della shell (SUPER+,): finestra delle impostazioni.
    readonly property QtObject settings: QtObject {
        // Anteprima del santino nella sezione Desktop.
        readonly property int santinoPreview: 56
        readonly property int width: 960
        readonly property int height: 680
        readonly property int navWidth: 232
        readonly property int navItemHeight: 52
        readonly property int rowMinHeight: 64
        readonly property int contentMaxWidth: 640
        readonly property int avatarSize: 112
        readonly property int pickerColumns: 5
        readonly property int cropSize: 360
    }

    // Menu sessione (SUPER+Esc).
    readonly property QtObject session: QtObject {
        readonly property int buttonSize: 128
        readonly property int iconSize: 36
        readonly property int columns: 3
        readonly property int avatarSize: 96
        readonly property real scrimOpacity: 0.5
    }

    // Indicatore privacy (microfono in uso): arancio come su iOS/Android, mescolato alla superficie
    // del tema per lo sfondo, così resta in armonia col personaggio.
    readonly property QtObject privacy: QtObject {
        readonly property color mic: "#ff9800"
        readonly property color container: Qt.tint(root.surfaceContainer, Qt.rgba(1, 0.6, 0, root.dark ? 0.22 : 0.3))
    }

    // Meteo: pill e pannello si tingono del colore della condizione, mescolato alla superficie
    // del tema (Qt.tint) così resta in armonia col personaggio e il testo resta leggibile.
    readonly property QtObject weather: QtObject {
        readonly property int panelWidth: 360
        readonly property int iconLarge: 64
        readonly property int hourWidth: 52
        readonly property real tint: root.dark ? 0.28 : 0.38
        readonly property color clear: "#ffb300"
        readonly property color partly: "#f6c15b"
        readonly property color cloudy: "#90a4ae"
        readonly property color fog: "#b0bec5"
        readonly property color rain: "#42a5f5"
        readonly property color snow: "#b3e5fc"
        readonly property color storm: "#7e57c2"
        readonly property color night: "#3f51b5"
    }

    // Widget sullo sfondo dei workspace vuoti (modules/background/Desktop*).
    readonly property QtObject desktop: QtObject {
        readonly property int clockSize: 120
        readonly property int weatherWidth: 300
        readonly property int iconLarge: 72
        readonly property real cardOpacity: 0.94
        // Ombra del testo dell'orologio, che sta direttamente sullo sfondo.
        readonly property color textShadow: Qt.rgba(0, 0, 0, 0.55)
        // Dimensioni dell'orologio (S/M/L) e assi di Roboto Flex (peso, larghezza) per lo stile Pixel.
        readonly property var clockSizes: ({
                s: 110,
                m: 160,
                l: 220
            })
        readonly property int clockWeight: 900
        readonly property int clockWidth: 120
        // Righe dell'orologio "stacked" sovrapposte di questa frazione della dimensione.
        readonly property real clockStackOverlap: 0.3
        // Dimensioni a scatti, uguali per tutti i widget (così restano proporzionati fra loro):
        // fattori rispetto alla misura di base. Si cambiano con Ctrl+rotellina o l'angolo.
        readonly property var sizeSteps: [0.6, 0.8, 1, 1.25, 1.5, 2]
        // Trascinando, l'angolo si aggancia a questa griglia (se non c'è una guida più vicina).
        readonly property int snap: 16
        // Guide: entro questa distanza un bordo/centro si allinea a quello di un altro widget, del
        // centro dello schermo o del margine; "gap" = spazio fra due widget messi accanto.
        readonly property int snapDistance: 14
        readonly property int gap: 16
        readonly property int margin: 32
        readonly property int guideWidth: 1
        // Maniglia di ridimensionamento nell'angolo in basso a destra.
        readonly property int gripSize: 28
        // Rotellina: angleDelta di una tacca (i touchpad mandano frazioni, che si sommano).
        readonly property int wheelNotch: 120
        // Lato del santino alla misura di base.
        readonly property int santinoSize: 220
    }

    // Timer pomodoro nel pannello del calendario.
    readonly property QtObject pomodoro: QtObject {
        readonly property int timeSize: root.font.displaySmall
        readonly property int dotSize: 8
    }

    // Panoramica dei workspace (SUPER+Tab): miniature dello schermo, in righe da `columns`.
    readonly property QtObject overview: QtObject {
        readonly property int columns: 5
        readonly property real thumbScale: 0.17
        readonly property int gap: root.spacing.lg
        readonly property int appIconSize: 32
    }

    // Richiesta di password di polkit (PolkitDialog).
    readonly property QtObject polkit: QtObject {
        readonly property int width: 420
        readonly property int iconSize: 64
        readonly property int fieldHeight: 52
    }

    // Launcher: si espande dalla lente al centro della barra.
    readonly property QtObject launcher: QtObject {
        readonly property int width: 560
        readonly property int fieldHeight: 56
        readonly property int rowHeight: 56
        readonly property int visibleRows: 7
        readonly property int appIconSize: 32
        readonly property int emojiColumns: 10
        readonly property int emojiCell: 56
        readonly property int emojiVisibleRows: 5
        readonly property int emojiSize: 30
        // Raccolta screenshot (prefisso "@"): miniature 16:9 in colonne, al massimo shotsMax.
        readonly property int shotsColumns: 3
        readonly property int shotsVisibleRows: 3
        readonly property int shotsMax: 60
    }

    // Notifiche: toast in alto a destra e centro notifiche.
    readonly property QtObject notifications: QtObject {
        readonly property int width: 380
        readonly property int iconSize: 40
        readonly property int imageSize: 56
        readonly property int bodyLines: 4
        readonly property int compactBodyLines: 2
        // Toast visibili insieme (i più vecchi spariscono dallo schermo, restano nel centro).
        readonly property int maxToasts: 4
        // Notifiche mostrate per app nel centro prima di "Mostra altre".
        readonly property int perGroup: 3
        readonly property int centerMaxHeight: 560
        // Frazione della larghezza oltre la quale lo swipe chiude il toast.
        readonly property real swipeThreshold: 0.35
    }

    // Angolo dei temi: due colonne (personaggi | sfondi) con altezza fissa e scorrimento interno.
    readonly property QtObject themes: QtObject {
        readonly property int characterColumnWidth: 330
        readonly property int wallpaperColumnWidth: 400
        readonly property int columnGap: root.spacing.xl
        readonly property int listHeight: 380
        readonly property int characterColumns: 3
        readonly property int characterCellHeight: 140
        // Pallini dell'anteprima della palette.
        readonly property int swatchSize: 10
        readonly property int characterAvatarSize: 68
        readonly property int wallpaperColumns: 2
        readonly property int thumbRadius: root.shape.large
        readonly property int selectionWidth: 3
    }

    readonly property QtObject media: QtObject {
        // Larghezza del contenuto del pannello (la copertina grande è quadrata e la riempie).
        readonly property int panelWidth: 340
        // Larghezza massima del titolo che scorre nella pill.
        readonly property int pillTextWidth: 220
        readonly property int coverRadius: root.shape.extraLarge
        readonly property int coverSmallRadius: root.shape.small
        readonly property int controlSize: 56
        readonly property int playWidth: 84
        readonly property int progressHeight: 28
        readonly property int waveAmplitude: 3
        readonly property int waveLength: 28
        readonly property int strokeWidth: 4
        // Layout "copertina intera": pannello quadrato (altezza = larghezza), così la copertina
        // si vede tutta senza tagli; colori sopra l'immagine.
        // Qui il bianco/nero non viene dalla palette: sopra una foto qualsiasi serve
        // il massimo contrasto, a prescindere dal personaggio.
        readonly property int immersiveHeight: panelWidth
        // Testi delle canzoni: dimensione delle righe e opacità di quelle non correnti.
        readonly property int lyricsSize: root.font.titleMedium
        readonly property real lyricsDimmed: 0.5
        readonly property color lyricsScrim: Qt.rgba(0, 0, 0, 0.45)
        // Quanto il colore della copertina tinge pill e pannello musica (come il meteo).
        readonly property real albumTint: root.dark ? 0.32 : 0.4
        readonly property color onImage: "#ffffff"
        readonly property color onImageVariant: Qt.rgba(1, 1, 1, 0.78)
        readonly property color imageButton: Qt.rgba(1, 1, 1, 0.2)
        readonly property color imageTrack: Qt.rgba(1, 1, 1, 0.35)
        readonly property color scrimTop: Qt.rgba(0, 0, 0, 0.45)
        readonly property color scrimMiddle: Qt.rgba(0, 0, 0, 0.15)
        readonly property color scrimBottom: Qt.rgba(0, 0, 0, 0.78)
    }

    // ── Opacità ──────────────────────────────────────────────────────────
    readonly property QtObject opacity: QtObject {
        // Elementi disattivati (valore M3).
        readonly property real disabled: 0.38
        // Testo secondario sopra un colore pieno (es. su primaryContainer).
        readonly property real secondary: 0.8
        // Suggerimenti e scorciatoie, ancora più tenui.
        readonly property real hint: 0.65
        // Velo scuro sopra un'immagine (es. matita sulla foto profilo).
        readonly property real scrim: 0.45
        // "State layer" M3: passaggio del mouse e pressione.
        readonly property real hover: 0.08
        readonly property real pressed: 0.10
    }

    // Quanto si rimpicciolisce un elemento mentre è premuto (feedback "fisico").
    readonly property real pressedScale: 0.92
    // Bordo sottile (contorni, anelli di selezione).
    readonly property int borderWidth: 2

    // ── Pulsanti icona ────────────────────────────────────────────────────
    readonly property int iconButtonSize: 40

    // ── OSD (volume / luminosità) ───────────────────────────────────────
    readonly property QtObject osd: QtObject {
        readonly property int width: 56
        readonly property int height: 220
        // Distanza dal bordo destro dello schermo.
        readonly property int margin: root.spacing.lg
    }

    // ── Menu (tray) ───────────────────────────────────────────────────────
    readonly property QtObject menu: QtObject {
        readonly property int minWidth: 200
        readonly property int itemHeight: 40
        readonly property int padding: root.spacing.sm
        readonly property int radius: root.shape.large
    }

    // ── Barra ────────────────────────────────────────────────────────────
    readonly property QtObject bar: QtObject {
        readonly property int height: Settings.bar.height
        // Distanza delle pill dal bordo superiore (verticale) e dai lati dello schermo.
        readonly property int margin: root.spacing.xs
        readonly property int sideMargin: root.spacing.sm
        // Spazio "restituito" alle finestre: Hyprland aggiunge già il suo gaps_out (20 px) sotto
        // la zona riservata, quindi la riduciamo un po' per non sprecare spazio. Deve restare
        // minore di gaps_out, altrimenti le finestre toccherebbero le pill.
        readonly property int exclusiveZone: height - root.spacing.md
        // Altezza di una pill: la barra meno i margini sopra e sotto.
        readonly property int pillHeight: height - margin * 2
        readonly property int gap: root.spacing.sm
        readonly property int pillPadding: root.spacing.sm
        // Pill dei workspace: icone delle app aperte (al massimo appIcons per workspace).
        readonly property int appIconSize: 18
        readonly property int appIconGap: root.spacing.xxs
        readonly property int appIcons: 2
        // Spazio riservato al numero del workspace attivo, accanto alle icone.
        readonly property int wsNumberWidth: 14
    }
}
