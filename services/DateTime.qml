pragma Singleton
// Data e ora del sistema (systemd-timedated): sincronizzazione automatica (NTP) e fuso orario.
// Cambiarli chiede la password di amministratore: la richiesta arriva all'agente polkit della
// shell (PolkitDialog). Lo stato si rilegge dopo ogni modifica.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool ntp: false
    property bool synced: false
    property string timezone: ""
    // Elenco dei fusi (caricato alla prima richiesta: sono circa 600).
    property list<string> timezones: []
    property bool busy: false
    property string errorText: ""

    function refresh(): void {
        if (!show.running)
            show.running = true;
    }

    function loadTimezones(): void {
        if (timezones.length === 0 && !list.running)
            list.running = true;
    }

    function setNtp(on: bool): void {
        _run(["timedatectl", "set-ntp", on ? "true" : "false"]);
    }

    function setTimezone(tz: string): void {
        if (tz !== timezone)
            _run(["timedatectl", "set-timezone", tz]);
    }

    function _run(cmd: var): void {
        if (change.running)
            return;
        errorText = "";
        busy = true;
        change.command = cmd;
        change.running = true;
    }

    Component.onCompleted: refresh()

    Process {
        id: show

        command: ["timedatectl", "show", "-p", "NTP", "-p", "NTPSynchronized", "-p", "Timezone"]
        stdout: StdioCollector {
            onStreamFinished: {
                const v = {};
                for (const l of text.split("\n")) {
                    const i = l.indexOf("=");
                    if (i > 0)
                        v[l.slice(0, i)] = l.slice(i + 1);
                }
                root.ntp = v.NTP === "yes";
                root.synced = v.NTPSynchronized === "yes";
                root.timezone = v.Timezone ?? "";
            }
        }
    }

    Process {
        id: list

        command: ["timedatectl", "list-timezones"]
        stdout: StdioCollector {
            onStreamFinished: root.timezones = text.split("\n").filter(s => s !== "")
        }
    }

    Process {
        id: change

        stderr: StdioCollector {
            id: changeErr
        }
        onExited: code => {
            root.busy = false;
            // Annullare la password dà un errore "access denied": non è un guasto, niente messaggio.
            if (code !== 0 && !/denied|cancel/i.test(changeErr.text))
                root.errorText = changeErr.text.trim() || "Operazione non riuscita";
            root.refresh();
            if (code === 0 && command[1] === "set-timezone")
                offsetCheck.running = true;
            // La sincronizzazione richiede qualche secondo: si ricontrolla dopo.
            if (code === 0 && command[1] === "set-ntp")
                syncRecheck.restart();
        }
    }

    Timer {
        id: syncRecheck

        interval: 5000
        onTriggered: root.refresh()
    }

    // Dopo un cambio di fuso: se il motore JavaScript della shell usa ancora il vecchio scarto
    // dall'UTC, l'orologio resterebbe indietro/avanti. In quel caso si ricarica la configurazione.
    Process {
        id: offsetCheck

        command: ["date", "+%z"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.trim().match(/^([+-])(\d\d)(\d\d)$/);
                if (!m)
                    return;
                const system = (m[1] === "-" ? 1 : -1) * (Number(m[2]) * 60 + Number(m[3]));
                if (system !== new Date().getTimezoneOffset()) {
                    console.info("Fuso orario cambiato: ricarico la shell per aggiornare l'orologio");
                    Quickshell.reload(false);
                }
            }
        }
    }
}
