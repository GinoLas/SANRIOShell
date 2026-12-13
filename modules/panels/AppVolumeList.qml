// Volume per singola app (gli "stream" Pipewire in riproduzione).
// Il pannello nasconde l'intera sezione quando nessuna app sta suonando.
import QtQuick
import Quickshell.Widgets
import qs.common
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.spacing.sm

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
