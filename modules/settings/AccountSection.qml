// Sezione Account del menu della shell: foto profilo e nome, "Cambia foto" (selettore delle
// immagini → ritaglio con anteprima → salvataggio in ~/.face, la precedente in ~/.face.bak),
// "Rimuovi foto" e la forma del ritaglio, applicata ovunque compaia la foto.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    // "main" | "browse" (scelta dell'immagine) | "crop" (ritaglio di `chosen`).
    property string step: "main"
    property string chosen: ""

    spacing: Theme.spacing.xl

    SectionTitle {
        title: "Account"
        subtitle: "La foto compare nel blocco schermo, nel menu sessione e nei quick settings"
    }

    SettingsCard {
        width: parent.width
        visible: root.step === "main"

        Item {
            width: parent.width
            height: Theme.settings.avatarSize + Theme.spacing.xl * 2

            Row {
                anchors.left: parent.left
                anchors.leftMargin: Theme.spacing.xl
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacing.xl

                UserAvatar {
                    size: Theme.settings.avatarSize
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.spacing.sm

                    StyledText {
                        text: User.displayName
                        font.family: Theme.titleFontFamily
                        font.pixelSize: Theme.font.headlineSmall
                        font.weight: Theme.weight.bold
                    }

                    StyledText {
                        text: User.login
                        color: Theme.onSurfaceVariant
                    }

                    Row {
                        spacing: Theme.spacing.sm

                        TextButton {
                            icon: "photo_camera"
                            text: "Cambia foto"
                            onClicked: root.step = "browse"
                        }

                        TextButton {
                            visible: User.hasAvatar
                            tonal: true
                            icon: "delete"
                            text: "Rimuovi"
                            onClicked: User.removeAvatar()
                        }
                    }
                }
            }
        }
    }

    SettingsCard {
        width: parent.width
        visible: root.step === "browse"
        title: "Scegli un'immagine"

        Item {
            width: parent.width
            height: picker.implicitHeight + Theme.spacing.lg * 2

            ImagePicker {
                id: picker

                anchors.fill: parent
                anchors.margins: Theme.spacing.lg
                onPicked: path => {
                    root.chosen = path;
                    root.step = "crop";
                }
                onCanceled: root.step = "main"
            }
        }
    }

    SettingsCard {
        width: parent.width
        visible: root.step === "crop"
        title: "Ritaglia"

        Item {
            width: parent.width
            height: cropLoader.height + Theme.spacing.xl * 2

            // Ricreato a ogni immagine scelta (posizione e zoom ripartono da capo).
            Loader {
                id: cropLoader

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                active: root.step === "crop"
                sourceComponent: AvatarCropper {
                    source: root.chosen
                    onDone: root.step = "main"
                }
            }
        }
    }

    SettingsCard {
        width: parent.width
        title: "Forma della foto"

        SettingRow {
            title: "Ritaglio"
            description: "Cerchio, quadrato arrotondato o una forma Material Expressive"

            Repeater {
                model: ["circle", "square", "cookie9", "cookie12", "flower", "clover"]

                Rectangle {
                    required property string modelData
                    readonly property bool active: Settings.user.avatarShape === modelData

                    width: Theme.iconButtonSize + Theme.spacing.sm
                    height: width
                    radius: Theme.shape.medium
                    color: active ? Theme.secondaryContainer : "transparent"

                    UserAvatar {
                        anchors.centerIn: parent
                        size: Theme.iconButtonSize - Theme.spacing.xs
                        shape: parent.modelData
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Settings.user.avatarShape = parent.modelData
                    }
                }
            }
        }
    }
}
