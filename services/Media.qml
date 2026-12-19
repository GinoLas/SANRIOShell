pragma Singleton
// Lettori multimediali via MPRIS (modulo nativo Quickshell.Services.Mpris): Spotify,
// browser, Metrolist, mpv… Sceglie il lettore "attivo" e ne espone dati e comandi.
// Regola di scelta: quello scelto a mano (finché esiste) › quello che sta suonando ›
// l'ultimo usato › il primo disponibile.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.common

Singleton {
    id: root

    readonly property list<MprisPlayer> players: Mpris.players.values
    // Scelto dall'utente (scroll sulla pill, selettore nel pannello).
    property MprisPlayer manualPlayer: null
    // Il lettore che sta suonando adesso (se più d'uno, il primo).
    readonly property MprisPlayer playingPlayer: players.find(p => p.isPlaying) ?? null
    // Ultimo lettore che ha suonato: se va in pausa resta lui, non si salta altrove.
    // Aggiornato da playingPlayer e NON da active: altrimenti active dipenderebbe da se stesso.
    property MprisPlayer lastPlayer: null
    onPlayingPlayerChanged: if (playingPlayer)
        lastPlayer = playingPlayer

    readonly property MprisPlayer active: {
        if (manualPlayer && players.includes(manualPlayer))
            return manualPlayer;
        if (playingPlayer)
            return playingPlayer;
        if (lastPlayer && players.includes(lastPlayer))
            return lastPlayer;
        return players[0] ?? null;
    }

    readonly property bool hasPlayer: active !== null
    readonly property bool isPlaying: active?.isPlaying ?? false
    readonly property string title: active?.trackTitle || "Titolo sconosciuto"
    readonly property string artist: active?.trackArtist ?? ""
    readonly property string album: active?.trackAlbum ?? ""
    readonly property string artUrl: active?.trackArtUrl ?? ""
    // Secondi.
    // Durata del brano. Firefox (YouTube) dopo ogni seek ripubblica i metadati SENZA durata e
    // Quickshell allora riporta come durata la posizione corrente: la barra salterebbe in fondo.
    // Teniamo quindi la durata più lunga vista per lo stesso brano (lettore + titolo + url).
    property real length: 0
    property string _lengthKey: ""

    function _updateLength(): void {
        const key = active ? `${active.dbusName}|${active.trackTitle}|${active.metadata["xesam:url"] ?? ""}` : "";
        const raw = active?.lengthSupported ? active.length : 0;
        if (key !== _lengthKey) {
            _lengthKey = key;
            length = raw;
        } else if (raw > length) {
            length = raw;
        }
    }

    onActiveChanged: _updateLength()
    onTitleChanged: _updateLength()

    Connections {
        target: root.active
        function onLengthChanged(): void {
            root._updateLength();
        }
        function onMetadataChanged(): void {
            root._updateLength();
        }
    }
    // Colore della copertina, per tingere la pill: il più vivace fra gli 8 principali
    // (saturazione × luminosità), "transparent" se non c'è. ColorQuantizer legge solo file
    // locali: le copertine web (Metrolist, browser) si scaricano prima in cache, una per brano.
    readonly property var albumColors: quantizer.colors
    readonly property color albumColor: {
        let best = "transparent", score = 0.05;
        for (const c of albumColors) {
            const s = c.hsvSaturation * c.hsvValue;
            if (s > score) {
                score = s;
                best = c;
            }
        }
        return best;
    }
    // Versioni del colore della copertina leggibili sopra la copertina scurita (layout a copertina
    // intera): una chiara per barra e pulsante play, una molto scura per l'icona sul pulsante.
    // Senza colore (copertina grigia o assente) restano bianco e nero.
    readonly property color albumLight: albumColor.a > 0 ? Qt.hsla(albumColor.hslHue, Math.min(1, albumColor.hslSaturation * 1.1), Math.max(0.72, Math.min(0.82, albumColor.hslLightness)), 1) : Theme.media.onImage
    readonly property color albumDark: albumColor.a > 0 ? Qt.hsla(albumColor.hslHue, Math.min(1, albumColor.hslSaturation), 0.16, 1) : Theme.scrim
    property string _coverFile: ""

    onArtUrlChanged: {
        if (artUrl === "" || artUrl.startsWith("file://")) {
            _coverFile = artUrl;
            return;
        }
        if (!artUrl.startsWith("http"))
            return;
        let h = 0;
        for (let i = 0; i < artUrl.length; i++)
            h = (h * 31 + artUrl.charCodeAt(i)) | 0;
        coverDownload.target = `${Quickshell.cacheDir}/covers/${(h >>> 0).toString(16)}`;
        coverDownload.running = false;
        coverDownload.running = true;
    }

    // Scarica la copertina (se non c'è già) e tiene in cache solo quella corrente.
    Process {
        id: coverDownload

        property string target: ""

        command: ["sh", "-c", 'mkdir -p "${2%/*}" && find "${2%/*}" -type f ! -path "$2" -delete; [ -s "$2" ] || curl -sf --max-time 10 -o "$2" "$1"', "sh", root.artUrl, target]
        onExited: code => {
            if (code === 0)
                root._coverFile = `file://${target}`;
        }
    }

    ColorQuantizer {
        id: quantizer

        source: root._coverFile
        depth: 3
        rescaleSize: 64
    }

    readonly property bool canSeek: (active?.canSeek ?? false) && (active?.positionSupported ?? false) && length > 0

    function togglePlaying(): void {
        if (active?.canTogglePlaying)
            active.togglePlaying();
    }

    function next(): void {
        if (active?.canGoNext)
            active.next();
    }

    function previous(): void {
        if (active?.canGoPrevious)
            active.previous();
    }

    function seek(seconds: real): void {
        if (canSeek)
            active.position = Math.max(0, Math.min(length, seconds));
    }

    function select(player: MprisPlayer): void {
        manualPlayer = player;
    }

    // delta = +1 / -1: lettore successivo/precedente (rotellina sulla pill).
    function cycle(delta: int): void {
        if (players.length < 2)
            return;
        const i = Math.max(0, players.indexOf(active));
        manualPlayer = players[(i + delta + players.length) % players.length];
    }

    // Nome dell'app ("Spotify", "Firefox", …).
    function playerName(player: MprisPlayer): string {
        return player?.identity || player?.desktopEntry || "Lettore";
    }

    // Icona dell'app dal suo file .desktop, se lo troviamo.
    function playerIcon(player: MprisPlayer): string {
        const entry = player?.desktopEntry ? DesktopEntries.heuristicLookup(player.desktopEntry) : null;
        return entry?.icon ?? "";
    }

    // 125 → "2:05"
    function formatTime(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds));
        const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60;
        const mm = h > 0 ? String(m).padStart(2, "0") : String(m);
        return (h > 0 ? h + ":" : "") + mm + ":" + String(r).padStart(2, "0");
    }
}
