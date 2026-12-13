pragma Singleton
// Azioni di sessione: blocca, sospendi, iberna, riavvia, spegni, esci da Hyprland.
// systemd-logind le consente all'utente della sessione attiva senza sudo; chiediamo a logind
// (CanHibernate…) quali sono disponibili. Prima di sospendere/ibernare lo schermo viene
// bloccato e si aspetta che il compositor lo confermi, così al risveglio nulla resta visibile.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.common

Singleton {
    id: root

    property bool canSuspend: true
    property bool canHibernate: false
    // Secondi dall'accensione (da /proc/uptime), aggiornati all'apertura del menu.
    property int uptime: 0
    readonly property string uptimeText: {
        const h = Math.floor(uptime / 3600), m = Math.floor(uptime % 3600 / 60);
        return h > 0 ? `Acceso da ${h} h ${m} min` : `Acceso da ${m} min`;
    }

    // Azione in attesa del blocco: "" | "suspend" | "hibernate".
    property string _afterLock: ""

    function refresh(): void {
        uptimeFile.reload();
        if (!probe.running)
            probe.running = true;
    }

    function lock(): void {
        LockService.lock();
    }

    function suspend(): void {
        _sleep("suspend");
    }

    function hibernate(): void {
        _sleep("hibernate");
    }

    function reboot(): void {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function poweroff(): void {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }

    function logout(): void {
        Hyprland.dispatch("hl.dsp.exit()");
    }

    function _sleep(action: string): void {
        _afterLock = action;
        LockService.lock();
        lockWait.restart();
        _check();
    }

    function _check(): void {
        if (_afterLock === "" || !LockService.secure)
            return;
        lockWait.stop();
        // Breve attesa: se si sospende mentre i tasti (es. SUPER+L) sono ancora premuti,
        // il loro rilascio risveglia subito il portatile (successo con s2idle).
        if (!settle.running)
            settle.start();
    }

    Timer {
        id: settle

        interval: Motion.suspendSettleDelay
        onTriggered: {
            if (root._afterLock !== "")
                Quickshell.execDetached(["systemctl", root._afterLock]);
            root._afterLock = "";
        }
    }

    Connections {
        target: LockService
        function onSecureChanged(): void {
            root._check();
        }
    }

    // Se il compositor non conferma il blocco entro 2 s, si sospende lo stesso.
    Timer {
        id: lockWait

        interval: 2000
        onTriggered: settle.start()
    }

    FileView {
        id: uptimeFile

        path: "/proc/uptime"
        onLoaded: root.uptime = Math.floor(parseFloat(text().split(" ")[0]))
    }

    // Risposte di logind: "yes", "no", "na" (non disponibile), "challenge" (chiede password).
    Process {
        id: probe

        running: true
        command: ["sh", "-c", "for m in CanSuspend CanHibernate; do busctl call org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager $m; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const answers = text.trim().split("\n").map(l => l.replace(/^s "|"$/g, ""));
                root.canSuspend = answers[0] === "yes" || answers[0] === "challenge";
                root.canHibernate = answers[1] === "yes" || answers[1] === "challenge";
            }
        }
    }
}
