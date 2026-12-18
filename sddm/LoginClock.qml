// Orologio grande con la data per esteso sotto, come LockClock della shell.
// Un timer al secondo basta: alla schermata di accesso non c'è sospensione da recuperare.
import QtQuick

Column {
    id: root

    property date now: new Date()

    spacing: Theme.spacing.xs

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatTime(root.now, "HH:mm")
        color: Theme.onImageColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.login.clockSize
        font.weight: Font.Bold
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: {
            const s = root.now.toLocaleDateString(Qt.locale("it_IT"), "dddd d MMMM");
            return s.charAt(0).toUpperCase() + s.slice(1);
        }
        color: Theme.onImageVariantColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.font.titleLarge
        font.weight: Font.Medium
    }
}
