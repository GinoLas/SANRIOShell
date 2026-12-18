pragma Singleton
// Token di design della schermata di accesso: gli stessi valori di common/Theme.qml e
// common/Motion.qml della shell (copiati: SDDM non vede la config dell'utente).
// I colori arrivano da Colors.qml, scritto da scripts/sync-sddm-theme.sh.
import QtQuick

QtObject {
    id: root

    readonly property Colors colors: Colors {}

    // ── Colori (ruoli M3) ──
    // I ruoli "on…" hanno il suffisso Color: una proprietà on+Maiuscola sembra un gestore di segnale.
    readonly property color primary: colors.primary
    readonly property color onPrimaryColor: colors.onPrimaryColor
    readonly property color primaryContainer: colors.primaryContainer
    readonly property color onPrimaryContainerColor: colors.onPrimaryContainerColor
    readonly property color secondaryContainer: colors.secondaryContainer
    readonly property color onSecondaryContainerColor: colors.onSecondaryContainerColor
    readonly property color tertiaryContainer: colors.tertiaryContainer
    readonly property color onTertiaryContainerColor: colors.onTertiaryContainerColor
    readonly property color error: colors.error
    readonly property color errorContainer: colors.errorContainer
    readonly property color onErrorContainerColor: colors.onErrorContainerColor
    readonly property color surface: colors.surface
    readonly property color surfaceContainer: colors.surfaceContainer
    readonly property color surfaceContainerHigh: colors.surfaceContainerHigh
    readonly property color surfaceContainerHighest: colors.surfaceContainerHighest
    readonly property color onSurfaceColor: colors.onSurfaceColor
    readonly property color onSurfaceVariantColor: colors.onSurfaceVariantColor
    readonly property color scrim: colors.scrim
    // Testo sopra lo sfondo (come Theme.media.onImage della shell).
    readonly property color onImageColor: "#ffffff"
    readonly property color onImageVariantColor: Qt.rgba(1, 1, 1, 0.78)

    // ── Forma, spaziature, tipografia ──
    readonly property QtObject spacing: QtObject {
        readonly property int xxs: 2
        readonly property int xs: 4
        readonly property int sm: 8
        readonly property int md: 12
        readonly property int lg: 16
        readonly property int xl: 24
        readonly property int xxl: 32
    }
    readonly property string fontFamily: "Roboto Flex"
    readonly property string iconFontFamily: "Material Symbols Rounded"
    readonly property QtObject font: QtObject {
        readonly property int headlineSmall: 24
        readonly property int titleLarge: 22
        readonly property int titleMedium: 16
        readonly property int bodyLarge: 16
        readonly property int bodyMedium: 14
        readonly property int labelLarge: 14
    }
    readonly property QtObject icon: QtObject {
        readonly property int small: 18
        readonly property int medium: 22
        readonly property int large: 28
    }

    // ── Schermata di accesso (misure del blocco schermo, in px logici su 900 di altezza) ──
    readonly property QtObject login: QtObject {
        // Altezza logica di riferimento: lo schermo 1080p della shell è scalato 1,2 (900 logici).
        readonly property int referenceHeight: 900
        readonly property int clockSize: 120
        readonly property int avatarSize: 128
        readonly property int characterSize: 132
        readonly property int fieldWidth: 340
        readonly property int fieldHeight: 56
        readonly property int blur: 64
        readonly property real scrimOpacity: 0.35
        readonly property int shake: 14
        readonly property int buttonSize: 48
        readonly property int chipHeight: 40
        readonly property real glassOpacity: 0.72
        // Secondi per confermare Riavvia/Spegni (come il menu sessione).
        readonly property int confirmMs: 4000
    }

    // ── Movimento (M3 Expressive, curve bezier come in Motion.qml) ──
    readonly property QtObject motion: QtObject {
        readonly property int spatialFast: 350
        readonly property int spatialDefault: 500
        readonly property int spatialSlow: 650
        readonly property int effectsFast: 150
        readonly property int effectsDefault: 200
        readonly property int effectsSlow: 300
        readonly property list<real> spatialFastCurve: [0.42, 1.67, 0.21, 0.90, 1, 1]
        readonly property list<real> spatialDefaultCurve: [0.38, 1.21, 0.22, 1.00, 1, 1]
        readonly property list<real> spatialSlowCurve: [0.39, 1.29, 0.35, 0.98, 1, 1]
        readonly property list<real> effectsCurve: [0.34, 0.80, 0.34, 1.00, 1, 1]
    }
}
