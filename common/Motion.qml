pragma Singleton
// Preset di movimento Material 3 Expressive, usati da tutta la shell.
// "Spatial" = posizioni e dimensioni: curve con overshoot (effetto molla, leggero rimbalzo).
// "Effects" = colori e opacità: nessun rimbalzo.
// Le curve sono i token ufficiali M3 Expressive espressi come cubic-bezier; con
// Settings.reduceMotion le durate si accorciano e il rimbalzo sparisce.

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property bool reduced: Settings.reduceMotion
    // Con "Riduci animazioni" tutto dura una frazione e senza overshoot.
    readonly property real factor: reduced ? 0.25 : 1.0

    // Durate (ms).
    readonly property int spatialFastDuration: Math.round(350 * factor)
    readonly property int spatialDefaultDuration: Math.round(500 * factor)
    readonly property int spatialSlowDuration: Math.round(650 * factor)
    // Espansione dei pannelli dalla barra: un po' più lunga e più "molla" degli altri.
    readonly property int panelDuration: Math.round(700 * factor)
    readonly property int panelCloseDuration: Math.round(600 * factor)
    readonly property int effectsFastDuration: Math.round(150 * factor)
    readonly property int effectsDefaultDuration: Math.round(200 * factor)
    readonly property int effectsSlowDuration: Math.round(300 * factor)
    // "Respiro" lento (es. batteria in carica): un ciclo completo dura il doppio.
    readonly property int breathDuration: 1200
    // Quanto resta visibile l'OSD dopo l'ultimo cambiamento.
    readonly property int osdHideDelay: 1500
    // Menu sessione: quanto resta valida la richiesta di conferma (riavvia, spegni, esci).
    readonly property int confirmTimeout: 4000
    // Attesa fra blocco confermato e sospensione (tempo per rilasciare i tasti).
    readonly property int suspendSettleDelay: 1500
    // Testo che scorre (marquee): pausa agli estremi e velocità in px al secondo.
    // Durata dei toast per urgenza (le critiche restano finché non le chiudi).
    readonly property int toastNormalTimeout: Math.round(Settings.notifications.toastSeconds * 1000)
    readonly property int toastLowTimeout: Math.round(toastNormalTimeout * 0.6)
    // Dissolvenza fra uno sfondo e il successivo.
    readonly property int wallpaperDuration: Math.round(900 * factor)
    // Attesa prima di ricopiare il tema nella schermata di accesso SDDM (la palette arriva dopo).
    readonly property int sddmSyncDelay: 3000
    readonly property int marqueePause: 2000
    readonly property int marqueeSpeed: 35
    // Onda della barra di avanzamento: un ciclo completo.
    readonly property int waveDuration: 2000
    // Barrette "equalizzatore": ogni quanto cambiano altezza.
    readonly property int equalizerInterval: 500
    // Pagina Prestazioni: ogni quanto si rileggono CPU, memoria e processi (solo a pannello aperto).
    readonly property int performanceInterval: 2000
    // Meteo: ogni quanto riscaricare le previsioni (controllato a ogni minuto dell'orologio).
    readonly property int weatherInterval: 30 * 60 * 1000
    // Testi delle canzoni: ogni quanto si rilegge la posizione per evidenziare la riga (solo a testi visibili).
    readonly property int lyricsPollInterval: 200
    // Attesa dopo un cambio di brano prima di cercare il testo (titolo e durata arrivano a pezzi).
    readonly property int lyricsFetchDelay: 600
    // Dopo una pausa della musica: attesa prima di rileggere la posizione dal lettore (MediaProgress).
    readonly property int mediaPauseCheckDelay: 600
    // Screenshot: attesa fra la chiusura della selezione e lo scatto (la selezione non deve finire nella foto).
    readonly property int screenshotHideDelay: 150

    // Menu della tray: tempo per raggiungerlo dall'icona, e tolleranza quando il mouse esce.
    readonly property int menuReachDelay: 1500
    readonly property int menuLeaveDelay: 350
    // Cambio di personaggio: una dissolvenza di colori lunga e morbida, ben visibile.
    readonly property int themeDuration: Math.round(800 * factor)

    // Curve bezier nel formato di Easing.BezierSpline: [x1, y1, x2, y2, 1, 1].
    // Valori y > 1 = la curva supera la destinazione e torna indietro (la "molla").
    readonly property list<real> spatialFastCurve: reduced ? effectsCurve : [0.42, 1.67, 0.21, 0.90, 1, 1]
    readonly property list<real> spatialDefaultCurve: reduced ? effectsCurve : [0.38, 1.21, 0.22, 1.00, 1, 1]
    readonly property list<real> spatialSlowCurve: reduced ? effectsCurve : [0.39, 1.29, 0.35, 0.98, 1, 1]
    // Overshoot più marcato (≈ 10%) rispetto agli standard M3: richiesto dall'utente.
    readonly property list<real> panelCurve: reduced ? effectsCurve : [0.34, 1.56, 0.42, 0.98, 1, 1]
    // Chiusura: stessa elasticità dell'apertura, così la pill "atterra" rimbalzando.
    readonly property list<real> panelCloseCurve: reduced ? effectsCurve : [0.34, 1.56, 0.42, 0.98, 1, 1]
    readonly property list<real> effectsCurve: [0.34, 0.80, 0.34, 1.00, 1, 1]
    // Standard emphasized (decelerate): per le transizioni lunghe di colore.
    readonly property list<real> emphasizedCurve: [0.05, 0.7, 0.1, 1.0, 1, 1]
}
