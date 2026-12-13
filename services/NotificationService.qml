pragma Singleton
// Server delle notifiche della shell (org.freedesktop.Notifications, modulo nativo Quickshell).
// Ogni notifica ricevuta resta nella cronologia (centro notifiche) finché non la chiudi; in più
// compare come toast, salvo con "Non disturbare" attivo (le critiche passano comunque) o con il
// centro notifiche già aperto. Espone anche i raggruppamenti per app e il contatore dei non letti.
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.common

Singleton {
    id: root

    readonly property list<Notification> history: server.trackedNotifications.values
    readonly property int count: history.length
    readonly property bool doNotDisturb: Settings.notifications.doNotDisturb
    readonly property bool centerOpen: GlobalStates.openPanel === "notifications"

    // Toast attualmente sullo schermo (i più recenti in cima).
    property list<Notification> popups: []
    // Arrivate da quando il centro è stato aperto l'ultima volta.
    property int unread: 0
    // Ora di arrivo per id (la specifica delle notifiche non la fornisce).
    property var _times: ({})
    // "Adesso", aggiornato ogni minuto: fa ricalcolare i "5 min fa".
    property date now: new Date()

    // Raggruppate per app, gruppo con la notifica più recente per primo.
    readonly property var groups: {
        const map = {};
        for (const n of history) {
            const key = n.appName || "Sistema";
            if (!map[key])
                map[key] = {
                    appName: key,
                    notifications: []
                };
            map[key].notifications.push(n);
        }
        const list = Object.values(map);
        for (const g of list)
            g.notifications.sort((a, b) => timeOf(b) - timeOf(a));
        return list.sort((a, b) => timeOf(b.notifications[0]) - timeOf(a.notifications[0]));
    }

    function timeOf(n: Notification): real {
        return _times[n.id] ?? 0;
    }

    // "adesso", "5 min fa", "2 h fa", "ieri", altrimenti la data.
    function relativeTime(n: Notification): string {
        const t = timeOf(n);
        if (t === 0)
            return "";
        const minutes = Math.floor((now.getTime() - t) / 60000);
        if (minutes < 1)
            return "adesso";
        if (minutes < 60)
            return `${minutes} min fa`;
        const hours = Math.floor(minutes / 60);
        if (hours < 24)
            return `${hours} h fa`;
        return hours < 48 ? "ieri" : Qt.formatDate(new Date(t), "d MMM");
    }

    // Durata del toast: quella chiesta dall'app, altrimenti in base all'urgenza (0 = resta).
    function timeoutOf(n: Notification): int {
        if (n.urgency === NotificationUrgency.Critical)
            return 0;
        if (n.expireTimeout > 0)
            return n.expireTimeout * 1000;
        return n.urgency === NotificationUrgency.Low ? Motion.toastLowTimeout : Motion.toastNormalTimeout;
    }

    // Toglie il toast dallo schermo (la notifica resta nel centro).
    function hidePopup(n: Notification): void {
        popups = popups.filter(p => p !== n);
    }

    // Toast scaduto: le notifiche "transient" non restano nella cronologia.
    function expire(n: Notification): void {
        if (n.transient)
            dismiss(n);
        else
            hidePopup(n);
    }

    // Chiude davvero la notifica (sparisce anche dal centro).
    function dismiss(n: Notification): void {
        hidePopup(n);
        n.dismiss();
    }

    function dismissGroup(appName: string): void {
        for (const n of history.filter(n => (n.appName || "Sistema") === appName))
            dismiss(n);
    }

    function clearAll(): void {
        for (const n of [...history])
            dismiss(n);
    }

    // Azione predefinita (clic sulla notifica), se l'app ne dichiara una.
    function defaultAction(n: Notification): NotificationAction {
        return n.actions.find(a => a.identifier === "default") ?? null;
    }

    function invoke(n: Notification, action: NotificationAction): void {
        action.invoke();
        // Le notifiche "resident" restano dopo un'azione; le altre si chiudono.
        if (!n.resident)
            dismiss(n);
        else
            hidePopup(n);
    }

    // Dopo la chiusura di una notifica: i non letti non possono superare quelle rimaste.
    function clampUnread(): void {
        unread = Math.min(unread, count);
    }

    function toggleDoNotDisturb(): void {
        Settings.notifications.doNotDisturb = !Settings.notifications.doNotDisturb;
    }

    onCenterOpenChanged: if (centerOpen) {
        unread = 0;
        popups = [];
    }

    Timer {
        running: root.count > 0
        interval: 60000
        repeat: true
        onTriggered: root.now = new Date()
    }

    NotificationServer {
        id: server

        // Le notifiche sopravvivono al ricaricamento della config (sviluppo).
        keepOnReload: true
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        actionsSupported: true
        actionIconsSupported: false
        imageSupported: true
        inlineReplySupported: true

        onNotification: n => {
            // Senza `tracked` la notifica verrebbe scartata subito.
            n.tracked = true;
            root.now = new Date();
            root._times[n.id] = root.now.getTime();
            root._times = root._times;
            const critical = n.urgency === NotificationUrgency.Critical;
            if (root.centerOpen) {
                if (n.transient)
                    n.dismiss();
                return;
            }
            root.unread++;
            if (!root.doNotDisturb || critical)
                root.popups = [n, ...root.popups.filter(p => p !== n)];
        }
    }

    // Una notifica chiusa (dall'app, scaduta o da noi) sparisce anche dai toast.
    Instantiator {
        model: root.history

        Connections {
            required property Notification modelData

            target: modelData
            function onClosed(): void {
                // Una notifica ritirata dall'app (es. il lettore al cambio brano) non è più "da leggere".
                Qt.callLater(root.clampUnread);
                root.hidePopup(modelData);
            }
        }
    }
}
