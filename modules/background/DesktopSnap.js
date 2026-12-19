// Aggancio dei widget del desktop mentre li si trascina (funzioni pure, nessuno stato).
// Per ogni asse si cercano "guide": bordi e centri degli altri widget visibili (anche accostati
// con uno spazio fisso), centro dello schermo e margini. Se una è abbastanza vicina il widget vi
// si allinea e la guida viene disegnata; altrimenti l'angolo si aggancia alla griglia.
.pragma library

// Posizioni candidate dell'angolo (start) su un asse, con la coordinata della guida da disegnare.
function candidates(size, others, screen, t) {
    const list = [
        { pos: screen / 2 - size / 2, guide: screen / 2 },
        { pos: t.margin, guide: t.margin },
        { pos: screen - t.margin - size, guide: screen - t.margin }
    ];
    for (const o of others) {
        const lo = o.start, hi = o.start + o.size, mid = o.start + o.size / 2;
        list.push({ pos: lo, guide: lo });                  // bordi iniziali allineati
        list.push({ pos: hi - size, guide: hi });           // bordi finali allineati
        list.push({ pos: mid - size / 2, guide: mid });     // centri allineati
        list.push({ pos: hi + t.gap, guide: hi + t.gap });  // accanto, dopo
        list.push({ pos: lo - t.gap - size, guide: lo - t.gap }); // accanto, prima
    }
    return list;
}

function snapAxis(pos, size, others, screen, t) {
    let best = null;
    for (const c of candidates(size, others, screen, t)) {
        // Guide che porterebbero il widget fuori dallo schermo: scartate (la linea mentirebbe).
        if (c.pos < 0 || c.pos > screen - size)
            continue;
        const d = Math.abs(c.pos - pos);
        if (d <= t.snapDistance && (best === null || d < Math.abs(best.pos - pos)))
            best = c;
    }
    const p = best ? best.pos : Math.round(pos / t.snap) * t.snap;
    return { pos: Math.max(0, Math.min(screen - size, p)), guide: best ? best.guide : -1 };
}

// widget: il DesktopWidget trascinato; x, y: posizione voluta; t: Theme.desktop.
function place(widget, x, y, t) {
    const area = widget.parent;
    const others = [];
    for (const c of area.children)
        if (c !== widget && c.key !== undefined && c.present)
            others.push(c);
    const sx = snapAxis(x, widget.width, others.map(o => ({ start: o.x, size: o.width })), area.width, t);
    const sy = snapAxis(y, widget.height, others.map(o => ({ start: o.y, size: o.height })), area.height, t);
    return { x: sx.pos, y: sy.pos, guideX: sx.guide, guideY: sy.guide };
}
