// Ritaglio della foto profilo: l'immagine riempie un riquadro quadrato; trascinala per scegliere
// la parte da tenere e usa la rotellina (o il cursore) per ingrandire. Una guida mostra la forma
// scelta. "Salva" calcola il quadrato in pixel dell'immagine originale e lo passa a User.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    required property string source

    signal done

    readonly property int viewSize: Theme.settings.cropSize
    // Scala minima: l'immagine copre tutto il riquadro.
    readonly property real baseScale: image.implicitWidth > 0 ? Math.max(viewSize / image.implicitWidth, viewSize / image.implicitHeight) : 1
    property real zoom: 1
    readonly property real scaleFactor: baseScale * zoom

    // Tiene l'immagine dentro il riquadro (niente bordi vuoti).
    function clamp(): void {
        image.x = Math.min(0, Math.max(viewSize - image.width, image.x));
        image.y = Math.min(0, Math.max(viewSize - image.height, image.y));
    }

    function save(): void {
        const s = scaleFactor;
        User.setAvatarCrop(source, Math.round(-image.x / s), Math.round(-image.y / s), Math.round(viewSize / s));
        done();
    }

    onZoomChanged: clamp()
    spacing: Theme.spacing.lg

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.viewSize
        height: root.viewSize
        radius: Theme.shape.large
        color: Theme.surfaceContainerHighest
        clip: true

        Image {
            id: image

            source: `file://${root.source}`
            // Stesse coordinate di "magick -auto-orient": la foto è già raddrizzata.
            autoTransform: true
            asynchronous: true
            width: implicitWidth * root.scaleFactor
            height: implicitHeight * root.scaleFactor
            onStatusChanged: if (status === Image.Ready) {
                x = (root.viewSize - width) / 2;
                y = (root.viewSize - height) / 2;
            }
        }

        // Guida: fuori dalla forma un velo scuro (4 bordi del cerchio approssimati da un anello).
        Rectangle {
            anchors.centerIn: parent
            width: parent.width
            height: width
            radius: Settings.user.avatarShape === "square" ? width * 0.28 : width / 2
            color: "transparent"
            border.width: Theme.borderWidth
            border.color: Theme.media.onImage
            opacity: Theme.opacity.secondary
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            drag.target: image
            onPositionChanged: root.clamp()
            onWheel: wheel => root.zoom = Math.max(1, Math.min(4, root.zoom + wheel.angleDelta.y / 1200))
        }
    }

    M3Slider {
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.viewSize
        icon: "zoom_in"
        value: (root.zoom - 1) / 3
        onMoved: v => root.zoom = 1 + v * 3
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Theme.spacing.md

        TextButton {
            tonal: true
            text: "Annulla"
            onClicked: root.done()
        }

        TextButton {
            icon: "check"
            text: "Salva come foto profilo"
            onClicked: root.save()
        }
    }
}
