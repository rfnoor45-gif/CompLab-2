/* search over the page text of the books. The text files load once, on the first search that needs them */
import { cat, num } from './ui.js';
const MAP = { 'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ى': 'ي', 'ئ': 'ي', 'ی': 'ي', 'ة': 'ه', 'ھ': 'ه', 'ہ': 'ه', 'ە': 'ه', 'ؤ': 'و', 'ک': 'ك', '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4', '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9' };
/* one character in, one character out, so positions in the folded text are positions in the original */
export const fold = s => { let o = ''; for (let i = 0; i < s.length; i++) { const c = s[i]; if (MAP[c]) { o += MAP[c]; continue; } const l = c.toLowerCase(); o += l.length === 1 ? l : c; } return o; };
export const terms = q => fold(q.normalize('NFKC').replace(/[\u064b-\u065f\u0670\u0640\u200b-\u200f\u202a-\u202e]/g, '')).split(/[^\p{L}\p{N}+/#.-]+/u).filter(t => /[\p{L}\p{N}]/u.test(t)).map(t => /^ال/.test(t) && t.length > 4 ? t.slice(2) : t).slice(0, 8);
const cache = {};
const loadText = id => cache[id] ||= fetch(`data/text/${id}.json`).then(r => { if (!r.ok) throw new Error('text ' + r.status); return r.json(); }).then(raw => ({ raw, low: raw.map(fold) })).catch(e => { delete cache[id]; throw e; });

export const bookText = async id => (await loadText(id)).raw;

export function searchTopics(q, ids) {
  const T = terms(q); if (!T.length) return [];
  const out = [];
  for (const b of cat.books) if (!ids || ids.includes(b.id)) for (const c of b.chapters) {
    if (T.every(t => fold(c.t).includes(t))) out.push({ b, page: c.p, title: c.t, kind: `الفصل ${c.n}`, w: 0 });
    for (const i of c.items) if (i.k !== 'q' && T.every(t => fold(i.t).includes(t))) out.push({ b, page: i.p, title: i.t, kind: i.k === 'x' ? `تمرين ${num(i.n)}` : i.n ? `الموضوع ${num(i.n)}` : 'موضوع', w: 1 });
  }
  return out;
}
export async function searchBook(id, q) {
  const T = terms(q); if (!T.length) return [];
  const { raw, low } = await loadText(id), whole = T.join(' '), hits = [];
  low.forEach((s, k) => {
    let score = 0, first = -1;
    for (const t of T) { let i = s.indexOf(t); if (i < 0) return; if (first < 0 || t.length > 3) first = first < 0 ? i : first; for (let n = 0; i >= 0 && n < 6; n++) { score++; i = s.indexOf(t, i + t.length); } }
    const p = s.indexOf(whole); if (p >= 0) { score += 12; first = p; }
    hits.push({ page: k + 1, score, snip: snippet(raw[k], s, first, T) });
  });
  return hits;
}
const E = s => s.replace(/[&<>]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]));
function snippet(raw, low, at, T) {
  let a = Math.max(0, at - 50), z = Math.min(raw.length, at + 110);
  if (a) a = raw.indexOf(' ', a) + 1 || a; if (z < raw.length) z = raw.lastIndexOf(' ', z);
  if (a > at) a = at; if (z <= at) z = Math.min(raw.length, at + 60);
  const marks = []; for (const t of T) for (let i = low.indexOf(t, a); i >= 0 && i + t.length <= z; i = low.indexOf(t, i + t.length)) marks.push([i, i + t.length]);
  marks.sort((x, y) => x[0] - y[0]);
  let o = '', p = a; for (const [s, e] of marks) if (s >= p) { o += E(raw.slice(p, s)) + '<mark>' + E(raw.slice(s, e)) + '</mark>'; p = e; }
  return (a ? '… ' : '') + o + E(raw.slice(p, z)) + (z < raw.length ? ' …' : '');
}
