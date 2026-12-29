/* shell and router. The landing stays mounted underneath; this fills #lab and lends it the landing's own backdrop.
   A page once opened is kept as it was left and only hidden, so going back to it costs nothing. */
import { el, loadCatalog, stir, quiet } from './ui.js';
import { chooser, stagePage, stageHome, stageBySlug, STAGES, photos } from './stages.js';
import * as pages from './pages.js';

const root = document.getElementById('labRoot'), landing = window.CompLab, KEEP = 8;
const css = new Promise(r => { const l = document.createElement('link'); l.rel = 'stylesheet'; l.href = 'platform/app.css'; l.onload = l.onerror = r; document.head.append(l); });
const reader = () => import('./reader.js'), ready = () => Promise.all([css, loadCatalog(), document.fonts.ready]);
const kept = new Map();                       /* address of a page -> the page */
let cur = null, now = null, seq = 0, z = 1;   /* the page on screen, its address */

/* #stages · #stages-first (its two sections) · #stages-first-lab · #stages-first-<subject>[-<device>] · #stages-first-books · #book-<id>[-chapter] · #read-<id>[-page] */
const GONE = /^(lab|library|explore|parts|sims|curriculum|run)(-|$)/;      /* sections that no longer exist: old links lead to the stages */
export function parse(hash) {
  const h = hash.replace(/^#/, ''), g = h.match(/^stages(?:-([a-z]+)(?:-([a-z]+(?:-[a-z]+)?))?)?$/), m = h.match(/^(book|read)-(s\d-[a-z]+)(?:-(\d+))?$/);
  if (g) return !stageBySlug(g[1]) ? { page: 'stages' } : { page: !g[2] ? 'stagehome' : g[2] === 'books' ? 'stagebooks' : 'stage', slug: g[1], sub: g[2] === 'lab' ? '' : g[2] };
  if (m) return { page: m[1], id: m[2], n: +m[3] || 0 };
  return GONE.test(h) ? { page: 'stages' } : null;
}
/* the page above, for a visit that began in the middle: there is nothing earlier to go back to */
function above(h) {
  const r = parse(h || ''); if (!r || r.page === 'stages') return ''; if (r.page === 'stagehome') return 'stages'; if (r.slug) return 'stages-' + r.slug;
  return `stages-${STAGES[+r.id[1] - 1].slug}-books`;
}

/* ---------- where the visitor has been ----------
   real history entries, each numbered, so the page's own back button and the phone's do the same thing.
   Where the browser refuses them, a list in memory does the work. */
let at = history.state?.cl || 0, soft = false, wait = 0; const trail = [];
const write = (how, h, n) => { try { history[how]({ cl: n }, '', '#' + h); } catch { soft = true; } };
const ctx = {
  /* a new page */
  go(h) { h = String(h).replace(/^#/, ''); if (h === now) return; if (GONE.test(h)) h = 'stages'; trail.push(now || ''); backward = false; write('pushState', h, ++at); show(h); },
  /* the same page showing something else: no step of its own */
  swap(h) { h = String(h).replace(/^#/, ''); if (h === now) return; write('replaceState', h, at); show(h); },
  replace(h) { now = h; write('replaceState', h, at); },
  back() {
    if (wait) return; const step = () => { wait = 0; backward = true; at = Math.max(0, at - 1); const h = trail.length ? trail.pop() : above(now); write('replaceState', h, at); show(h); };
    if (soft || at < 1) return step(); wait = setTimeout(step, 700); history.back();
  }
};
/* out of sight: the models nobody is looking at give their memory back */
document.addEventListener('visibilitychange', () => { if (document.hidden && [...kept.keys()].some(k => /^lab-/.test(k))) setTimeout(() => document.hidden && import('./lab3d/store.js').then(s => s.lean(3)), 20000); });
addEventListener('popstate', e => { clearTimeout(wait); wait = 0; const n = e.state?.cl || 0; backward = n < at; if (n < at) trail.length = Math.max(0, trail.length - (at - n)); else if (n > at) trail.push(now || ''); at = n; show(location.hash); });

/* ---------- pages ----------
   one short movement for every change of page: the new page glides in from the side the reading goes to, the one before gives way a little; on the way back the other way round.
   Only opacity and transform, by whole steps of the screen's own dots, so letters never blur or tremble at the end of it. It runs apart from the page's own work,
   stays even while the page is still being filled, and can be turned round at any moment: a touch never waits for it */
const calm = matchMedia('(prefers-reduced-motion:reduce)'); let backward = false;
const GLIDE = 'cubic-bezier(.32,.72,0,1)', far = (n, d) => `translate3d(${(backward ? n : -n) * d}px,0,0)`;
function appear(p) { stir(380); p.move?.cancel(); p.host.classList.remove('out'); p.move = p.host.animate(calm.matches ? [{ opacity: 0 }, { opacity: 1 }] : [{ opacity: 0, transform: far(36, 1) }, { opacity: 1, offset: .55 }, { opacity: 1, transform: 'translate3d(0,0,0)' }], { duration: calm.matches ? 160 : 360, easing: GLIDE }); }
/* the page that goes: from wherever it stands at this moment */
function vanish(p) { const o = p.move && p.move.playState === 'running' ? getComputedStyle(p.host).opacity : 1; p.move?.cancel(); p.move = p.host.animate(calm.matches ? [{ opacity: o }, { opacity: 0 }] : [{ opacity: o, transform: 'translate3d(0,0,0)' }, { opacity: 0, transform: far(14, -1) }], { duration: 140, easing: 'ease-out', fill: 'forwards' }); }
/* the page before stays where it is until the lab that follows has its first picture, so nobody ever looks at an empty screen. A thin line shows that the press was heard */
let held = null, line = 0; const wait2 = q => { held = q; stir(1200); clearTimeout(line); line = setTimeout(() => root.classList.add('busy'), 140); }; const settled = () => { clearTimeout(line); root.classList.remove('busy'); const p = held; held = null; if (p && p !== cur) leave(p); };
async function relay(prev, p, first) {
  if (!held) wait2(prev); p.host.classList.add('hold');
  await Promise.race([first, new Promise(r => setTimeout(r, 1200))]); p.host.classList.remove('hold'); if (cur !== p) return; settled(); appear(p);
}
function leave(p) {
  if (!p) return; p.top = p.host.scrollTop; if (p.host.contains(document.activeElement)) document.activeElement.blur(); p.host.classList.add('out'); vanish(p); clearTimeout(p.t);
  if (p.v?.sleep || p.still) { p.v?.sleep?.(); p.t = setTimeout(() => { p.host.classList.add('off', 'back'); p.host.classList.remove('out'); p.move?.cancel(); p.move = null; }, 190); } else drop(p, 190);
}
function drop(p, ms = 0) { p.dead = true; kept.delete(p.key); clearTimeout(p.t); p.v?.dispose?.(); setTimeout(() => p.host.remove(), ms); }
function enter(p, move = true) {
  clearTimeout(p.t); p.host.classList.remove('out', 'off', 'hold'); p.move?.cancel(); p.host.style.zIndex = ++z; cur = p; if (p.tint) landing.tint(p.tint);
  p.host.scrollTop = p.top || 0; if (move) appear(p); kept.delete(p.key); kept.set(p.key, p); document.title = p.title;
}
export async function show(h) {
  h = h.replace(/^#/, ''); if (h === now) return;
  const r = parse('#' + h); if (!r) { close(); return; }
  if (r.page === 'stages' && h !== 'stages') { h = 'stages'; write('replaceState', h, at); if (h === now) return; }
  if (cur && r.page === 'read' && cur.v?.goto?.(r.id, r.n)) { now = h; return; }
  if (cur && r.page === 'stage' && cur.slug === r.slug && cur.v?.sub) { now = h; cur.v.sub(r.sub); return; }
  settled(); stir(420); now = h; const me = ++seq, lab = r.page === 'stage' && stageBySlug(r.slug).load, key = lab ? 'lab-' + r.slug : h;
  landing.sleep(); clearTimeout(closing); root.hidden = false; root.classList.add('on');
  const old = kept.get(key);
  /* its making has begun ahead of time but is not finished: it comes forward as soon as its first picture stands */
  if (old?.making && !old.dead) { const prev = cur; enter(old, false); old.host.classList.add('hold'); if (prev) wait2(prev); old.shown.then(() => { if (cur !== old || old.dead) return; if (!prev) { old.host.classList.remove('hold'); appear(old); } old.v?.sub?.(r.sub); }); if (prev) relay(prev, old, old.shown); return; }
  if (old && !old.dead) { const prev = cur; if (old === cur) { enter(old); old.v?.wake?.(r.sub); return; } const quick = !old.v?.wake || !prev; if (quick) leave(prev); enter(old, quick); const f = old.v?.wake?.(r.sub); if (!quick) relay(prev, old, f); return; }
  let mod = null;
  for (let turn = 0; ; turn++) try { const m = r.page === 'read' ? reader() : lab ? lab() : null; await ready(); mod = m && await m; break; }
  catch (e) { if (me !== seq) return; if (turn) { fail(h); console.warn(e); return; } await new Promise(k => setTimeout(k, 700)); }     /* one quiet second try */
  if (me !== seq) return;
  const prev = lab && cur ? cur : null; if (!prev) leave(cur);
  const p = { key, slug: r.slug, host: el(`<div class="host h-${r.page}"></div>`), still: r.page !== 'read' && !lab, top: 0 }, { host } = p; host.style.zIndex = ++z; cur = p; if (prev) { host.classList.add('hold'); wait2(prev); } root.append(host); if (!prev) appear(p); if (p.still || lab) kept.set(key, p);
  const c = own(p);
  const v = r.page === 'stages' ? chooser(host, c) : r.page === 'stagehome' ? stageHome(host, c, r.slug) : r.page === 'stagebooks' ? pages.stageBooks(host, c, r.slug, STAGES.findIndex(s => s.slug === r.slug) + 1) : r.page === 'stage' ? (lab ? await mod.mount(host, c, r.sub, r.slug) : stagePage(host, c, r.slug)) : r.page === 'read' ? mod.mount(host, c, r.id, r.n) : pages.bookPage(host, c, r.id, r.n);
  p.v = v || null; if (prev && cur === p) relay(prev, p, v?.first); if (p.dead) { p.v?.dispose?.(); return; } if (cur !== p) p.v?.sleep?.();
  const t = host.querySelector('h1')?.textContent; if (!p.named) p.title = t ? `${t} — CompLab` : 'CompLab — مختبر الحاسوب'; if (cur === p) document.title = p.title;
  for (const [, q] of kept) { if (kept.size <= KEEP) break; if (q !== cur && q.still) drop(q); }      /* the two labs always stay: they hold the student's work */
}
/* what a page may do to the shell: nothing, while it is not the one on screen */
const own = p => ({ ...ctx, tint: t => { p.tint = t; if (cur === p) landing.tint(t); }, replace: h => { if (cur === p) ctx.replace(h); },
  /* the lab changes its device without changing the page: the tab and the history then carry the name of the device on show */
  name: t => { p.named = true; p.title = `${t} — CompLab`; if (cur === p) document.title = p.title; } });
/* a stage's lab is built behind the page on screen, in a quiet moment, with its first model standing in it. Pressing its button then only brings it forward */
export async function ahead(slug) {
  const key = 'lab-' + slug, s = stageBySlug(slug); if (kept.has(key) || !s?.load || !cur || cur.slug !== slug) return; const mod = await s.load(); await quiet(500); if (kept.has(key) || !cur || cur.slug !== slug || cur.v?.sub) return;
  const p = { key, slug, host: el('<div class="host h-stage hold"></div>'), still: false, top: 0, title: 'CompLab — مختبر الحاسوب' }; p.host.style.zIndex = 0; root.prepend(p.host); kept.set(key, p);
  p.shown = mod.mount(p.host, own(p), '', slug).then(async v => { p.v = v; await v?.first; }).catch(e => { console.warn(e); drop(p); });
  /* its first picture is really drawn before it goes to sleep, so the graphics meet nothing new when it comes forward */
  p.making = p.shown.then(() => new Promise(r => setTimeout(r, 500))).then(() => { p.making = null; const t = p.host.querySelector('h1')?.textContent; if (t && !p.named) p.title = t + ' — CompLab'; if (p.dead) return; if (cur === p) { document.title = p.title; return; } p.v?.sleep?.(); p.host.classList.add('off', 'back'); p.host.classList.remove('hold'); });
  await p.making;
}
function fail(h) {
  leave(cur); const p = cur = { key: '!', host: el(`<div class="host"><div class="oops"><p>تعذر تحميل الصفحة. تحقق من الاتصال.</p><button class="cta" type="button"><span>تحميل الصفحة</span></button></div></div>`), title: document.title };
  p.host.style.zIndex = ++z; p.host.querySelector('button').onclick = () => { now = null; show(h); }; root.append(p.host);
}
let closing = 0;
function close() { settled(); seq++; now = ''; leave(cur); cur = null; root.classList.remove('on'); document.title = landing.title; landing.wake(); clearTimeout(closing); closing = setTimeout(() => { if (now === '') root.hidden = true; }, 260); }
root.addEventListener('click', e => {
  if (e.target.closest('[data-back]')) { ctx.back(); return; }
  const a = e.target.closest('a[href^="#"]'); if (!a || e.ctrlKey || e.metaKey || e.shiftKey || e.button) return;
  e.preventDefault(); a.dataset.swap === undefined ? ctx.go(a.getAttribute('href')) : ctx.swap(a.getAttribute('href'));
});
export const go = ctx.go;
/* called by the landing in a quiet moment: the first pages are in hand before the button is pressed */
export const prepare = () => ready().then(photos).catch(() => {});
