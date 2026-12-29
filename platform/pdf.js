/* PDF engine: PDF.js over books stored in short files of 8 or 12 pages.
   A page is readable at once from its picture (pictures.js); this draws the page itself, from the PDF, over it.
   Nothing here may wait for ever: every step has a deadline, and a background worker that stays silent is replaced by drawing on the page's own thread. */
let libP = null, inline = false;      /* inline: no worker, decided once per visit */
const lib = () => libP ||= import('../vendor/pdf.min.js').then(m => { m.GlobalWorkerOptions.workerSrc = new URL('../vendor/pdf.worker.min.js', import.meta.url).href; return m; }).catch(e => { libP = null; throw e; });
let fontsP = null;
class StdFonts { async fetch({ filename }) { const f = (await (fontsP ||= import('../vendor/std-fonts.js').catch(e => { fontsP = null; throw e; }))).default[filename]; if (!f) throw new Error('no font ' + filename); return Uint8Array.from(atob(f), c => c.charCodeAt(0)); } }
class Late extends Error { constructor(w) { super('no answer: ' + w); this.name = 'Late'; } }
const within = (p, ms, what) => new Promise((ok, no) => { const t = setTimeout(() => no(new Late(what)), ms); p.then(v => { clearTimeout(t); ok(v); }, e => { clearTimeout(t); no(e); }); });

export const warm = () => lib().then(() => fetch(new URL('../vendor/pdf.worker.min.js', import.meta.url))).catch(() => {});
export function openBook(b) {
  const parts = new Map(); let closed = false, worker = null; const size = b.chunk, KEEP = 4;
  function part(k) {
    let e = parts.get(k); if (e) { parts.delete(k); parts.set(k, e); return e.doc; }
    e = { task: null, settled: false, ctl: new AbortController() };
    e.doc = (async () => {
      const [m, data] = await Promise.all([lib(), fetch(`books/${b.id}/${String(k + 1).padStart(2, '0')}.pdf`, { signal: e.ctl.signal }).then(r => { if (!r.ok) throw new Error('pdf ' + r.status); return r.arrayBuffer(); })]);
      if (inline) await import('../vendor/pdf.worker.min.js');       /* leaves its handler on globalThis, which PDF.js then uses directly */
      if (closed) throw new Error('closed');
      worker ||= new m.PDFWorker();
      /* pictures are decoded by PDF.js itself: the browser's own image decoder can stall inside a worker */
      e.task = m.getDocument({ data, worker, isEvalSupported: false, useSystemFonts: false, isImageDecoderSupported: false, isOffscreenCanvasSupported: false, enableHWA: false, standardFontDataUrl: 'std/', StandardFontDataFactory: StdFonts, verbosity: 0 });
      return within(e.task.promise, 12000, 'document');
    })();
    e.doc.then(() => { e.settled = true; trim(); }, () => { if (parts.get(k) === e) parts.delete(k); });
    parts.set(k, e); return e.doc;
  }
  /* files still on their way for pages nobody looks at any more are let go */
  const only = (a, z) => { for (const [k, e] of [...parts]) if (!e.settled && (k < Math.floor((a - 1) / size) || k > Math.floor((z - 1) / size))) { parts.delete(k); e.ctl.abort(); drop(e); } };
  /* only finished files make room, never one that a page is still waiting for */
  const trim = () => { for (const [k, o] of [...parts]) { if (parts.size <= KEEP) break; if (o.settled) { parts.delete(k); drop(o); } } };
  const drop = o => { o.doc.then(() => o.task.destroy()).catch(() => {}); };
  function toInline() { inline = true; parts.forEach(drop); parts.clear(); try { worker?.destroy(); } catch { /* already gone */ } worker = null; }
  return {
    only,
    /* draws off-screen and hands back a finished canvas */
    draw(page, cssW, dpr) {
      let task = null, off = false;
      const once = async () => {
        const doc = await part(Math.floor((page - 1) / size)); if (off) return null;
        const pg = await within(doc.getPage((page - 1) % size + 1), 10000, 'page'); if (off) return null;
        const vp = pg.getViewport({ scale: cssW / pg.getViewport({ scale: 1 }).width }), c = document.createElement('canvas');
        c.width = Math.round(vp.width * dpr); c.height = Math.round(vp.height * dpr); const g = c.getContext('2d', { alpha: false }); if (!g) throw new Error('no canvas');
        task = pg.render({ canvasContext: g, viewport: vp, transform: dpr === 1 ? null : [dpr, 0, 0, dpr, 0, 0] });
        try { await within(task.promise, 20000, 'drawing'); } catch (e) { task.cancel(); throw e; } pg.cleanup(); return off ? null : c;
      };
      const was = inline, done = once().catch(e => { if (off || closed) return null; if (!was) { if (!inline && (e.name === 'Late' || /worker|clone|transport/i.test(e.message || ''))) toInline(); if (inline) return once(); } throw e; });
      return { done, cancel() { off = true; try { task?.cancel(); } catch { /* finished */ } } };
    },
    /* the page's text and where it stands, in shares of the page */
    async words(page) {
      const doc = await part(Math.floor((page - 1) / size)), pg = await doc.getPage((page - 1) % size + 1), v = pg.getViewport({ scale: 1 }), t = await within(pg.getTextContent(), 8000, 'text');
      return t.items.filter(i => i.str && i.str.trim()).map(i => { const [a, b, c, d, x, y] = i.transform, h = Math.hypot(c, d) || Math.abs(d), [X, Y] = v.convertToViewportPoint(x, y); return { s: i.str, rtl: i.dir === 'rtl', x: X / v.width * 100, y: (Y - h * .86) / v.height * 100, w: i.width / v.width * 100, h: h * 1.12 / v.height * 100, up: Math.abs(b) < .01 * Math.abs(a || 1) }; }).filter(i => i.up);
    },
    close() { closed = true; parts.forEach(drop); parts.clear(); setTimeout(() => worker?.destroy(), 300); }
  };
}
