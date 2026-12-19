// Orologio del desktop: ora grande nel font del personaggio e data per esteso, direttamente
// sullo sfondo (bianco con ombra, come la schermata di blocco). Clic = calendario (la pill
// dell'orologio torna nella barra e si espande).
import QtQuick
import QtQuick.Effects
import qs.common
import qs.components
import qs.services

Column {
    spacing: Theme.spacing.xs
    layer.enabled: true
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: Theme.desktop.textShadow
        shadowBlur: 0.8
        shadowVerticalOffset: Theme.spacing.xxs
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.locale().toString(Clock.date, Settings.clock.use24h ? "HH:mm" : "h:mm")
        color: Theme.media.onImage
        font.family: Theme.titleFontFamily
        font.pixelSize: Theme.desktop.clockSize
        font.weight: Theme.weight.bold
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: {
            const s = Qt.locale().toString(Clock.date, "dddd d MMMM");
            return s.charAt(0).toUpperCase() + s.slice(1);
        }
        color: Theme.media.onImage
        font.pixelSize: Theme.font.titleLarge
        font.weight: Theme.weight.medium
    }

    TapHandler {
        onTapped: GlobalStates.toggle("calendar", null)
    }
}
