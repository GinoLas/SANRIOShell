pragma Singleton
// Prestazioni del sistema: uso della CPU (con storico), memoria, swap, temperatura e i processi
// che consumano di più. Legge /proc solo mentre qualcuno lo guarda (`users` > 0, cioè con i quick
// settings aperti): a riposo non costa nulla. Unico comando per lettura, ogni Motion.performanceInterval.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    // Contatore di chi mostra i dati: ogni vista fa ++ quando compare e -- quando sparisce.
    property int users: 0
    readonly property bool active: users > 0

    // 0..1 dell'intera macchina.
    property real cpu: 0
    property list<real> cpuHistory: []
    readonly property int historyLength: 30
    property int cores: 1
    // Byte.
    property real memTotal: 0
    property real memUsed: 0
    property real swapTotal: 0
    property real swapUsed: 0
    // °C del processore; -1 = sensore assente.
    property real temperature: -1
    // [{ pid, name, cpu (0..1 della macchina), mem (byte), closable (proprio e non essenziale) }], già ordinati.
    property var processes: []
    // Gli stessi processi indicizzati per PID: le righe seguono un PID e leggono qui i valori nuovi,
    // così non vengono ricreate a ogni lettura (e una conferma di chiusura non si perde).
    property var processMap: ({})
    property string sortBy: "cpu"
    readonly property int maxProcesses: 8

    // Stato della lettura precedente: servono due letture per calcolare un uso nel tempo.
    property real _lastTotal: 0
    property real _lastIdle: 0
    property var _lastTicks: ({})
    property var _all: []

    function formatBytes(b: real): string {
        if (b >= 1024 ** 3)
            return `${(b / 1024 ** 3).toFixed(1).replace(".", ",")} GB`;
        return `${Math.round(b / 1024 ** 2)} MB`;
    }

    // Processi senza pulsante di chiusura: chiuderli farebbe uscire dalla sessione o spegnerebbe
    // la shell, l'audio, il blocco… (oltre a quelli di altri utenti, che non si possono chiudere).
    readonly property list<string> essential: ["Hyprland", "qs", "quickshell", "systemd", "dbus-daemon", "dbus-broker", "dbus-broker-lau", "pipewire", "pipewire-pulse", "wireplumber", "hypridle", "Xwayland", "xdg-desktop-por", "gnome-keyring-d", "ssh-agent", "gpg-agent"]

    // SIGTERM: chiede al programma di chiudersi (come chiudere la finestra). Solo processi propri.
    function terminate(pid: int): void {
        Quickshell.execDetached(["kill", "-TERM", String(pid)]);
        refresh();
    }

    function refresh(): void {
        if (!probe.running)
            probe.running = true;
    }

    onSortByChanged: _sort()
    onActiveChanged: {
        if (active) {
            resetDelay.stop();
            refresh();
        } else {
            resetDelay.restart();
        }
    }

    // Ripartenza pulita alla prossima apertura (niente salti nello storico), ma non subito: passando
    // dai quick settings alla pagina Prestazioni la prima vista sparisce prima che compaia l'altra.
    Timer {
        id: resetDelay

        interval: Motion.performanceInterval
        onTriggered: {
            root._lastTotal = 0;
            root._lastTicks = {};
            root.cpuHistory = [];
        }
    }

    function _sort(): void {
        const key = sortBy === "mem" ? "mem" : "cpu";
        const top = _all.slice().sort((a, b) => b[key] - a[key] || b.mem - a.mem).slice(0, maxProcesses);
        const map = {};
        for (const p of top)
            map[p.pid] = p;
        processMap = map;
        processes = top;
    }

    function _parse(text: string): void {
        const sections = text.split("@@\n");
        // 1) /proc/stat: prima riga = totale; poi il numero di core.
        const head = sections[0].split("\n");
        const f = head[0].trim().split(/\s+/).slice(1).map(Number);
        const total = f.reduce((s, v) => s + v, 0);
        const idle = f[3] + (f[4] ?? 0);
        cores = Math.max(1, parseInt(head[1]) || 1);
        const dTotal = total - _lastTotal;
        if (_lastTotal > 0 && dTotal > 0) {
            cpu = Math.max(0, Math.min(1, 1 - (idle - _lastIdle) / dTotal));
            const h = Array.from(cpuHistory);
            h.push(cpu);
            cpuHistory = h.slice(-historyLength);
        }
        // 2) /proc/meminfo (kB).
        const mem = {};
        for (const l of sections[1].split("\n")) {
            const m = l.match(/^(\w+):\s+(\d+)/);
            if (m)
                mem[m[1]] = Number(m[2]) * 1024;
        }
        memTotal = mem.MemTotal ?? 0;
        memUsed = memTotal - (mem.MemAvailable ?? 0);
        swapTotal = mem.SwapTotal ?? 0;
        swapUsed = swapTotal - (mem.SwapFree ?? 0);
        // 3) Temperatura in millesimi di grado.
        const t = parseInt(sections[2]);
        temperature = isNaN(t) ? -1 : t / 1000;
        // 4) PID dell'utente, 5) memoria propria (statm: residente − condivisa, in pagine),
        // 6) /proc/<pid>/stat di tutti i processi.
        const own = new Set(sections[3].split("\n").filter(s => s !== ""));
        // La RSS conta per intero librerie e font condivisi (la shell risultava 1,3 GB per il font
        // delle icone mappato più volte): come i monitor di sistema si mostra la parte propria.
        const privateMem = {};
        for (const l of (sections[4] ?? "").split("\n")) {
            const [p, pages] = l.split(" ");
            if (pages !== undefined)
                privateMem[p] = Number(pages) * 4096;
        }
        const ticks = {};
        const list = [];
        for (const l of (sections[5] ?? "").split("\n")) {
            // Il nome sta tra parentesi e può contenere spazi: si divide dopo l'ultima ")".
            const open = l.indexOf("(");
            const close = l.lastIndexOf(")");
            if (open < 0 || close < 0)
                continue;
            const pid = l.slice(0, open).trim();
            const rest = l.slice(close + 2).split(" ");
            // rest[0] = stato (campo 3): utime/stime = campi 14/15, rss = campo 24.
            const used = Number(rest[11]) + Number(rest[12]);
            const rss = Number(rest[21]) * 4096;
            if (!(rss > 0))
                continue; // thread del kernel
            ticks[pid] = used;
            const prev = _lastTicks[pid];
            list.push({
                pid: Number(pid),
                name: l.slice(open + 1, close),
                cpu: prev !== undefined && dTotal > 0 ? Math.max(0, (used - prev) / dTotal) : 0,
                mem: privateMem[pid] ?? rss,
                closable: own.has(pid) && !essential.includes(l.slice(open + 1, close))
            });
        }
        _lastTicks = ticks;
        _lastTotal = total;
        _lastIdle = idle;
        _all = list;
        _sort();
    }

    Timer {
        running: root.active
        repeat: true
        interval: Motion.performanceInterval
        onTriggered: root.refresh()
    }

    // Sezioni separate da "@@": stat, meminfo, temperatura, PID propri, memoria propria, stat dei processi.
    Process {
        id: probe

        command: ["sh", "-c", `head -1 /proc/stat; grep -c '^cpu[0-9]' /proc/stat; echo @@
grep -E '^(MemTotal|MemAvailable|SwapTotal|SwapFree):' /proc/meminfo; echo @@
for z in /sys/class/thermal/thermal_zone*; do [ "$(cat $z/type)" = x86_pkg_temp ] && cat $z/temp && break; done; echo @@
find /proc -maxdepth 1 -regex '/proc/[0-9]+' -user "$(id -u)" -printf '%f\\n'; echo @@
awk '{ split(FILENAME, p, "/"); print p[3], $2 - $3 }' /proc/[0-9]*/statm 2>/dev/null; echo @@
cat /proc/[0-9]*/stat 2>/dev/null`]
        stdout: StdioCollector {
            onStreamFinished: root._parse(text)
        }
    }
}
