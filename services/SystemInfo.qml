pragma Singleton
// Informazioni per la sezione Info del menu della shell: versioni di Quickshell e Hyprland,
// kernel, fase del progetto (tag git più recente). Lette una volta, alla prima richiesta.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string quickshell: "…"
    property string hyprland: "…"
    property string kernel: "…"
    property string shellVersion: "…"
    property string hostname: "…"

    function refresh(): void {
        if (!probe.running)
            probe.running = true;
    }

    // Una riga per valore, nell'ordine delle proprietà qui sopra.
    Process {
        id: probe

        running: true
        command: ["sh", "-c", `qs --version | head -1; hyprctl version -j | grep -m1 '"tag"' | cut -d'"' -f4; uname -r; git -C "$1" describe --tags --always 2>/dev/null || echo sconosciuta; cat /etc/hostname`, "sh", Quickshell.shellPath("")]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.split("\n");
                // "quickshell 0.3.2 (revision , distributed by Arch Linux)" → "0.3.2".
                root.quickshell = (l[0] ?? "").replace(/^quickshell\s*/i, "").replace(/\s*\(.*$/, "");
                root.hyprland = l[1] ?? "";
                root.kernel = l[2] ?? "";
                root.shellVersion = l[3] ?? "";
                root.hostname = (l[4] ?? "").trim();
            }
        }
    }
}
