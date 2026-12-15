// Orologio grande del blocco schermo: ore e minuti, sotto la data per esteso.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

Column {
    spacing: Theme.spacing.xs

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatTime(Clock.date, "HH:mm")
        color: Theme.media.onImage
        font.family: Theme.titleFontFamily
        font.pixelSize: Theme.lock.clockSize
        font.weight: Theme.weight.bold
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: {
            const s = Clock.date.toLocaleDateString(Qt.locale("it_IT"), "dddd d MMMM");
            return s.charAt(0).toUpperCase() + s.slice(1);
        }
        color: Theme.media.onImageVariant
        font.pixelSize: Theme.font.titleLarge
        font.weight: Theme.weight.medium
    }
}
