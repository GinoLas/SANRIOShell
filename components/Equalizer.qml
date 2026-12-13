// Tre barrette che "ballano" mentre la musica suona (delight); ferme e basse in pausa.
// Non legge l'audio vero: è un'animazione decorativa, attiva solo durante la riproduzione.
import QtQuick
import qs.common

Row {
    id: root

    property bool playing: false
    property color color: Theme.primary
    property int barWidth: 3
    property int maxHeight: 14

    spacing: 2

    Repeater {
        model: 3

        Rectangle {
            id: bar

            property real level: 0.3

            anchors.verticalCenter: parent.verticalCenter
            width: root.barWidth
            height: Math.max(root.barWidth, root.maxHeight * (root.playing ? level : 0.25))
            radius: width / 2
            color: root.color

            Behavior on height {
                SpatialAnim {
                    speed: "fast"
                }
            }

            Timer {
                running: root.playing && root.visible && !Motion.reduced
                repeat: true
                // Intervalli leggermente diversi per barra: il movimento non sembra meccanico.
                interval: Motion.equalizerInterval + bar.index * 40
                onTriggered: bar.level = 0.25 + Math.random() * 0.75
            }

            required property int index
        }
    }
}
