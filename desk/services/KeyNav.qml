pragma Singleton

import QtQuick
import Quickshell

// Panellerde klavyeyle gezinme (kontrol merkezi, bildirim merkezi, müzik paneli).
// Tıklanabilir her öğenin içinde bir NavTarget (components/NavTarget.qml) durur; panel tuşları
// handle()'a verir:
//   oklar        o yöndeki en yakın öğe (sürgüde ←/→ değeri değiştirir)
//   Tab          sıradaki öğe, Shift+Tab önceki
//   Enter/Boşluk seçili öğeyi çalıştırır
//   Delete       seçili öğe silinebiliyorsa siler (bildirim)
// İlk tuşa kadar hiçbir öğe seçili değil; panel açılınca ve sayfa değişince sıfırlanır.
// Yazı kutusu seçilince yazmaya hazır olur; başka öğeye geçilince klavye odağı panelin
// "sink"ine döner (yoksa Boşluk ve Enter yazı kutusuna giderdi).
Singleton {
    id: root

    property Item current: null

    function reset() {
        current = null;
    }

    function select(target, sink) {
        current = target;
        if (!target)
            return;
        ensureVisible(target);
        if (target.field)
            target.field.forceActiveFocus();
        else if (sink)
            sink.forceActiveFocus();
    }

    // Paneldeki görünür, etkin hedefler
    function targets(panel) {
        const list = [];
        const walk = item => {
            for (const child of item.children) {
                if (!child.visible)
                    continue;
                if (child.navTarget === true && child.enabled && child.width > 0 && child.height > 0)
                    list.push(child);
                walk(child);
            }
        };
        walk(panel);
        return list;
    }

    function contains(panel, item) {
        for (let p = item; p; p = p.parent) {
            if (p === panel)
                return true;
        }
        return false;
    }

    function rect(item, panel) {
        const p = item.mapToItem(panel, 0, 0);
        return {
            x: p.x,
            y: p.y,
            w: item.width,
            h: item.height,
            cx: p.x + item.width / 2,
            cy: p.y + item.height / 2
        };
    }

    // Okuma sırası: yukarıdan aşağı, aynı satırda soldan sağa
    function ordered(list, panel) {
        return list.map(t => ({
                    target: t,
                    r: rect(t, panel)
                })).sort((a, b) => Math.abs(a.r.y - b.r.y) > 6 ? a.r.y - b.r.y : a.r.x - b.r.x).map(e => e.target);
    }

    function overlap(a1, a2, b1, b2) {
        return Math.min(a2, b2) - Math.max(a1, b1);
    }

    // O yöndeki en yakın hedef: önce yakınlık, sonra hizalılık (yandan örtüşenlerde baş kenarlar,
    // örtüşmeyenlerde merkezler). ←/→ yalnızca aynı satırdakilere geçer; ↑/↓ gerekirse çaprazdakine.
    function nearest(list, from, key, panel) {
        const c = rect(from, panel);
        const vertical = key === Qt.Key_Down || key === Qt.Key_Up;
        let best = null;
        let bestScore = Infinity;
        for (const t of list) {
            if (t === from)
                continue;
            const r = rect(t, panel);
            let gap;
            let side;
            let offset;
            if (vertical) {
                if (key === Qt.Key_Down ? r.cy <= c.cy + 2 : r.cy >= c.cy - 2)
                    continue;
                gap = Math.max(0, key === Qt.Key_Down ? r.y - (c.y + c.h) : c.y - (r.y + r.h));
                side = overlap(c.x, c.x + c.w, r.x, r.x + r.w);
                offset = side > 0 ? Math.abs(r.x - c.x) : Math.abs(r.cx - c.cx);
            } else {
                if (key === Qt.Key_Right ? r.cx <= c.cx + 2 : r.cx >= c.cx - 2)
                    continue;
                gap = Math.max(0, key === Qt.Key_Right ? r.x - (c.x + c.w) : c.x - (r.x + r.w));
                side = overlap(c.y, c.y + c.h, r.y, r.y + r.h);
                offset = side > 0 ? Math.abs(r.y - c.y) : Math.abs(r.cy - c.cy);
            }
            if (side <= 0 && !vertical)
                continue;
            const score = gap * 2 + (side > 0 ? offset * 0.1 : 10000 + offset);
            if (score < bestScore) {
                bestScore = score;
                best = t;
            }
        }
        return best;
    }

    // Hedefin içinde durduğu kaydırılabilir alan (Flickable, ListView)
    function flickableOf(item) {
        for (let p = item.parent; p; p = p.parent) {
            if (p.contentY !== undefined && p.contentItem !== undefined && p.flickableDirection !== undefined)
                return p;
        }
        return null;
    }

    function maxContentY(flick) {
        return flick.originY + Math.max(0, flick.contentHeight - flick.height);
    }

    // Seçilen öğe kaydırılabilir alanın dışındaysa görünür olacak kadar kaydır
    function ensureVisible(item) {
        const flick = flickableOf(item);
        if (!flick)
            return;
        const y = item.mapToItem(flick.contentItem, 0, 0).y;
        if (y < flick.contentY)
            flick.contentY = Math.max(flick.originY, y - 6);
        else if (y + item.height > flick.contentY + flick.height)
            flick.contentY = Math.min(maxContentY(flick), y + item.height - flick.height + 6);
    }

    // Aşağıda/yukarıda hedef kalmadıysa listeyi biraz kaydır (ListView görünmeyen satırları kurmaz)
    function scroll(item, direction) {
        const flick = flickableOf(item);
        if (!flick)
            return false;
        const before = flick.contentY;
        const step = Math.max(item.height, 40);
        flick.contentY = Math.max(flick.originY, Math.min(maxContentY(flick), before + direction * step));
        if (flick.forceLayout)
            flick.forceLayout();
        return flick.contentY !== before;
    }

    // Tuşu işlediyse true. sink: panelin klavye odağını tutan öğesi
    function handle(panel, event, sink) {
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
            return false;
        const key = event.key;
        const cur = current && contains(panel, current) && current.visible && current.enabled ? current : null;

        switch (key) {
        case Qt.Key_Up:
        case Qt.Key_Down:
        case Qt.Key_Left:
        case Qt.Key_Right:
            {
                const horizontal = key === Qt.Key_Left || key === Qt.Key_Right;
                if (cur && cur.horizontal && horizontal) {
                    cur.stepped(key === Qt.Key_Right ? 1 : -1);
                    return true;
                }
                const all = targets(panel);
                if (!cur) {
                    const list = ordered(all, panel);
                    select(key === Qt.Key_Up || key === Qt.Key_Left ? list[list.length - 1] ?? null : list[0] ?? null, sink);
                    return true;
                }
                let next = nearest(all, cur, key, panel);
                if (!next && !horizontal && scroll(cur, key === Qt.Key_Down ? 1 : -1))
                    next = nearest(targets(panel), cur, key, panel);
                if (next)
                    select(next, sink);
                return true;
            }
        case Qt.Key_Tab:
        case Qt.Key_Backtab:
            {
                const list = ordered(targets(panel), panel);
                if (list.length === 0)
                    return true;
                const back = key === Qt.Key_Backtab || (event.modifiers & Qt.ShiftModifier);
                const i = cur ? list.indexOf(cur) : -1;
                if (i < 0)
                    select(back ? list[list.length - 1] : list[0], sink);
                else
                    select(list[(i + (back ? -1 : 1) + list.length) % list.length], sink);
                return true;
            }
        case Qt.Key_Return:
        case Qt.Key_Enter:
        case Qt.Key_Space:
            if (!cur)
                return false;
            cur.activated();
            return true;
        case Qt.Key_Delete:
            if (!cur || !cur.deletable)
                return false;
            cur.deleted();
            return true;
        }
        return false;
    }
}
