// Sezione Animazioni: "Riduci animazioni" (durate a un quarto, niente rimbalzi) con una piccola
// anteprima che rimbalza per vedere subito la differenza.
import QtQuick
import qs.common
import qs.components

Column {
    spacing: Theme.spacing.xl

    SectionTitle {
        title: "Animazioni"
        subtitle: "Pannelli e pulsanti si muovono con un leggero effetto molla (Material 3 Expressive)"
    }

    SettingsCard {
        width: parent.width

        SettingRow {
            icon: "motion_photos_off"
            title: "Riduci animazioni"
            description: "Animazioni brevissime e senza rimbalzo, in tutta la shell"
            clickable: true
            onClicked: Settings.reduceMotion = !Settings.reduceMotion

            M3Switch {
                checked: Settings.reduceMotion
                onToggled: Settings.reduceMotion = !Settings.reduceMotion
            }
        }

        SettingRow {
            icon: "play_circle"
            title: "Anteprima"
            description: "Clic sulla forma per vederla muoversi"

            Item {
                width: Theme.settings.navWidth
                height: Theme.iconButtonSize

                Rectangle {
                    id: ball

                    property bool atEnd: false

                    x: atEnd ? parent.width - width : 0
                    width: Theme.iconButtonSize
                    height: width
                    radius: atEnd ? Theme.shape.medium : width / 2
                    color: Theme.primary

                    Behavior on x {
                        SpatialAnim {
                            speed: "panel"
                        }
                    }
                    Behavior on radius {
                        SpatialAnim {}
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ball.atEnd = !ball.atEnd
                }
            }
        }
    }
}
