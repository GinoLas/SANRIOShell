pragma Singleton
// Ricerca delle app (voci .desktop, modulo nativo DesktopEntries) per il launcher.
// Ricerca "fuzzy": va bene anche scrivere le lettere sparse ("ffx" → Firefox); contano di più
// le corrispondenze all'inizio del nome o di una parola. A parità, vince l'app usata più spesso
// (contatore salvato in settings.json). Con la ricerca vuota: le più usate, poi in ordine alfabetico.
import QtQuick
import Quickshell
import qs.common

Singleton {
    id: root

    readonly property list<DesktopEntry> apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)

    function usageOf(app: DesktopEntry): int {
        return Settings.launcher.usage[app.id] ?? 0;
    }

    // Punteggio di `query` dentro `text` (0 = nessuna corrispondenza).
    function fuzzy(query: string, text: string): real {
        if (!text)
            return 0;
        const t = text.toLowerCase();
        const i = t.indexOf(query);
        if (i === 0)
            return 100;
        if (i > 0)
            return " -_.".includes(t[i - 1]) ? 85 : 70;
        // Lettere nell'ordine giusto ma non attaccate: meno punti quanto più sono sparse.
        let from = 0, last = -1, gaps = 0;
        for (const c of query) {
            const j = t.indexOf(c, from);
            if (j < 0)
                return 0;
            if (last >= 0)
                gaps += j - last - 1;
            last = j;
            from = j + 1;
        }
        return Math.max(1, 50 - gaps * 3);
    }

    function score(app: DesktopEntry, query: string): real {
        const best = Math.max(fuzzy(query, app.name), fuzzy(query, app.genericName) * 0.8, ...app.keywords.map(k => fuzzy(query, k) * 0.7), fuzzy(query, app.comment) * 0.4);
        // Bonus per l'uso, piccolo: non deve battere una corrispondenza molto migliore.
        return best > 0 ? best + Math.min(15, Math.log2(1 + usageOf(app)) * 3) : 0;
    }

    function search(query: string): list<DesktopEntry> {
        const q = query.trim().toLowerCase();
        if (q === "")
            return [...apps].sort((a, b) => (usageOf(b) - usageOf(a)) || a.name.localeCompare(b.name));
        return apps.map(a => ({
                    app: a,
                    s: score(a, q)
                })).filter(r => r.s > 0).sort((a, b) => b.s - a.s).map(r => r.app);
    }

    function launch(app: DesktopEntry): void {
        const usage = Object.assign({}, Settings.launcher.usage);
        usage[app.id] = (usage[app.id] ?? 0) + 1;
        // Nuovo oggetto: JsonAdapter salva solo se la proprietà viene riassegnata.
        Settings.launcher.usage = usage;
        app.execute();
    }
}
