// Storico dell'uso della CPU nell'ultimo minuto: una barretta per lettura, la più recente a destra.
// Barrette e non un grafico disegnato: si ridisegna solo quando arriva un valore nuovo (ogni 2 s).
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    readonly property real barWidth: (bars.width - Theme.quickSettings.historyBarGap * (Performance.historyLength - 1)) / Performance.historyLength

    implicitHeight: Theme.quickSettings.historyHeight + Theme.spacing.md * 2
    radius: Theme.shape.large
    color: Theme.surfaceContainerHighest

    Row {
        id: bars

        anchors.fill: parent
        anchors.margins: Theme.spacing.md
        spacing: Theme.quickSettings.historyBarGap
        layoutDirection: Qt.RightToLeft

        Repeater {
            // Dal più recente al più vecchio (la Row va da destra a sinistra).
            model: Array.from(Performance.cpuHistory).reverse()

            Rectangle {
                required property real modelData
                required property int index

                anchors.bottom: parent.bottom
                width: root.barWidth
                height: Math.max(width, bars.height * modelData)
                radius: Math.min(width / 2, Theme.shape.extraSmall)
                color: Theme.primary
                // Le letture più vecchie sbiadiscono.
                opacity: 1 - index / Performance.historyLength * (1 - Theme.opacity.hint)
            }
        }
    }

    StyledText {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: Theme.spacing.md
        text: "Processore · ultimo minuto"
        color: Theme.onSurfaceVariant
        font.pixelSize: Theme.font.labelSmall
    }

    StyledText {
        visible: Performance.cpuHistory.length < 2
        anchors.centerIn: parent
        text: "Raccolta dei dati…"
        color: Theme.onSurfaceVariant
        font.pixelSize: Theme.font.labelMedium
    }
}
