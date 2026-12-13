// Volume per singola app (gli "stream" Pipewire in riproduzione).
// Se nessuna app sta suonando mostra un messaggio simpatico al posto dell'elenco.
import QtQuick
import Quickshell.Widgets
import qs.common
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.spacing.sm

    StyledText {
        visible: Audio.appStreams.length === 0
        width: root.width
        text: "Nessuna app sta suonando… silenzio da biblioteca 🎵"
        color: Theme.onSurfaceVariant
        wrapMode: Text.WordWrap
    }

    Repeater {
        model: Audio.appStreams

        Column {
            id: app

            required property var modelData
            readonly property string iconName: modelData.properties["application.icon-name"] ?? ""

            width: root.width
            spacing: Theme.spacing.xxs

            Row {
                spacing: Theme.spacing.sm

                IconImage {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: app.iconName !== ""
                    implicitSize: Theme.icon.small
                    source: app.iconName !== "" ? `image://icon/${app.iconName}` : ""
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Audio.nodeName(app.modelData)
                    color: Theme.onSurfaceVariant
                    font.pixelSize: Theme.font.labelLarge
                }
            }

            M3Slider {
                width: parent.width
                value: app.modelData.audio?.volume ?? 0
                onMoved: v => Audio.setStreamVolume(app.modelData, v)
            }
        }
    }
}
