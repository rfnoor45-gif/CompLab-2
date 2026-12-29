/* shared pieces: catalogue access, icons, and the few building blocks every area uses */
export const el = html => { const t = document.createElement('template'); t.innerHTML = html.trim(); return t.content.firstElementChild; };
export const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const svg = (d, w = 2.2) => `<svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${d}</svg>`;
/* ---------- quiet moments ----------
   work nobody is waiting for (making models ahead, starting the 3D engine) keeps out of the way of a finger, a scroll or a change of page.
   stir(): something moves now, and for so many milliseconds more. quiet(): resolves once nothing has moved for a moment */
let still = 0, down = 0; export const stir = (ms = 0) => { still = Math.max(still, performance.now() + ms); };
for (const n of ['pointerdown', 'pointermove', 'touchmove', 'wheel', 'scroll', 'keydown']) addEventListener(n, e => { if (n === 'pointermove' && e.pointerType === 'mouse' && !e.buttons) return; if (n === 'pointerdown') down = performance.now(); stir(); }, { capture: true, passive: true });
for (const n of ['pointerup', 'pointercancel']) addEventListener(n, () => { down = 0; stir(); }, { capture: true, passive: true });
const nap = ms => new Promise(r => setTimeout(r, ms)), idle = () => new Promise(r => self.requestIdleCallback ? requestIdleCallback(r, { timeout: 400 }) : setTimeout(r, 1));
export async function quiet(rest = 320) { for (;;) { const t = performance.now(), left = still + rest - t; if (left <= 0 && (!down || t - down > 4000)) { await idle(); if (still + rest - performance.now() <= 0) return; } else await nap(Math.max(40, Math.min(left, 600))); } }

export const ICON = {
  chip: svg('<rect x="6" y="6" width="12" height="12" rx="2.5"/><rect x="10" y="10" width="4" height="4" rx=".8" fill="currentColor"/><path d="M9.5 6V2.5M14.5 6V2.5M9.5 21.5V18M14.5 21.5V18M6 9.5H2.5M6 14.5H2.5M21.5 9.5H18M21.5 14.5H18"/>', 2),
  book: svg('<path d="M12 6.5C10 5 7 4.6 3.5 5v13.5c3.5-.4 6.5 0 8.5 1.5 2-1.500 5-1.900 8.500-1.500V5C17 4.600 14 5 12 6.500zM12 6.500V20"/>', 2), go: svg('<path d="M20 12H4M10.5 5.5L4 12l6.5 6.5"/>', 2.6), left: svg('<path d="M15 5l-7 7 7 7"/>', 3.2), right: svg('<path d="M9 5l7 7-7 7"/>', 3.2),
  up: svg('<path d="M5 15l7-7 7 7"/>', 3), down: svg('<path d="M5 9l7 7 7-7"/>', 3), search: svg('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>', 2.6),
  list: svg('<path d="M20 6H9M20 12H9M20 18H9M4.5 6h.01M4.5 12h.01M4.5 18h.01"/>', 2.6), plus: svg('<path d="M12 5v14M5 12h14"/>', 2.8), minus: svg('<path d="M5 12h14"/>', 2.8),
  close: svg('<path d="M6 6l12 12M18 6L6 18"/>', 2.8), fit: svg('<path d="M4 12h16M8 8l-4 4 4 4M16 8l4 4-4 4"/>', 2.4), home: svg('<path d="M4 12h16M13.5 5.5L20 12l-6.5 6.5"/>', 2.6)
};
export const hex = inner => `<span class="hex"><svg class="hx"><use href="#hexS"/></svg>${inner}</span>`;

/* ---------- catalogue: stage > book > chapter > topic > page ---------- */
export let cat = null; const byId = {};
let loading = null;
export function loadCatalog() {
  return loading ||= fetch('data/catalog.json').then(r => { if (!r.ok) throw new Error('catalog ' + r.status); return r.json(); }).then(c => {
    c.books.forEach(b => {
      byId[b.id] = b; b.stageName = c.stages[b.stage - 1];
      b.chapters.forEach((ch, i) => { ch.n = i + 1; ch.book = b; ch.items = ch.items.map(([k, n, t, p]) => ({ k, n, t, p, ch })); });
    });
    return cat = c;
  }).catch(e => { loading = null; throw e; });
}
export const book = id => byId[id];
export const chapterAt = (b, page) => { let c = null; for (const x of b.chapters) if (x.p <= page) c = x; return c; };
export const topicAt = (b, page) => { const c = chapterAt(b, page); let t = null; if (c) for (const x of c.items) if (x.p <= page) t = x; return t; };
/* numbers such as 3-2 keep their order inside Arabic text */
export const num = n => `\u2066${n}\u2069`;
export const itemLabel = i => i.k === 'x' ? `تمرين ${num(i.n)}: ${i.t}` : i.t;
/* where a page comes from, always in the same order: book, stage, chapter, page */
export const source = (b, page) => { const c = chapterAt(b, page); return [b.title, b.stageName, c ? `الفصل ${c.n}: ${c.t}` : 'مقدمة الكتاب', `صفحة ${page}`]; };
export const plural = (n, one, two, few, many) => n === 1 ? one : n === 2 ? two : `${n} ${n % 100 >= 3 && n % 100 <= 10 ? few : many}`;
export const pagesText = n => plural(n, 'صفحة واحدة', 'صفحتان', 'صفحات', 'صفحة');
export const chaptersText = n => plural(n, 'فصل واحد', 'فصلان', 'فصول', 'فصلًا');

/* last page read, per book. A convenience for this browser only */
const KEY = 'complab-read';
const readAll = () => { try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch { return {}; } };
export const lastPage = id => { const p = readAll()[id]; return Number.isInteger(p) && p > 1 && book(id) && p <= book(id).pages ? p : 0; };
export const savePage = (id, p) => { try { localStorage.setItem(KEY, JSON.stringify({ ...readAll(), [id]: p })); } catch { /* private mode */ } };

/* ---------- giant words ---------- */
const ruler = document.createElement('canvas').getContext('2d');
export const emWidth = w => { ruler.font = "900 100px SG, sans-serif"; return ruler.measureText(w).width / 100 - .05 * w.length + .09; };

/* ---------- book jacket: the landing stage folded onto a cover ---------- */
export function jacket(b, cls = '') {
  const [wall, hor, floor, deep, glow, rim] = b.pal.bg;
  return `<span class="jk jk-${b.img} ${cls}" style="--wall:${wall};--hor:${hor};--floor:${floor};--deep:${deep};--glow:${glow};--rim:${rim};--em:${emWidth(b.word).toFixed(3)}" aria-hidden="true"><span class="jkB"><span class="jkP"></span><span class="jkS"></span><span class="jkF"><b class="jkW" dir="ltr">${b.word}</b><img src="img/m-${b.img}.webp" alt="" draggable="false" decoding="async"><span class="jkE">${b.stageName}</span><span class="jkT">${esc(b.title)}</span></span></span><span class="jkD"></span></span>`;
}
/* whose work this is: at the foot of the library, and nowhere else */
export const RIGHTS = `<footer class="rights"><p><bdi dir="ltr">© 2026 CompLab</bdi> — جميع الحقوق محفوظة.</p><p>تصميم وتطوير: <b>محمد عذال</b></p></footer>`;
/* one back button for every inner page: it goes to the page before this one */
export const back = () => `<button class="bk1" type="button" data-back>${ICON.right}<span>رجوع</span></button>`;
export const cta = (href, text, extra = '') => `<a class="cta ${extra}" href="${href}"><span>${text}</span>${ICON.go}</a>`;
