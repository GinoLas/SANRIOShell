// Barra in fondo alla selezione dello screenshot: modalità (regione, finestra, schermo), foto o
// video (solo se wf-recorder è installato) e chiudi. Scheda arrotondata nello stile dei pannelli.
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    property string mode: "region"
    property bool video: false

    signal modeSelected(string mode)
    signal videoSelected(bool video)
    signal closeRequested

    implicitWidth: row.implicitWidth + Theme.spacing.md * 2
    implicitHeight: row.implicitHeight + Theme.spacing.md * 2
    radius: height / 2
    color: Theme.surfaceContainer

    // I clic sulla barra non devono partire come selezione.
    MouseArea {
        anchors.fill: parent
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Theme.spacing.md

        SegmentedButtons {
            anchors.verticalCenter: parent.verticalCenter
            current: root.mode
            options: [
                {
                    value: "region",
                    label: "Regione",
                    icon: "crop"
                },
                {
                    value: "window",
                    label: "Finestra",
                    icon: "select_window"
                },
                {
                    value: "screen",
                    label: "Schermo",
                    icon: "fullscreen"
                }
            ]
            onSelected: value => root.modeSelected(value)
        }

        SegmentedButtons {
            anchors.verticalCenter: parent.verticalCenter
            visible: Screenshot.canRecord
            current: root.video ? "video" : "photo"
            options: [
                {
                    value: "photo",
                    label: "Foto",
                    icon: "photo_camera"
                },
                {
                    value: "video",
                    label: "Video",
                    icon: "videocam"
                }
            ]
            onSelected: value => root.videoSelected(value === "video")
        }

        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            icon: "close"
            onClicked: root.closeRequested()
        }
    }
}
