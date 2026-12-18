// Chip di stato sotto il campo (password errata, Bloc Maiusc): compare con un piccolo rimbalzo
// e tiene l'ultimo testo durante la dissolvenza in uscita.
import QtQuick

Item {
    id: root

    property bool shown: false
    property string text: ""
    property string icon: ""
    property color color: Theme.errorContainer
    property color textColor: Theme.onErrorContainerColor

    implicitWidth: chip.width
    implicitHeight: chip.height

    Rectangle {
        id: chip

        property string last: ""

        anchors.centerIn: parent
        width: row.implicitWidth + Theme.spacing.lg * 2
        height: row.implicitHeight + Theme.spacing.sm * 2
        radius: height / 2
        color: root.color
        opacity: root.shown ? 1 : 0
        scale: root.shown ? 1 : 0.6

        Behavior on opacity {
            EffectAnim {}
        }
        Behavior on scale {
            SpatialAnim {
                speed: "fast"
            }
        }

        Row {
            id: row

            anchors.centerIn: parent
            spacing: Theme.spacing.sm

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.icon !== ""
                icon: root.icon
                size: Theme.icon.small
                fill: 1
                color: root.textColor
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.text !== "" ? root.text : chip.last
                onTextChanged: if (root.text !== "")
                    chip.last = root.text
                color: root.textColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.font.bodyMedium
                font.weight: Font.Medium
            }
        }
    }
}
