/* where the words looked for stand on a page */
import { fold, terms } from './search.js';
const bare = s => { let o = '', at = []; const t = [...s]; t.forEach((c, i) => { const n = c.normalize('NFKC').replace(/[\u064b-\u065f\u0670\u0640\u200b-\u200f\u202a-\u202e]/g, ''); for (const k of fold(n)) { o += k; at.push(i); } }); return { o, at, n: t.length || 1 }; };
export function marks(items, q) {
  const T = terms(q).filter(t => t.length > 1), out = [];
  for (const i of items) { const { o, at, n } = bare(i.s); for (const t of T) for (let k = o.indexOf(t); k >= 0; k = o.indexOf(t, k + t.length)) { const a = at[k] / n, z = (at[k + t.length - 1] + 1) / n, w = (z - a) * i.w; out.push([i.x + (i.rtl ? 1 - z : a) * i.w - .25, i.y, w + .5, i.h]); } }
  return out;
}
