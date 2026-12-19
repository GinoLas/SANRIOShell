// Orologio del desktop, tre stili (Impostazioni → Desktop):
// "stacked" ore sopra i minuti in cifre enormi, come la schermata di blocco del Pixel;
// "inline" su una riga; "classic" bianco con la data, come la schermata di blocco della shell.
// Colori dal tema (ruoli "fixed", uguali in chiaro e scuro: leggibili sopra lo sfondo) o bianco.
// Clic = calendario (la pill dell'orologio torna nella barra e si espande).
import QtQuick
import QtQuick.Effects
import qs.common
import qs.components
import qs.services

Column {
    id: root

    readonly property var opts: Settings.desktop
    // Ingrandimento del widget (DesktopWidget.factor): l'ombra è disegnata in una texture che
    // deve essere grande quanto l'orologio ingrandito, altrimenti le cifre si sfocano.
    property real renderScale: 1
    readonly property bool classic: opts.clockStyle === "classic"
    readonly property int size: Theme.desktop.clockSizes[opts.clockSize] ?? Theme.desktop.clockSizes.m
    readonly property string hours: Qt.locale().toString(Clock.date, Settings.clock.use24h ? "HH" : "hh")
    readonly property string minutes: Qt.locale().toString(Clock.date, "mm")
    readonly property color hoursColor: opts.clockColor === "white" || classic ? Theme.media.onImage : Theme.primaryFixed
    readonly property color minutesColor: opts.clockColor === "white" || classic ? Theme.media.onImage : opts.clockColor === "duo" ? Theme.tertiaryFixedDim : Theme.primaryFixed

    spacing: classic ? Theme.spacing.xs : Theme.spacing.sm
    // Ombra morbida: le cifre stanno direttamente sullo sfondo.
    layer.enabled: true
    layer.textureSize: Qt.size(width * renderScale * Screen.devicePixelRatio, height * renderScale * Screen.devicePixelRatio)
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: Theme.desktop.textShadow
        shadowBlur: 0.8
        shadowVerticalOffset: Theme.spacing.xxs
    }

    // Stile Pixel: due righe sovrapposte (le cifre hanno molto spazio vuoto sopra e sotto).
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.opts.clockStyle === "stacked"
        spacing: -root.size * Theme.desktop.clockStackOverlap

        ClockDigits {
            classic: root.classic
            size: root.size
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.hours
            color: root.hoursColor
        }
        ClockDigits {
            classic: root.classic
            size: root.size
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.minutes
            color: root.minutesColor
        }
    }

    // Una riga: "inline" (ore e minuti nei loro colori) e "classic".
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.opts.clockStyle !== "stacked"

        ClockDigits {
            classic: root.classic
            size: root.size
            text: root.hours
            color: root.hoursColor
        }
        ClockDigits {
            classic: root.classic
            size: root.size
            text: ":"
            color: root.minutesColor
        }
        ClockDigits {
            classic: root.classic
            size: root.size
            text: root.minutes
            color: root.minutesColor
        }
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.opts.clockDate || root.classic
        text: {
            const s = Qt.locale().toString(Clock.date, "dddd d MMMM");
            return s.charAt(0).toUpperCase() + s.slice(1);
        }
        color: root.classic || root.opts.clockColor === "white" ? Theme.media.onImage : Theme.primaryFixedDim
        font.family: root.classic ? Theme.fontFamily : Theme.titleFontFamily
        font.pixelSize: Theme.font.titleLarge
        font.weight: Theme.weight.semibold
    }

    TapHandler {
        onTapped: GlobalStates.toggle("calendar", null)
    }
}
