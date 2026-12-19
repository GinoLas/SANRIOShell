// Indicatore privacy: compare solo mentre un'app usa il microfono (come su Android e iOS).
// Pallino e icona del microfono color arancio, più il nome dell'app (o "2 app"). Clic = pannello
// Audio, dove si vede chi sta registrando e si può silenziare il microfono.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

Pill {
    id: root

    required property ShellScreen screen

    readonly property var names: Audio.micUserNames

    visible: Audio.micUsers.length > 0
    padding: Theme.spacing.md
    color: Theme.privacy.container

    MaterialIcon {
        anchors.verticalCenter: parent.verticalCenter
        icon: Audio.source?.audio?.muted ? "mic_off" : "mic"
        fill: 1
        color: Theme.privacy.mic
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: root.names.length === 1 ? root.names[0] : root.names.length > 1 ? `${root.names.length} app` : "Microfono"
        color: Theme.onSurface
        font.pixelSize: Theme.font.labelLarge
        font.weight: Theme.weight.semibold
    }

    // Handler e non MouseArea: il contenuto della Pill sta in una Row, che non accetta ancore.
    TapHandler {
        onTapped: GlobalStates.toggle("audio", root.screen)
    }
    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
