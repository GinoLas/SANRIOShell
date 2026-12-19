pragma Singleton
// Impostazioni utente, salvate in config/settings.json e applicate al volo.
// Chi vuole cambiare un'impostazione assegna la proprietà (es. Settings.character = "kuromi"):
// il JsonAdapter se ne accorge e riscrive il file. Se il file viene modificato a mano,
// watchChanges lo ricarica e tutta la shell si aggiorna.

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Personaggio attivo (id di config/characters.json).
    property alias character: adapter.character
    // "auto" = segue il darkMode del personaggio; "light" / "dark" = forzato.
    property alias colorMode: adapter.colorMode
    // Riduce durate e toglie il rimbalzo a tutte le animazioni (vedi Motion).
    property alias reduceMotion: adapter.reduceMotion
    property alias bar: adapter.bar
    property alias clock: adapter.clock
    property alias media: adapter.media
    property alias nightLight: adapter.nightLight
    property alias wallpaper: adapter.wallpaper
    property alias launcher: adapter.launcher
    property alias user: adapter.user
    property alias notifications: adapter.notifications
    property alias pomodoro: adapter.pomodoro
    property alias weather: adapter.weather
    property alias desktop: adapter.desktop

    // true dopo la prima lettura: evita di applicare valori di default "provvisori".
    readonly property bool loaded: file.loaded

    FileView {
        id: file

        path: Quickshell.shellPath("config/settings.json")
        // Il file mancante è un caso previsto (primo avvio): niente warning nel log.
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        // Ogni modifica fatta dalla shell viene scritta subito su disco.
        onAdapterUpdated: writeAdapter()
        // Primo avvio: il file non esiste ancora → lo creiamo con i valori di default.
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property string character: "my-melody"
            property string colorMode: "auto"
            property bool reduceMotion: false

            property JsonObject bar: JsonObject {
                property int height: 44
                // Elementi facoltativi della barra (menu della shell → Barra).
                property bool showWorkspaces: true
                property bool showSearch: true
                property bool showMedia: true
                property bool showTray: true
                property bool showStatus: true
                property bool showNotifications: true
            }

            property JsonObject clock: JsonObject {
                property bool use24h: true
            }

            property JsonObject media: JsonObject {
                // Testi della canzone visibili nel pannello musica.
                property bool lyrics: false
                // "classic" = copertina sopra e controlli sotto; "immersive" = copertina a tutto pannello.
                property string layout: "classic"
            }

            property JsonObject nightLight: JsonObject {
                property bool enabled: false
                // Temperatura colore in kelvin (6500 = neutro; più basso = più caldo).
                property int temperature: 4000
            }

            property JsonObject wallpaper: JsonObject {
                // "custom" = immagine scelta (path; vuoto = colore del tema);
                // "character" = il wallpaper.* del personaggio attivo, che cambia con lui.
                property string mode: "custom"
                property string path: ""
            }

            property JsonObject user: JsonObject {
                // Immagine da cui è stata ricavata ~/.face (per evidenziarla nella griglia).
                property string avatarSource: ""
                // Forma della foto profilo: circle | square | cookie9 | cookie12 | flower | clover.
                property string avatarShape: "circle"
            }

            property JsonObject launcher: JsonObject {
                // Quante volte è stata avviata ogni app (id .desktop → numero): le più usate in alto.
                property var usage: ({})
            }

            property JsonObject notifications: JsonObject {
                // Non disturbare: lo userà il centro notifiche (Fase 6).
                property bool doNotDisturb: false
                // Durata dei toast normali in secondi (quelli a bassa priorità durano il 60%).
                property real toastSeconds: 6.5
            }

            property JsonObject desktop: JsonObject {
                // Widget sullo sfondo nei workspace vuoti (le loro pill lasciano la barra).
                property bool widgets: true
                property bool clock: true
                property bool weather: true
                property bool media: true
                // Orologio: "stacked" (ore sopra i minuti, come il Pixel), "inline" (una riga),
                // "classic" (bianco con la data, come il blocco).
                property string clockStyle: "stacked"
                property string clockSize: "m"
                // "accent" (colore del tema), "duo" (ore e minuti in due toni), "white".
                property string clockColor: "accent"
                // "flex" (Roboto Flex pesante e largo) o "character" (font del personaggio).
                property string clockFont: "flex"
                property bool clockDate: true
                // Santino: un'immagine a scelta, ritagliata in una forma come la foto profilo.
                property bool santino: true
                property string santinoPath: ""
                property string santinoShape: "cookie12"
                // Dimensioni scelte: nome → fattore (uno di Theme.desktop.sizeSteps).
                property var sizes: ({})
                // Posizioni scelte trascinando: nome → {x, y} del centro, in frazioni dello schermo.
                property var positions: ({})
            }

            property JsonObject weather: JsonObject {
                // Località scelta nel pannello meteo (vuota = nessuna: la pill invita a sceglierla).
                property string name: ""
                property string region: ""
                property real latitude: 0
                property real longitude: 0
            }

            property JsonObject pomodoro: JsonObject {
                // Durate in minuti; dopo `rounds` sessioni di concentrazione c'è la pausa lunga.
                property int focusMinutes: 25
                property int shortBreakMinutes: 5
                property int longBreakMinutes: 15
                property int rounds: 4
            }
        }
    }
}
