// Icona di una notifica: immagine allegata (es. foto del mittente) se c'è, altrimenti l'icona
// dell'app (nome del tema icone, percorso o voce .desktop), altrimenti una campanella.
import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.common
import qs.components

Item {
    id: root

    required property Notification notification
    property int size: Theme.notifications.iconSize

    // `image` può essere una foto vera oppure solo un'icona del tema ("image://icon/<nome>",
    // es. con `notify-send -i`): nel secondo caso la trattiamo come icona dell'app.
    readonly property bool imageIsIcon: notification.image.startsWith("image://icon/")
    readonly property string appIconSource: {
        const icon = (imageIsIcon ? notification.image.slice(13).split("?")[0] : "") || notification.appIcon || (DesktopEntries.byId(notification.desktopEntry)?.icon ?? "");
        if (icon === "")
            return "";
        if (icon.startsWith("/") || icon.includes("://"))
            return icon.startsWith("/") ? `file://${icon}` : icon;
        // Con `true`: "" se l'icona non esiste nel tema (invece del riquadro a scacchi di Qt).
        return Quickshell.iconPath(icon, true);
    }
    readonly property bool hasImage: notification.image !== "" && !imageIsIcon

    implicitWidth: size
    implicitHeight: size

    // Immagine allegata: ritagliata in un cerchio.
    ClippingRectangle {
        anchors.fill: parent
        visible: root.hasImage
        radius: width / 2
        color: Theme.surfaceContainerHighest

        Image {
            anchors.fill: parent
            source: root.notification.image
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize: Qt.size(root.size * 2, root.size * 2)
        }
    }

    // Icona dell'app: da sola, oppure piccola in basso a destra sopra l'immagine.
    Rectangle {
        visible: !root.hasImage || appIcon.visible
        width: root.hasImage ? root.size * 0.45 : root.size
        height: width
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        radius: root.hasImage ? width / 2 : Theme.shape.medium
        color: root.hasImage ? Theme.surfaceContainerHigh : Theme.secondaryContainer

        IconImage {
            id: appIcon

            anchors.centerIn: parent
            visible: root.appIconSource !== ""
            implicitSize: parent.width * 0.7
            source: root.appIconSource
        }

        MaterialIcon {
            anchors.centerIn: parent
            visible: !appIcon.visible && !root.hasImage
            icon: root.notification.urgency === NotificationUrgency.Critical ? "priority_high" : "notifications"
            fill: 1
            size: parent.width * 0.55
            color: Theme.onSecondaryContainer
        }
    }
}
