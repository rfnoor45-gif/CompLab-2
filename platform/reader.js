/* the reader: the book's own PDF, page under page, with zoom, contents and search. Only the pages on screen hold a drawing */
import { el, esc, ICON, back, book, chapterAt, topicAt, itemLabel, savePage, lastPage, plural } from './ui.js';
import { openBook, warm } from './pdf.js';
export { warm };
import { pictures, COLS } from './pictures.js';
import { searchBook, terms, bookText } from './search.js';
import { marks } from './marks.js';
const GAP = 20, PAD = 18, MIN = .5, MAX = 4;

/* the wanted page's picture starts on its way while the finger is still down */
export const ahead = (id, p) => { const b = book(id); const P = pictures(b); P.prefetch(p || lastPage(id) || 1); P.tiny().catch(() => {}); };

export function mount(root, ctx, id, start) {
  const b = book(id); if (!b) return ctx.swap('stages');
  ctx.tint(b.pal);
  const narrow = matchMedia('(max-width:900px)'), pdf = openBook(b);
  const v = el(`<div class="rd">
    <header class="rdT"><div class="rdH"><h1>${esc(b.title)}</h1><p></p></div>
      <button class="dsc" data-a="find" aria-label="ابحث في الكتاب" aria-expanded="false">${ICON.search}</button><button class="dsc" data-a="toc" aria-label="الفصول" aria-expanded="false">${ICON.list}</button>${back()}</header>
    <div class="rdM"><aside class="rdS" hidden><div class="rdSh"><h2></h2><button class="dsc xs" data-a="close" aria-label="إغلاق">${ICON.close}</button></div><div class="rdSb"></div></aside>
      <div class="rdV" tabindex="0" dir="ltr" aria-label="صفحات الكتاب"><div class="rdP"></div></div></div>
    <div class="rdB" role="toolbar" aria-label="أدوات القراءة"><button data-a="next" aria-label="الصفحة التالية">${ICON.down}</button><button data-a="prev" aria-label="الصفحة السابقة">${ICON.up}</button>
      <form class="rdG"><label class="sr" for="rdN">رقم الصفحة</label><input id="rdN" inputmode="numeric" autocomplete="off" maxlength="3"><span>من ${b.pages}</span></form><s></s>
      <button data-a="out" aria-label="تصغير">${ICON.minus}</button><button data-a="fit" class="pc" aria-label="ملاءمة الصفحة للشاشة"><svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5"/></svg><span>100%</span></button><button data-a="in" aria-label="تكبير">${ICON.plus}</button></div></div>`);
  root.append(v);
  const q = s => v.querySelector(s), view = q('.rdV'), strip = q('.rdP'), input = q('#rdN'), src = q('.rdH p'), side = q('.rdS'), pct = q('.pc span'), bFit = q('.pc');
  const ratio = p => b.odd[p] || b.ratio, pics = pictures(b);
  const boxes = Array.from({ length: b.pages }, (_, i) => { const d = document.createElement('div'); d.className = 'sh'; d.dataset.p = i + 1; if (b.odd[i + 1]) d.style.setProperty('--r', b.odd[i + 1]); return d; });
  strip.style.setProperty('--r', b.ratio); strip.append(...boxes);
  /* a small picture of every page stands on its sheet from the start */
  const rows = Math.ceil(b.pages / COLS); pics.tiny().then(u => { boxes.forEach((d, i) => { d.style.setProperty('--at', `${i % COLS / (COLS - 1) * 100}% ${rows > 1 ? Math.floor(i / COLS) / (rows - 1) * 100 : 0}%`); }); strip.style.setProperty('--all', `url("${new URL(u, document.baseURI).href}")`); strip.style.setProperty('--allS', `${COLS * 100}% ${rows * 100}%`); strip.classList.add('tiny'); }).catch(() => {});

  /* ---------- geometry: computed, never measured page by page ---------- */
  let zoom = 1, base = 0, pw = 0, tops = [], cur = Math.min(b.pages, Math.max(1, start || 1));
  const fitW = () => Math.max(220, Math.min(narrow.matches ? 1e4 : 860, view.clientWidth - (narrow.matches ? 16 : 56)));
  function measure() { base = fitW(); pw = Math.round(base * zoom); tops = []; let y = PAD; for (let p = 1; p <= b.pages; p++) { tops[p] = y; y += Math.round(pw * ratio(p)) + GAP; } tops[b.pages + 1] = y; strip.style.setProperty('--pw', pw + 'px'); pct.textContent = Math.round(zoom * 100) + '%'; const w = Math.abs(zoom - whole()) < .02 && Math.abs(zoom - 1) > .02, t = w ? 'ملاءمة عرض الصفحة' : 'ملاءمة الصفحة للشاشة'; if (bFit.getAttribute('aria-label') !== t) bFit.setAttribute('aria-label', t); bFit.setAttribute('aria-pressed', w); }
  /* the zoom at which one whole page stands in the free part of the screen, above the toolbar */
  const whole = () => Math.max(MIN, Math.min(1, (view.clientHeight - 8 - 84) / (base * ratio(cur)), (view.clientWidth - 12) / base));
  const at = y => { let a = 1, z = b.pages; while (a < z) { const m = (a + z + 1) >> 1; if (tops[m] <= y) a = m; else z = m - 1; } return a; };
  const jump = p => { p = Math.min(b.pages, Math.max(1, p)); view.scrollTop = tops[p] - (p === 1 ? PAD : 8); track(); };
  function setZoom(z, cx = view.clientWidth / 2, cy = view.clientHeight / 2) {
    z = Math.min(MAX, Math.max(MIN, z)); if (Math.abs(z - zoom) < .001) return;
    const y = view.scrollTop + cy, p = at(y), f = (y - tops[p]) / (pw * ratio(p)), x = (view.scrollLeft + cx - Math.max(0, (view.clientWidth - pw) / 2)) / pw;
    zoom = z; measure(); view.scrollTop = tops[p] + f * pw * ratio(p) - cy; view.scrollLeft = x * pw - cx + Math.max(0, (view.clientWidth - pw) / 2); later();
  }

  /* ---------- drawing ---------- */
  /* first the page's picture; then, as soon as the page stands still, the page itself is drawn from the PDF over it, as sharp as this screen is */
  const born = performance.now(), live = new Map(); let drawT = 0, idleT = 0, moved = -1e9, dead = false, pdfOff = 0;
  const later = () => { clearTimeout(drawT); drawT = setTimeout(paint, 90); };
  const wipe = box => { box.querySelectorAll('canvas').forEach(c => { c.width = c.height = 0; c.remove(); }); };
  function paint() {
    if (dead) return;
    const h = view.clientHeight, a = at(view.scrollTop), z = at(view.scrollTop + h), want = [];
    for (let p = a; p <= z; p++) want.push(p); if (z < b.pages) want.push(z + 1); if (a > 1) want.push(a - 1);
    const area = pw * pw * b.ratio, dpr = Math.min(Math.max(1.25, devicePixelRatio || 1), 3, Math.sqrt((narrow.matches ? 5e6 : 9e6) / area)), key = pw + '@' + dpr.toFixed(2);
    for (const [p, s] of live) if (p < a - 3 || p > z + 3) { s.job?.cancel(); wipe(boxes[p - 1]); boxes[p - 1].replaceChildren(); boxes[p - 1].className = 'sh'; live.delete(p); }
    pics.only(a - 1, z + 1); pdf.only(a, z); const still = performance.now() - moved > 420 && performance.now() - born > 700;
    for (const p of want) {
      const s = live.get(p) || { pic: 0, key: '', t: performance.now() }, box = boxes[p - 1]; live.set(p, s);
      if (!s.pic) { s.pic = 1; box.className = 'sh wait'; pics.page(p).then(i => { if (live.get(p) !== s || dead) return; s.pic = 2; box.className = 'sh ok'; box.querySelector('.shE')?.remove(); box.prepend(i); later(); }).catch(e => { if (live.get(p) !== s || dead) return; if (e.name === 'AbortError') { s.pic = 0; later(); return; } s.pic = 3; console.warn('CompLab picture', p, e); if (s.no) plain(p, s); else later(); }); }
      /* the picture first, then the PDF: when the page stands still, or when the picture is long in coming */
      if (p >= a && p <= z) { const slow = performance.now() - s.t > 5000; if (still && (s.pic > 1 || slow)) draw(p, s, key, dpr); else { clearTimeout(idleT); idleT = setTimeout(paint, s.pic > 1 ? 440 : 1200); } } else if (s.pic === 2 && s.key) { s.job?.cancel(); s.job = null; s.key = ''; wipe(box); }
    }
    if (want.every(p => live.get(p).pic > 1)) { pics.prefetch(z + 4); pics.prefetch(a - 3); }
  }
  function draw(p, s, key, dpr) {
    if (s.key === key || (pdfOff > 2 && s.pic !== 3)) return; const box = boxes[p - 1];
    s.job?.cancel(); s.key = key; s.no = false; const job = s.job = pdf.draw(p, pw, dpr); s.busy = true;
    job.done.then(c => { if (s.job === job) s.busy = false; if (!c || s.job !== job || dead) return; pdfOff = 0; c.setAttribute('role', 'img'); c.setAttribute('aria-label', `صفحة ${p}`); wipe(box); box.querySelector('.shE')?.remove(); box.querySelector('.shH') ? box.querySelector('.shH').before(c) : box.append(c); box.className = 'sh ok pdf'; light(p); })
      .catch(e => { if (dead || s.job !== job) return; s.busy = false; if (e.name === 'AbortError') { s.key = ''; later(); return; } pdfOff++; s.no = true; console.warn('CompLab page', p, e); if (s.pic === 3) plain(p, s); });
  }
  /* the words looked for, marked on the page itself where the PDF carries its text */
  let seek = '';
  function light(p) { const box = boxes[p - 1]; box.querySelector('.shH')?.remove(); if (!seek || !live.has(p)) return; const q = seek; pdf.words(p).then(w => { if (dead || q !== seek || !live.has(p)) return; const m = marks(w, q); if (!m.length) return; box.querySelector('.shH')?.remove(); const l = el('<div class="shH" aria-hidden="true"></div>'); l.innerHTML = m.map(([x, y, a, h]) => `<i style="left:${x}%;top:${y}%;width:${a}%;height:${h}%"></i>`).join(''); box.append(l); }).catch(() => {}); }
  const relight = t => { if (t === seek) return; seek = t; live.forEach((s, p) => light(p)); };
  /* neither picture nor PDF arrived: the page's text, and a way to try again. Never an empty sheet */
  async function plain(p, s) {
    const box = boxes[p - 1]; let t = ''; try { t = (await bookText(id))[p - 1] || ''; } catch { /* offline */ } if (dead || live.get(p) !== s) return;
    const x = el(`<div class="shE" dir="rtl"><p>${t ? `تعذر عرض صورة الصفحة ${p}، وهذا نصها المقروء آليًا.` : `تعذر تحميل الصفحة ${p}. تحقق من الاتصال.`}</p><button class="cta sm" type="button"><span>تحميل الصفحة</span></button>${t ? `<div class="shX">${esc(t)}</div>` : ''}</div>`);
    x.querySelector('button').onclick = () => { live.delete(p); wipe(box); box.replaceChildren(); box.className = 'sh'; pdfOff = 0; paint(); }; box.className = 'sh ok'; box.replaceChildren(x);
  }

  /* ---------- where we are ---------- */
  let hashT = 0;
  function track() {
    const p = view.scrollTop + view.clientHeight >= tops[b.pages + 1] - 4 ? (b.pages === cur ? cur : Math.max(at(view.scrollTop + view.clientHeight * .4), b.pages - (tops[b.pages] < view.scrollTop + view.clientHeight * .7 ? 0 : 1))) : at(view.scrollTop + view.clientHeight * .4);
    if (p !== cur || !src.textContent) { cur = p; label(); clearTimeout(hashT); hashT = setTimeout(() => { savePage(id, cur); ctx.replace(`read-${id}-${cur}`); }, 400); }
  }
  function label() {
    const c = chapterAt(b, cur), t = topicAt(b, cur);
    src.innerHTML = `${b.stageName} · ${c ? `الفصل ${c.n}: ${esc(c.t)}` : 'مقدمة الكتاب'} · صفحة ${cur}`; if (document.activeElement !== input) input.value = cur;
    if (panel === 'toc') { side.querySelectorAll('.now').forEach(x => x.classList.remove('now')); const it = t && t.ch === c ? side.querySelector(`[data-t="${c.n}-${c.items.indexOf(t)}"]`) : null; (it || (c && side.querySelector(`[data-c="${c.n}"]`)))?.classList.add('now'); }
  }

  /* ---------- side panel ---------- */
  let panel = '', lastQ = '', hits = [];
  function open(what) {
    panel = panel === what ? '' : what;
    v.querySelectorAll('.rdT [data-a]').forEach(x => x.setAttribute('aria-expanded', x.dataset.a === panel));
    side.hidden = !panel; const w = view.clientWidth; relayout(); if (!panel) return;
    q('.rdSh h2').textContent = panel === 'toc' ? 'الفصول' : 'البحث في الكتاب';
    const body = q('.rdSb');
    if (panel === 'toc') {
      const c0 = chapterAt(b, cur);
      body.innerHTML = b.chapters.map(c => `<details class="ch" ${c === c0 ? 'open' : ''}><summary data-c="${c.n}"><b>${c.n}</b><span>${esc(c.t)}</span><i>${c.p}</i></summary><ul>${c.items.map((i, k) => `<li class="k-${i.k}"><button data-p="${i.p}" data-t="${c.n}-${k}"><span>${esc(itemLabel(i))}</span><i>${i.p}</i></button></li>`).join('')}</ul></details>`).join('');
      label(); const n = body.querySelector('.now'); if (n) body.scrollTop += n.getBoundingClientRect().top - body.getBoundingClientRect().top - body.clientHeight / 2;
    } else {
      body.innerHTML = `<form class="rdF"><label class="sr" for="rdQ">كلمة البحث</label><input id="rdQ" type="search" maxlength="80" autocomplete="off" enterkeyhint="search" placeholder="كلمة أو مصطلح" value="${esc(lastQ)}"></form><div class="rdFr" aria-live="polite"></div>`;
      const i = body.querySelector('input'); let t = 0; i.addEventListener('input', () => { clearTimeout(t); t = setTimeout(() => find(i.value), 250); });
      body.querySelector('form').addEventListener('submit', e => { e.preventDefault(); clearTimeout(t); find(i.value); if (narrow.matches) i.blur(); }); i.focus({ preventScroll: true }); if (lastQ) find(lastQ); else body.querySelector('.rdFr').innerHTML = NOTE;
    }
  }
  const NOTE = '<p class="note">نص الصفحات مقروء آليًا، فقد تفوت البحثَ بعض الكلمات.</p>';
  async function find(text) {
    lastQ = text.trim(); if (!lastQ) relight(''); const me = lastQ, r = () => side.querySelector('.rdFr'); if (!r()) return;
    if (!terms(me).length || me.length < 2) { r().innerHTML = NOTE; return; }
    try { hits = await searchBook(id, me); } catch { if (r()) r().innerHTML = '<p class="note">تعذر تحميل نص الكتاب. تحقق من الاتصال.</p>'; return; }
    if (dead || me !== lastQ || !r()) return;
    r().innerHTML = hits.length ? `<p class="note">${plural(hits.length, 'صفحة واحدة', 'صفحتان', 'صفحات', 'صفحة')}</p><ul>${hits.map(h => `<li><button data-p="${h.page}"><span>${h.snip}</span><i>${h.page}</i></button></li>`).join('')}</ul>${NOTE}` : `<p class="note">لا توجد نتيجة لكلمة «${esc(me)}» في هذا الكتاب.</p>${NOTE}`;
  }
  side.addEventListener('click', e => { const x = e.target.closest('[data-p]'); if (!x) return; const hit = panel === 'find'; if (narrow.matches) open(''); jump(+x.dataset.p); relight(hit ? lastQ : ''); if (hit) light(+x.dataset.p); });

  /* ---------- controls ---------- */
  const STEPS = [.5, .67, .8, 1, 1.25, 1.5, 2, 2.5, 3, 4], act = {
    next: () => jump(cur + 1), prev: () => jump(cur - 1), fit: () => { const w = whole(), p = cur; setZoom(Math.abs(zoom - w) < .02 ? 1 : w); jump(p); }, in: () => setZoom(STEPS.find(s => s > zoom + .01) || MAX), out: () => setZoom([...STEPS].reverse().find(s => s < zoom - .01) || MIN),
    toc: () => open('toc'), find: () => open('find'), close: () => open('') };
  v.addEventListener('click', e => { const x = e.target.closest('[data-a]'); if (x) act[x.dataset.a](); });
  q('.rdG').addEventListener('submit', e => { e.preventDefault(); const s = input.value.trim().replace(/[٠-٩]/g, d => d.charCodeAt(0) - 1632).replace(/[۰-۹]/g, d => d.charCodeAt(0) - 1776), n = /^\d+$/.test(s) ? +s : 0; input.blur(); if (n >= 1 && n <= b.pages) jump(n); else input.value = cur; });
  input.addEventListener('focus', () => input.select()); input.addEventListener('blur', () => setTimeout(() => { if (document.activeElement !== input) input.value = cur; }, 0));
  /* a page being drawn sharply while the reader scrolls on would hold the scrolling up: it is let go at the first movement and drawn when the page stands still again */
  const rest = () => live.forEach(s => { if (!s.busy) return; s.busy = false; s.job?.cancel(); s.job = null; s.key = ''; });
  let raf = 0; view.addEventListener('scroll', () => { if (!raf) raf = requestAnimationFrame(() => { raf = 0; moved = performance.now(); rest(); track(); later(); }); }, { passive: true });
  view.addEventListener('wheel', e => { if (!e.ctrlKey && !e.metaKey) return; e.preventDefault(); const r = view.getBoundingClientRect(); setZoom(zoom * Math.exp(-Math.max(-60, Math.min(60, e.deltaY)) * .008), e.clientX - r.left, e.clientY - r.top); }, { passive: false });
  let pinch = null; const mid = t => { const r = view.getBoundingClientRect(); return { d: Math.hypot(t[0].clientX - t[1].clientX, t[0].clientY - t[1].clientY), x: (t[0].clientX + t[1].clientX) / 2 - r.left, y: (t[0].clientY + t[1].clientY) / 2 - r.top }; };
  view.addEventListener('touchstart', e => { if (e.touches.length === 2) { e.preventDefault(); pinch = { ...mid(e.touches), z: zoom }; } }, { passive: false });
  view.addEventListener('touchmove', e => { if (!pinch || e.touches.length !== 2) return; e.preventDefault(); const m = mid(e.touches); setZoom(pinch.z * m.d / pinch.d, m.x, m.y); }, { passive: false });
  view.addEventListener('touchend', () => { pinch = null; });
  let tap = 0; view.addEventListener('touchend', e => { if (e.changedTouches.length !== 1 || e.touches.length) return; const n = e.timeStamp, c = e.changedTouches[0], r = view.getBoundingClientRect(); if (n - tap < 280) setZoom(zoom > 1.05 ? 1 : 2, c.clientX - r.left, c.clientY - r.top); tap = n; });
  const key = e => {
    if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'f') { e.preventDefault(); if (panel !== 'find') open('find'); else side.querySelector('#rdQ').select(); return; }
    if (e.key === 'Escape' && panel) { open(''); return; }
    if (/INPUT|TEXTAREA/.test(e.target.tagName) || e.altKey || e.ctrlKey || e.metaKey) return;
    const h = view.clientHeight * .88, k = { ArrowLeft: act.next, ArrowRight: act.prev, '+': act.in, '=': act.in, '-': act.out, '0': act.fit, Home: () => jump(1), End: () => jump(b.pages), PageDown: () => view.scrollBy(0, h), PageUp: () => view.scrollBy(0, -h) }[e.key];
    if (k) { e.preventDefault(); k(); }
  };
  addEventListener('keydown', key);
  function relayout() { const p = at(view.scrollTop + 40), f = (view.scrollTop - tops[p]) / pw; measure(); view.scrollTop = tops[p] + f * pw; later(); }
  let lastW = 0; const ro = new ResizeObserver(() => { if (view.clientWidth !== lastW) { lastW = view.clientWidth; relayout(); } else later(); });
  measure(); lastW = view.clientWidth; jump(cur); label(); paint(); ro.observe(view); savePage(id, cur); view.focus({ preventScroll: true });
  return { goto(i, p) { if (i !== id) return false; if (p && p !== cur) jump(p); return true; }, dispose() { dead = true; clearTimeout(drawT); clearTimeout(idleT); clearTimeout(hashT); savePage(id, cur); removeEventListener('keydown', key); ro.disconnect(); live.forEach(s => s.job?.cancel()); pdf.close(); } };
}
