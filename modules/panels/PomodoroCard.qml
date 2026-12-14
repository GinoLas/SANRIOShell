// Scheda del timer pomodoro in fondo al calendario: fase, tempo rimasto, barra di avanzamento,
// pallini delle sessioni fatte e comandi (avvia/pausa, ricomincia, salta). Stato in `Pomodoro`.
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    implicitHeight: content.implicitHeight + Theme.spacing.lg * 2
    radius: Theme.shape.large
    color: Theme.surfaceContainerHigh

    Column {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.spacing.lg
        spacing: Theme.spacing.md

        Item {
            width: parent.width
            height: Math.max(info.implicitHeight, buttons.implicitHeight)

            Column {
                id: info

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter

                Row {
                    spacing: Theme.spacing.sm

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        icon: Pomodoro.phase === "focus" ? "timer" : "coffee"
                        color: Pomodoro.phase === "focus" ? Theme.primary : Theme.tertiary
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Pomodoro.phaseLabel
                        color: Theme.onSurfaceVariant
                        font.pixelSize: Theme.font.labelLarge
                        font.weight: Theme.weight.semibold
                    }
                }

                StyledText {
                    text: Pomodoro.remainingText
                    font.pixelSize: Theme.pomodoro.timeSize
                    font.weight: Theme.weight.semibold
                    font.features: ({
                            "tnum": 1
                        })
                }
            }

            Row {
                id: buttons

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacing.xs

                IconButton {
                    visible: Pomodoro.started
                    icon: "replay"
                    flat: true
                    onClicked: Pomodoro.reset()
                }
                IconButton {
                    icon: "skip_next"
                    flat: true
                    onClicked: Pomodoro.skip()
                }
                IconButton {
                    icon: Pomodoro.running ? "pause" : "play_arrow"
                    checkable: true
                    checked: true
                    onClicked: Pomodoro.toggle()
                }
            }
        }

        WavyProgress {
            width: parent.width
            value: Pomodoro.progress
            playing: Pomodoro.running
            interactive: false
            activeColor: Pomodoro.phase === "focus" ? Theme.primary : Theme.tertiary
        }

        // Sessioni di concentrazione fatte nel giro: un pallino pieno per ognuna.
        Row {
            spacing: Theme.spacing.xs

            Repeater {
                model: Pomodoro.rounds

                Rectangle {
                    required property int index

                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.pomodoro.dotSize
                    height: width
                    radius: width / 2
                    color: index < Pomodoro.completed ? Theme.primary : Theme.surfaceContainerHighest
                }
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: Theme.spacing.xs
                text: `${Pomodoro.completed}/${Pomodoro.rounds} prima della pausa lunga`
                color: Theme.onSurfaceVariant
                font.pixelSize: Theme.font.labelMedium
            }
        }
    }
}
