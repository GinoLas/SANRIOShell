pragma Singleton
// Testi delle canzoni da LRCLIB (gratuito, senza chiave). Il testo si cerca solo quando
// servono (testi aperti nel pannello musica, o il widget del desktop che li mostra), una volta
// per brano, con cache in memoria.
// Prima la ricerca esatta (artista, titolo, durata), poi quella libera. Il formato LRC
// sincronizzato diventa una lista di righe con il tempo in secondi.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    // Testi visibili nel pannello musica: scelta dell'utente, ricordata in settings.json.
    readonly property bool shown: Settings.media.lyrics

    // Altri che vogliono il testo (es. il widget musica del desktop): contatore, come Performance.
    property int users: 0
    readonly property bool active: shown || users > 0

    function toggle(): void {
        Settings.media.lyrics = !Settings.media.lyrics;
    }
    // "idle" | "loading" | "synced" | "plain" | "instrumental" | "missing" | "error"
    property string status: "idle"
    // Righe: {time (secondi, -1 se non sincronizzato), text}.
    property var lines: []
    readonly property bool synced: status === "synced"

    property string _key: ""
    property var _cache: ({})

    readonly property string wantedKey: Media.hasPlayer ? `${Media.artist}|${Media.title}|${Math.round(Media.length)}` : ""

    // Indice della riga che si sta cantando alla posizione data (-1 prima della prima).
    function indexAt(seconds: real): int {
        let lo = 0, hi = lines.length - 1, found = -1;
        while (lo <= hi) {
            const mid = (lo + hi) >> 1;
            if (lines[mid].time <= seconds) {
                found = mid;
                lo = mid + 1;
            } else {
                hi = mid - 1;
            }
        }
        return found;
    }

    // "[01:23.45] testo" → {time: 83.45, text}. Righe vuote = pause (restano, come respiro).
    function parseLrc(lrc: string): var {
        const out = [];
        for (const raw of lrc.split("\n")) {
            const m = raw.match(/^\[(\d+):(\d+(?:\.\d+)?)\](.*)$/);
            if (m)
                out.push({
                    time: parseInt(m[1]) * 60 + parseFloat(m[2]),
                    text: m[3].trim()
                });
        }
        return out;
    }

    // Titoli dei video ("Brano (Official Video)", "Artista - Brano"): via le aggiunte per la ricerca libera.
    function cleanTitle(t: string): string {
        return t.replace(/\s*[\(\[][^\)\]]*(official|video|lyric|audio|visualizer|remaster)[^\)\]]*[\)\]]/gi, "").trim();
    }

    function apply(result: var): void {
        if (!result) {
            status = "missing";
            lines = [];
        } else if (result.instrumental) {
            status = "instrumental";
            lines = [];
        } else if (result.syncedLyrics) {
            lines = parseLrc(result.syncedLyrics);
            status = "synced";
        } else if (result.plainLyrics) {
            lines = result.plainLyrics.split("\n").map(text => ({
                        time: -1,
                        text: text.trim()
                    }));
            status = "plain";
        } else {
            status = "missing";
            lines = [];
        }
    }

    function fetch(): void {
        if (!active || wantedKey === "" || wantedKey === _key)
            return;
        _key = wantedKey;
        if (_cache[_key] !== undefined) {
            apply(_cache[_key]);
            return;
        }
        status = "loading";
        lines = [];
        request.key = _key;
        // $1 artista, $2 titolo, $3 durata, $4 titolo ripulito. Risposta: un oggetto (esatta)
        // oppure un array (libera); "-f": 404 = non trovato → si passa alla ricerca libera.
        request.command = ["sh", "-c", 'ua="quickshell-lyrics"; base=https://lrclib.net/api; ' + 'curl -sf --max-time 10 -A "$ua" -G "$base/get" --data-urlencode "artist_name=$1" --data-urlencode "track_name=$2" ${3:+-d duration=$3} ' + '|| curl -sf --max-time 10 -A "$ua" -G "$base/search" --data-urlencode "q=$1 $4"', "sh", Media.artist, Media.title, Media.length > 0 ? String(Math.round(Media.length)) : "", cleanTitle(Media.title)];
        request.running = true;
    }

    // Brano cambiato o testi appena aperti: si cerca dopo un attimo (i metadati arrivano a pezzi).
    onWantedKeyChanged: debounce.restart()
    onActiveChanged: if (active)
        debounce.restart()

    Timer {
        id: debounce

        interval: Motion.lyricsFetchDelay
        onTriggered: root.fetch()
    }

    Process {
        id: request

        property string key: ""

        stdout: StdioCollector {
            id: out
        }
        onExited: code => {
            // Rete assente o server giù: niente cache, si riproverà al prossimo cambio/apertura.
            if (code !== 0) {
                if (key === root._key) {
                    root.status = "error";
                    root._key = "";
                }
                return;
            }
            let result = null;
            try {
                const data = JSON.parse(out.text);
                // Ricerca libera: il primo con testo sincronizzato, altrimenti il primo.
                result = Array.isArray(data) ? (data.find(r => r.syncedLyrics) ?? data[0] ?? null) : data;
            } catch (e) {
                result = null;
            }
            root._cache[key] = result;
            if (key === root._key)
                root.apply(result);
            // Brano cambiato durante la richiesta: si cerca quello nuovo.
            if (root.wantedKey !== root._key)
                debounce.restart();
        }
    }
}
