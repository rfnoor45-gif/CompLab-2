/* a whole device as a few long lists: all the pieces of one surface follow each other, whichever part they belong to, and every corner carries its part's number.
   So the graphics draw a device of thirty parts with a few orders instead of hundreds, and still move each part on its own.
   Pure arithmetic, no page needed: it runs in the background (forge.js), or here where that is not possible */
import { Kit, fuse } from './kit.js';
/* the kit without lettering: that needs the page's own fonts and is added there */
class Solid extends Kit { text() { return this; } }
/* a shape's outermost points in 26 directions: enough to know exactly how much of the screen it takes from any side */
const D13 = [1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 0, 1, -1, 0, 1, 0, 1, 1, 0, -1, 0, 1, 1, 0, 1, -1, 1, 1, 1, 1, 1, -1, 1, -1, 1, 1, -1, -1];
export function far(lists) {
  const hi = new Float64Array(13).fill(-1e9), lo = new Float64Array(13).fill(1e9), H = Array(26).fill(null);
  for (const p of lists) for (let i = 0; i < p.length; i += 3) { const x = p[i], y = p[i + 1], z = p[i + 2]; for (let k = 0, o = 0; k < 13; k++, o += 3) { const d = x * D13[o] + y * D13[o + 1] + z * D13[o + 2]; if (d > hi[k]) { hi[k] = d; const h = H[k] ||= [0, 0, 0]; h[0] = x; h[1] = y; h[2] = z; } if (d < lo[k]) { lo[k] = d; const h = H[13 + k] ||= [0, 0, 0]; h[0] = x; h[1] = y; h[2] = z; } } }
  return [...new Set(H.filter(Boolean).map(String))].flatMap(s => s.split(',').map(Number));
}
export async function pack(base, pause) {
  const M = new Map(), parts = [];
  for (let i = 0; i < base.length; i++) {
    if (pause) { const go = await pause(); if (go === false) return null; } const k = new Solid(), runs = [], all = []; base[i].f(k);
    for (const [m, list] of k.bins) {
      let s = M.get(m); if (!s) M.set(m, s = { L: [], pid: [], x: 0 }); const from = s.x; let a = 1e9, b = 1e9, c = 1e9, d = -1e9, e = -1e9, f = -1e9;
      for (const q of list) { s.L.push(q); s.pid.push(i); s.x += q.ix.length; all.push(q.P); const p = q.P; for (let j = 0; j < p.length; j += 3) { const x = p[j], y = p[j + 1], z = p[j + 2]; if (x < a) a = x; if (x > d) d = x; if (y < b) b = y; if (y > e) e = y; if (z < c) c = z; if (z > f) f = z; } }
      if (s.x > from) runs.push([m, from, s.x - from, a, b, c, d, e, f]);
    }
    parts.push({ id: base[i].id, runs, pts: far(all) });
  }
  const mats = []; for (const [m, s] of M) if (s.x) mats.push({ m, ...fuse(s.L, s.pid) }); return { mats, parts };
}
