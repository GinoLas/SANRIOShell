// Tre barrette che "ballano" mentre la musica suona (delight); ferme e basse in pausa.
// Non legge l'audio vero: è un'animazione decorativa, attiva solo durante la riproduzione.
// Per non ridisegnare la barra di continuo (schermo a 144 Hz) le barrette cambiano tutte insieme
// a scatti regolari, con un movimento breve: la barra resta ferma per la maggior parte del tempo.
import QtQuick
import qs.common

Row {
    id: root

    property bool playing: false
    property color color: Theme.primary
    property int barWidth: 3
    property int maxHeight: 14
    property var levels: [0.3, 0.6, 0.4]

    spacing: Theme.spacing.xxs

    Timer {
        running: root.playing && root.visible && !Motion.reduced
        repeat: true
        interval: Motion.equalizerInterval
        onTriggered: root.levels = root.levels.map(() => 0.25 + Math.random() * 0.75)
    }

    Repeater {
        model: 3

        Rectangle {
            required property int index

            anchors.verticalCenter: parent.verticalCenter
            width: root.barWidth
            height: Math.max(root.barWidth, root.maxHeight * (root.playing ? root.levels[index] : 0.25))
            radius: width / 2
            color: root.color

            Behavior on height {
                NumberAnimation {
                    duration: Motion.effectsFastDuration
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
