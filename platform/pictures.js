/* every page of the PDF as a picture of its own, for the moment before the PDF itself is drawn. Eight of them stand one after another in a file (each begins with its own length),
   and are taken apart here, so the phone only ever unpacks the page it shows. all.webp holds a tiny picture of every page of the book: it is there first, so no sheet is ever empty */
export const PER = 8, COLS = 16;
const open = new Map();   /* the two books read last keep their pictures, so coming back shows the page at once */
export function pictures(b) { let p = open.get(b.id); if (p) open.delete(b.id); else p = files(b); open.set(b.id, p); while (open.size > 2) { const k = open.keys().next().value; open.get(k).close(); open.delete(k); } return p; }
const timed = async (url, ms, c) => { const t = setTimeout(() => c.abort(), ms); try { const r = await fetch(url, { signal: c.signal }); if (!r.ok) throw new Error('picture ' + r.status); return await r.arrayBuffer(); } finally { clearTimeout(t); } };
function split(buf) { const v = new DataView(buf), out = []; for (let o = 0; o + 12 <= buf.byteLength && v.getUint32(o) === 0x52494646;) { const n = v.getUint32(o + 4, true) + 8; out.push(URL.createObjectURL(new Blob([new Uint8Array(buf, o, Math.min(n, buf.byteLength - o))], { type: 'image/webp' }))); o += n + (n & 1); } return out; }
function files(b) {
  const loads = new Map(), busy = new Map(); let tiny = null;
  const drop = s => { const l = loads.get(s); loads.delete(s); l?.then(L => L.forEach(u => URL.revokeObjectURL(u)), () => {}); };
  function load(s) {
    let l = loads.get(s); if (l) { loads.delete(s); loads.set(s, l); return l; }
    const url = `pg/${b.id}/${String(s + 1).padStart(2, '0')}.webp`; const c = new AbortController(); busy.set(s, c); l = timed(url, 60000, c).catch(e => { if (c.signal.aborted) throw e; return timed(url, 60000, c); }).then(split); l.then(() => busy.delete(s), () => { if (busy.get(s) === c) busy.delete(s); });
    loads.set(s, l); l.catch(() => { if (loads.get(s) === l) loads.delete(s); }); while (loads.size > 10) drop(loads.keys().next().value); return l;
  }
  return {
    prefetch(p) { if (p >= 1 && p <= b.pages) load(Math.floor((p - 1) / PER)).catch(() => {}); },
    /* pages a to z are wanted now: what is still on its way for others gives them the line */
    only(a, z) { for (const [s, c] of [...busy]) if (s < Math.floor((a - 1) / PER) || s > Math.floor((z - 1) / PER)) { busy.delete(s); loads.delete(s); c.abort(); } },
    /* the address of the sheet of tiny pictures, once it has arrived */
    tiny: () => tiny ||= new Promise((ok, no) => { const i = new Image(), u = `pg/${b.id}/all.webp`; i.onload = () => ok(u); i.onerror = () => { tiny = null; no(new Error('previews')); }; i.src = u; }),
    async page(p) {
      const L = await load(Math.floor((p - 1) / PER)), u = L[(p - 1) % PER]; if (!u) throw new Error('page ' + p); const i = new Image(); i.draggable = false; i.alt = `صفحة ${p} من كتاب ${b.title}`;
      await new Promise((ok, no) => { i.onload = ok; i.onerror = () => no(new Error('decode')); i.src = u; }); return i;
    },
    close() { [...loads.keys()].forEach(drop); }
  };
}
