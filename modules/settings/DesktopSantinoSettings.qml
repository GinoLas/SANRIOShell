// Scheda "Santino" della sezione Desktop: anteprima, scelta dell'immagine (selettore interno,
// cartella Immagini) e forma del ritaglio, le stesse della foto profilo.
import QtQuick
import qs.common
import qs.components

SettingsCard {
    id: root

    readonly property var d: Settings.desktop
    readonly property string source: d.santinoPath !== "" ? `file://${d.santinoPath}` : ""
    property bool browsing: false

    title: "Santino"

    SettingRow {
        visible: !root.browsing
        title: root.d.santinoPath !== "" ? root.d.santinoPath.slice(root.d.santinoPath.lastIndexOf("/") + 1) : "Nessuna immagine"
        description: "Un'immagine sul desktop, ritagliata nella forma che scegli"

        ShapedImage {
            width: Theme.settings.santinoPreview
            height: width
            visible: root.source !== ""
            source: root.source
            shape: root.d.santinoShape
        }

        TextButton {
            icon: "image"
            text: root.d.santinoPath !== "" ? "Cambia" : "Scegli"
            onClicked: root.browsing = true
        }

        TextButton {
            visible: root.d.santinoPath !== ""
            tonal: true
            icon: "delete"
            text: "Rimuovi"
            onClicked: root.d.santinoPath = ""
        }
    }

    Item {
        width: parent.width
        height: picker.implicitHeight + Theme.spacing.lg * 2
        visible: root.browsing

        ImagePicker {
            id: picker

            anchors.fill: parent
            anchors.margins: Theme.spacing.lg
            onPicked: path => {
                root.d.santinoPath = path;
                root.browsing = false;
            }
            onCanceled: root.browsing = false
        }
    }

    SettingRow {
        visible: !root.browsing
        icon: "interests"
        title: "Forma"
        description: "Come la foto profilo"

        Repeater {
            model: Theme.avatarShapes

            Rectangle {
                id: option

                required property string modelData
                readonly property bool active: root.d.santinoShape === modelData

                width: Theme.iconButtonSize + Theme.spacing.sm
                height: width
                radius: Theme.shape.medium
                color: active ? Theme.secondaryContainer : "transparent"

                // Con l'immagine: anteprima ritagliata; senza, la sola forma.
                ShapedImage {
                    anchors.centerIn: parent
                    width: Theme.iconButtonSize - Theme.spacing.xs
                    height: width
                    visible: root.source !== ""
                    source: root.source
                    shape: option.modelData
                }

                MaterialShape {
                    anchors.centerIn: parent
                    width: Theme.iconButtonSize - Theme.spacing.xs
                    height: width
                    visible: root.source === "" && option.modelData !== "circle" && option.modelData !== "square"
                    shape: option.modelData
                    color: Theme.primary
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Theme.iconButtonSize - Theme.spacing.xs
                    height: width
                    visible: root.source === "" && (option.modelData === "circle" || option.modelData === "square")
                    radius: option.modelData === "circle" ? width / 2 : width * Theme.shape.avatarSquareRatio
                    color: Theme.primary
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.d.santinoShape = option.modelData
                }
            }
        }
    }
}
