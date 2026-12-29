/* built devices stay here for the whole visit, so one seen once opens again at once.
   They are made in the background (forge.js), one at a time and the one asked for first; where a browser has no background workers, here, in short slices.
   Every surface and every lettering is made once and shared by all devices */
import { T, LITE, Kit, mat, body, sheet, everywhere, release, CLEAR } from './kit.js';
import { pack, far } from './pack.js';
const S = new Map(), phone = matchMedia('(max-width:900px)').matches, mem = navigator.deviceMemory || (phone ? 4 : 8), BUDGET = mem < 4 ? 1.2e6 : phone ? (mem < 6 ? 1.8e6 : 2.6e6) : 3.6e6;
/* a breath between two slices: a touch or a frame that is waiting goes first */
const mc = new MessageChannel(), Q = []; mc.port1.onmessage = () => Q.shift()?.(); const breath = () => new Promise(r => { Q.push(r); mc.port2.postMessage(0); });
const slices = ms => { let t = performance.now(); return async () => { if (performance.now() - t > ms) { await breath(); t = performance.now(); } }; };

/* ---------- the workshop ---------- */
let forge = null, broken = false, seq = 0, now = null; const line = [];      /* line: what is waiting, the urgent first */
function start() {
  if (forge || broken) return forge;
  try { forge = new Worker(new URL('./forge.js', import.meta.url), { type: 'module' }); } catch { broken = true; return null; }
  forge.onmessage = e => { const j = now; if (!j || e.data.n !== j.n) return; clearTimeout(j.t); now = null; e.data.error ? (console.warn('CompLab forge', j.id, e.data.error), j.no(new Error(e.data.error))) : j.ok(e.data.r); next(); };
  forge.onerror = e => { e.preventDefault?.(); fail('worker ' + (e.message || '')); }; return forge;
}
function fail(why) { console.warn('CompLab forge', why); broken = true; try { forge?.terminate(); } catch { /* gone */ } forge = null; const L = now ? [now, ...line] : [...line]; now = null; line.length = 0; L.forEach(j => { clearTimeout(j.t); j.no(new Error(why)); }); }
function next() { if (now || !line.length) return; const w = start(); if (!w) { fail('none'); return; } now = line.shift(); now.t = setTimeout(() => fail('silent'), 20000); w.postMessage({ n: now.n, slug: now.slug, id: now.dev, lite: LITE }); }
const ask = (slug, dev, id, urgent) => { if (broken) return Promise.reject(new Error('none')); const j = { n: ++seq, slug, dev, id }; j.p = new Promise((ok, no) => { j.ok = ok; j.no = no; }); urgent ? line.unshift(j) : line.push(j); next(); return j.p; };

/* the lettering alone: the same recipes with every solid left out */
class Ink extends Kit {} for (const k of ['put', 'box', 'cyl', 'ring', 'lathe', 'ball', 'torus', 'ex', 'tube', 'ribbon', 'pad']) Ink.prototype[k] = function () { return this; };
async function assemble(raw, base, job) {
  const cut = slices(6), pause = async () => { await cut(); if (!job.rush && job.still) await Promise.race([job.still(), job.hurry]); }, M = { batches: [], parts: new Map(), tris: 0, order: raw.parts.map(p => p.id), used: performance.now(), loaded: false }, by = new Map(), piece = [];
  for (const m of raw.mats) { by.set(m.m, everywhere(body(m))); M.tris += m.X.length / 3; if (!CLEAR.has(m.m)) { const b = new T.Mesh(by.get(m.m), mat(m.m, true)); b.frustumCulled = false; b.matrixAutoUpdate = false; M.batches.push(b); } }
  for (let i = 0; i < raw.parts.length; i++) {
    /* lettering is noted first and drawn after, one word at a time, with a breath whenever a few thousandths of a second have gone */
    const p = raw.parts[i], g = new T.Group(), k = new Ink(), pts = [p.pts]; k.wait = []; base.find(q => q.id === p.id).f(k); await pause(); for (const t of k.wait) { t.todo?.(); await pause(); }
    for (const [m, from, n, ...b] of p.runs) { const o = new T.Mesh(sheet(by.get(m), from, n, b), mat(m)); CLEAR.has(m) ? o.layers.enable(3) : o.layers.set(3); g.add(o); }
    for (const l of k.labels) { l.renderOrder = 1; l.layers.enable(3); l.geometry.computeBoundingBox(); pts.push(l.geometry.attributes.position.array); g.add(l); }
    g.updateMatrixWorld(true); g.traverse(o => { o.matrixAutoUpdate = false; }); const f = pts.length > 1 ? far(pts) : p.pts, P = []; for (let j = 0; j < f.length; j += 3) P.push(new T.Vector3(f[j], f[j + 1], f[j + 2])); g.userData = { pts: P, pid: i }; M.parts.set(p.id, g);
  }
  return M;
}
export const get = id => S.get(id);
export const has = id => S.get(id) instanceof Object && !S.get(id).then;
/* a device of a stage, ready to be shown. The same device is never made twice at the same time */
export function build(id, slug, dev, base, { urgent = false, still = null } = {}) {
  const m = S.get(id); if (m) { if (!m.then) { m.used = performance.now(); return Promise.resolve(m); } if (urgent) { m.job.rush = true; m.job.go(); const k = line.findIndex(j => j.id === id); if (k > 0) line.unshift(...line.splice(k, 1)); } return m; }
  const job = { rush: urgent, still }; job.hurry = new Promise(r => { job.go = r; });      /* asked for in earnest while it was being made at leisure: it stops waiting at once */
  const p = ask(slug, dev, id, urgent).catch(e => { if (e.message === 'calm') throw e; return pack(base, slices(urgent ? 24 : 6)); }).then(raw => assemble(raw, base, job)).then(M => { S.set(id, M); return M; }, e => { S.delete(id); throw e; }); p.job = job; S.set(id, p); return p;
}
/* nobody waits for these any more: what has not been started is taken off the line */
export const calm = keep => { for (const j of line.splice(0)) { if (j.id === keep) { line.push(j); continue; } S.delete(j.id); j.no(new Error('calm')); } };
const free = m => { m.parts.forEach(g => { g.removeFromParent(); release(g); }); m.batches.forEach(b => { b.removeFromParent(); b.geometry.dispose(); }); };
const done = () => [...S].filter(([, m]) => !m.then);
/* the oldest devices go first when there are too many triangles for the phone; those in keep stay */
export function trim(keep) { const L = done(); let n = L.reduce((s, [, m]) => s + m.tris, 0); for (const [id, m] of L.sort((a, b) => a[1].used - b[1].used)) { if (n <= BUDGET) break; if (keep.includes(id)) continue; free(m); S.delete(id); n -= m.tris; } }
/* the graphics were lost: what is left in the page can no longer be drawn, so everything is made again when it is wanted */
export const flush = () => { for (const [id, m] of done()) { free(m); S.delete(id); } };
/* the page is out of sight: only the few devices used last stay */
export const lean = keep => { done().sort((a, b) => b[1].used - a[1].used).slice(keep).forEach(([id, m]) => { if (m.batches.some(b => b.parent)) return; free(m); S.delete(id); }); };
export const room = () => done().reduce((s, [, m]) => s + m.tris, 0) < BUDGET * .8;
