// Pill della registrazione dello schermo: compare solo mentre si registra, con un pallino
// rosso, il tempo trascorso e il quadrato "stop". Clic = ferma e salva (anche Stamp).
import QtQuick
import qs.common
import qs.components
import qs.services

Pill {
    id: root

    property string elapsed: "0:00"

    visible: Screenshot.recording
    padding: Theme.spacing.md

    // Aggiornato una volta al secondo, solo durante la registrazione.
    Timer {
        running: Screenshot.recording
        repeat: true
        triggeredOnStart: true
        interval: 1000
        onTriggered: {
            const s = Math.max(0, Math.floor((Date.now() - Screenshot.recordingStarted) / 1000));
            root.elapsed = `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.spacing.md
        height: width
        radius: width / 2
        color: Theme.error
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: root.elapsed
        font.pixelSize: Theme.font.labelLarge
        font.weight: Theme.weight.bold
        font.features: ({
                "tnum": 1
            })
    }

    MaterialIcon {
        anchors.verticalCenter: parent.verticalCenter
        icon: "stop_circle"
        fill: 1
        size: Theme.icon.medium
        color: Theme.error
    }

    // Handler e non MouseArea: il contenuto della Pill sta in una Row, che non accetta ancore.
    TapHandler {
        onTapped: Screenshot.stopRecording()
    }
    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
