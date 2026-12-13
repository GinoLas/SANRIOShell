// Blocco schermo: WlSessionLock chiede al compositor di bloccare la sessione e crea una
// LockSurface per ogni monitor (anche quelli collegati dopo). Finché `locked` è vero, nessun'altra
// finestra riceve input; se la shell si chiudesse, Hyprland resterebbe bloccato (schermo rosso):
// vedi docs/componenti/blocco.md per come uscirne.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

Scope {
    WlSessionLock {
        id: sessionLock

        locked: LockService.locked
        onSecureChanged: LockService.secure = secure

        LockSurface {}
    }
}
