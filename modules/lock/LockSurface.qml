// Superficie del blocco su un monitor (WlSessionLock ne crea una per schermo).
// Il testo scritto è condiviso fra i monitor (LockService.password).
import QtQuick
import Quickshell.Wayland

WlSessionLockSurface {
    color: "black"

    LockContent {
        anchors.fill: parent
    }
}
