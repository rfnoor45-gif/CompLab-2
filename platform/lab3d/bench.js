/* the bench, the same for every stage. A stage has its own catalogue: three subjects, and in each only the devices its own textbook covers */
import { el, esc, hex, ICON, back, book, chapterAt, quiet, stir } from '../ui.js';
const STAGE = { first: () => import('./first.js'), second: () => import('./second.js'), third: () => import('./third.js') };
const css = new Promise(r => { const l = document.createElement('link'); l.rel = 'stylesheet'; l.href = 'platform/lab3d/bench.css'; l.onload = l.onerror = r; document.head.append(l); });
const I = (d, w = 2.4) => `<svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${d}</svg>`;
const DOWN = I('<path d="M5 9l7 7 7-7"/>', 3);
const IC = { info: I('<circle cx="12" cy="12" r="9.300"/><path d="M12 11.300v5.200"/><path d="M12 7.600v.01" stroke-width="3"/>', 2.2), off: I('<path d="M12 9V2.5M8.8 5.4L12 2.2l3.2 3.2M12 15v6.5M8.8 18.6L12 21.8l3.2-3.2M9 12H2.500M5.400 8.800L2.200 12l3.200 3.200M15 12h6.500M18.600 8.800L21.800 12l-3.200 3.200"/>', 2), on: I('<path d="M12 2.500V9M8.800 6L12 9.200 15.200 6M12 21.500V15M8.800 18l3.200-3.200 3.200 3.200M2.500 12H9M6 8.800L9.200 12 6 15.200M21.500 12H15M18 8.800L14.800 12l3.200 3.200"/>', 2), home: I('<path d="M4.200 12a7.800 7.800 0 1 0 2.500-5.700"/><path d="M3.600 3.400v4.400H8"/><path d="M12 8.600l3.200 1.700v3.500L12 15.500l-3.200-1.700v-3.500z"/>', 2), eye: I('<path d="M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5"/>', 2.4), solo: I('<circle cx="12" cy="12" r="9.7" stroke-dasharray="3.6 3.017" stroke-linecap="butt"/><path d="M12 7.3l4.1 2.35v4.7L12 16.7l-4.1-2.35v-4.7z" fill="currentColor" stroke-width="1.4"/>', 2), many: I('<path d="M12 8.6l3 1.7v3.4l-3 1.7-3-1.7v-3.4z" fill="currentColor" stroke-width="1.4"/><path d="M4.6 2.900l1.7 1v2l-1.7 1-1.700-1v-2zM19.4 2.900l1.7 1v2l-1.7 1-1.700-1v-2zM4.6 17.100l1.7 1v2l-1.7 1-1.700-1v-2zM19.4 17.100l1.7 1v2l-1.7 1-1.700-1v-2z" stroke-width="1.700"/>', 2) };
/* the general explanation of every device, written from the stage's own textbooks: [page, text] for what it is (d), what it is for (w) and how it works (h), and its main parts (k) */
let words = null; const about = () => words ||= fetch('platform/lab3d/about.json').then(r => { if (!r.ok) throw new Error('about ' + r.status); return r.json(); }).catch(e => { words = null; throw e; });
let kept = null;      /* what was on the bench when a source page was opened, so the way back finds it as it was */
let stage = null;     /* the 3D stage itself, kept for the whole visit */
let owner = null;     /* the bench it is showing now: both stages' benches stay open behind the other pages, and share it */
const slot = slug => slug === 'first' ? 'complab.subject' : 'complab.subject.' + slug;
const last = (C, slug) => { try { const k = localStorage.getItem(slot(slug)); return C.SUBJECTS.find(s => s.key === k); } catch { return null; } };
const viewer = () => import('./view.js'), store = () => import('./store.js');
/* "basics", "basics-ram", or a device alone, as in older links */
function find(C, slug, sub) {
  const [a, b] = (sub || '').split('-'), s = C.SUBJECTS.find(x => x.key === a), l = last(C, slug), here = s || (l?.devices.some(d => d.id === a) ? l : C.SUBJECTS.find(x => x.devices.some(d => d.id === a))) || l || C.SUBJECTS[0], id = s ? b : a;
  return { s: here, d: here.devices.find(d => d.id === id) || here.devices[0] };
}
/* called while the student is still choosing a stage: the engine starts out of sight, so its light is ready long before the first model */
export async function fetchEngine() { if (navigator.connection?.saveData) return; const [m] = await Promise.all([viewer(), store(), css]); await quiet(600); await engine(m); if (stage?.asleep) await stage.kinds(calm); }
/* pauses until nobody is touching the page and nothing moves */
const calm = () => quiet(260);
async function engine(m) {
  if (stage) { await stage.gently?.(calm); return; } const box = document.createElement('div'), c = canvas(); box.style.cssText = 'position:fixed;inset:0;visibility:hidden;pointer-events:none;z-index:-9'; box.append(c); document.body.append(box);
  try { stage = new m.View(c, { lost: () => { if (!owner) { stage?.dispose(); stage = null; } } }, true); stage.box = box; await stage.gently(calm); } catch { box.remove(); if (!owner) stage = null; }
}
/* called while the student is choosing a section: the first model and the graphics engine are ready, out of sight, before the bench opens */
export async function warm(slug = 'first') {
  const [m, C] = await Promise.all([viewer(), STAGE[slug](), css]), { d } = find(C, slug, ''), D = C.device(d.id); await document.fonts.ready;
  const [st, base] = await Promise.all([store(), D.get()]); const p = await st.build(C.KEY + d.id, slug, d.id, base, { still: calm }); await engine(m); if (!stage?.asleep) return; await stage.kinds(calm); await stage?.load(p, async () => { await calm(); return stage?.asleep; }).catch(() => {});
}
const canvas = () => { const c = document.createElement('canvas'); c.setAttribute('aria-label', 'نموذج ثلاثي الأبعاد'); return c; };

export async function mount(root, ctx, sub, slug = 'first') {
  const [C] = await Promise.all([STAGE[slug](), css]), { SUBJECTS, SIZES, BOOKS, device, compose, KEY } = C, home = 'stages-' + slug;
  let { s: sj, d: spec } = find(C, slug, sub), dev = device(spec.id), view = null, dead = false, away = false, sel = null, gen = false, ready = false, turn = 0, tries = 0, moved = false, shownOnce = false;
  const v = el(`<div class="bn">
    <div class="bnC"></div>
    <header class="bnT"><div class="bnP"><button class="bnPb" type="button" aria-expanded="false" aria-haspopup="true">${hex(ICON.chip)}<span><b>اختيار المادة</b><small></small></span><svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 9l7 7 7-7"/></svg></button>
      <nav class="bnS" aria-label="المواد" hidden>${SUBJECTS.map(s => `<a href="#${home}-${s.key}" data-swap data-s="${s.key}"><i></i><span>${s.name}</span></a>`).join('')}</nav></div><div class="bnHt"><h1 class="bnH" aria-live="polite"></h1><button class="rnd bnX" type="button" aria-expanded="false" aria-controls="bnInfo-${slug}" aria-label="شرح المجسم" data-tip="شرح المجسم">${IC.info}</button></div>${back()}</header>
    <aside class="bnL"><div class="bnLs" role="group" aria-label="قطع الجهاز"></div></aside>
    <section class="bnI" id="bnInfo-${slug}" aria-live="polite" hidden></section>
    <div class="bnLoad" role="status" aria-label="جارٍ التحميل" hidden><i></i></div>
    <div class="bnA" role="toolbar" aria-label="تفكيك الجهاز وإرجاعه"><button data-a="all" type="button" aria-pressed="false"><span><i>${IC.off}</i><i>${IC.on}</i></span><b></b></button><button data-a="solo" class="bnO" type="button" aria-pressed="false" hidden><span><i>${IC.solo}</i><i>${IC.many}</i></span></button></div>
    <div class="bnB"><div class="bnN"><button class="dsc xs" data-m="-1" type="button" aria-label="السابق">${ICON.right}</button><nav class="bnD" aria-label="مكونات المادة"></nav><button class="dsc xs" data-m="1" type="button" aria-label="التالي">${ICON.left}</button></div></div>
    <div class="bnTip" role="tooltip" hidden></div></div>`);
  root.append(v); const q = s => v.querySelector(s), info = q('.bnI'), list = q('.bnLs'), load = q('.bnLoad'), tip = q('.bnTip'), rail = q('.bnD'), pick = q('.bnPb'), menu = q('.bnS'), head = q('.bnH'), ctl = q('.bnA'), sheet = matchMedia('(max-aspect-ratio:1/1)'), low = matchMedia('(min-aspect-ratio:1001/1000) and (max-height:520px)'), small = matchMedia('(max-width:900px),(max-aspect-ratio:1/1),(max-height:520px)'), bAll = ctl.querySelector('button'), bOne = ctl.querySelector('.bnO'), bWord = ctl.querySelector('b'), bInfo = q('.bnX');
  /* the free part of the screen: what the title, the lists, the card and the control bar leave to the model */
  const pads = () => {
    const card = !info.hidden, H = v.clientHeight, t = q('.bnT').offsetHeight, k = ctl.offsetHeight, b = card && sheet.matches ? info.offsetHeight : card && low.matches ? 0 : q('.bnB').offsetHeight; ctl.style.bottom = b + 8 + 'px';
    if (sheet.matches) return { t: t + 2, r: 8, l: 8, b: b + k + 16 };
    const l = card ? info.offsetLeft + info.offsetWidth + 12 : 22, side = q('.bnL').offsetWidth, r = side ? v.clientWidth - q('.bnL').offsetLeft + 12 : 22; ctl.style.left = low.matches && card ? (l + v.clientWidth - r) / 2 + 'px' : ''; return { t: t + 4, r, l, b: Math.min(b + k + 16, H * .42) };
  };
  /* the screen's free part has changed: the picture glides into it. A view the student set by hand is kept, and only the chosen part is brought clear */
  const settle = (ms = 480) => { if (!view) return; const own = !ready || view.own(); if (!view.setPad(pads(), ready ? ms : 0) || !ready) return; if (!own) view.frame(ms); };
  /* the title is the device; the chosen part has its own name above its text */
  const rise = x => { x.up?.cancel(); x.up = x.animate([{ opacity: 0, transform: 'translate3d(0,14px,0)' }, { opacity: 1, transform: 'translate3d(0,0,0)' }], { duration: 340, easing: 'cubic-bezier(.32,.72,0,1)' }); };
  /* the name on top follows the selection itself: the chosen part while there is one, otherwise the device */
  const title = () => { const t = sel?.n || spec.name || dev.name; if (head.textContent === t) return; head.textContent = t; rise(head); };
  const set = (x, on, t) => { x.setAttribute('aria-disabled', !on); x.dataset.tip = t; x.setAttribute('aria-label', t); };
  /* one button for the whole device: it takes everything apart, and while anything is off its place it puts everything back. A single part has its own button in the list and on its card */
  function sync() {
    title();
    const P = view?.parts || [], n = ready ? P.filter(p => view.isOut(p)).length : 0;
    const off = n > 0, w = off ? 'إرجاع' : 'تفكيك'; if (bWord.textContent !== w) bWord.textContent = w; ctl.classList.toggle('apart', off); bAll.setAttribute('aria-pressed', off); set(bAll, ready, off ? 'إرجاع جميع الأجزاء إلى مواقعها' : 'تفكيك الجهاز كاملًا');
    /* the chosen part alone: offered while the device is apart, and it stays while the part is alone */
    const only = !!view?.only; bOne.hidden = !(ready && sel && (off || only)); if (bOne.getAttribute('aria-pressed') !== String(only) || !bOne.dataset.tip) { bOne.setAttribute('aria-pressed', only); const t = only ? 'إظهار بقية الأجزاء' : 'عرض الجزء وحده'; bOne.dataset.tip = t; bOne.setAttribute('aria-label', t); }
    const one = info.querySelector('[data-p=part]'); if (one && sel) { const o = view.isOut(sel), t = o ? 'إرجاع القطعة' : 'تفكيك القطعة'; if (one.dataset.tip !== t) { one.innerHTML = o ? IC.on : IC.off; one.dataset.tip = t; one.setAttribute('aria-label', `${t}: ${sel.n}`); } }
    list.querySelectorAll('.pr').forEach((x, i) => { const o = ready && view.isOut(P[i]), t = x.querySelector('.pt1'); if (x.classList.contains('out') === o && t.innerHTML) return; x.classList.toggle('out', o); t.innerHTML = o ? IC.on : IC.off; t.dataset.tip = o ? 'إرجاع' : 'تفكيك'; t.setAttribute('aria-label', `${o ? 'إرجاع' : 'تفكيك'}: ${P[i].n}`); });
  }

  /* one heading of the information: its name, and lines that open under it */
  const part = (k, name, body) => `<div class="bnQ"><button type="button" class="bnQh" data-q="${k}" aria-expanded="false" aria-controls="bnQ-${slug}-${k}"><span>${name}</span>${DOWN}</button><div class="bnQb" id="bnQ-${slug}-${k}" hidden>${body}</div></div>`;
  function choose(p, fromList) {
    const own = view.own(), had = !!sel || gen; general(false); sel = p; title(); view.select(p); list.querySelectorAll('.pr').forEach((x, i) => x.setAttribute('aria-selected', view.parts[i] === p)); info.hidden = !p; v.classList.toggle('has', !!p);
    if (p) {
      const b = book(BOOKS[p.s[0]]), ch = chapterAt(b, p.s[1]);
      /* a small list: the part's name and three headings. Each opens its own lines and closes again; nothing is read over the model until the student asks for it */
      info.innerHTML = `<div class="bnIh"><h2>${esc(p.n)}<small lang="en" dir="ltr">${esc(p.e)}</small></h2><span class="bnTl"><button class="rnd" data-p="part" type="button"></button><button class="rnd" data-p="focus" type="button" aria-label="قرّب القطعة" data-tip="تقريب">${IC.eye}</button><button class="rnd" data-p="close" type="button" aria-label="إغلاق" data-tip="إغلاق">${ICON.close}</button></span></div>
        <div class="bnM" role="group" aria-label="معلومات القطعة">${part('w', 'الوظيفة', `<p class="fn">${esc(p.w || 'لا يذكر الكتاب وظيفة منفصلة لهذا الجزء.')}</p>`)}${p.x ? part('x', 'الشرح', `<p class="tx">${esc(p.x)}</p>`) : ''}${part('s', 'المصدر', `<a class="src" href="#read-${b.id}-${p.s[1]}" aria-label="عرض المصدر في الكتاب: ${esc(b.title)}${ch ? `، الفصل ${ch.n}` : ''}، صفحة ${p.s[1]}">${ICON.book}<span><u>${esc(b.title)}</u><i>${ch ? `الفصل ${ch.n}، ` : ''}صفحة ${p.s[1]}</i></span></a>`)}</div>${p.open ? `<a class="gh" href="#${home}-${sj.key}-${p.open}"><span>افتح نموذجه</span>${ICON.go}</a>` : ''}`; room();
      info.style.animation = shownOnce ? 'none' : ''; shownOnce = true; if (!fromList) { const x = list.querySelector('[aria-selected=true]'); if (x) list.scrollTop = Math.max(0, x.offsetTop - list.clientHeight / 2); }
    }
    sync(); view.setPad(pads(), had && p ? 260 : 480); if (view.only) { if (!p) join(true); else if (p !== view.only) alone(p); if (!p) shownOnce = moved = false; return; } if (!own || (!p && moved)) { moved = false; view.frame(had && p ? 420 : 520); } else if (p && view.reveal(p)) moved = true; if (!p) shownOnce = false;
  }
  /* ---------- the device as a whole: what it is, what it is for, how it works and its main parts, each with its page in the book ---------- */
  const general = on => { gen = on; info.classList.toggle('all', on); bInfo.setAttribute('aria-expanded', on); };
  const none = t => `<p class="no">${IC.info}<span>${t}</span></p>`;
  /* the book, then a link for every page the lines above were taken from */
  function source(pages) {
    const b = book(BOOKS[sj.letter]), at = p => { const c = chapterAt(b, p); return c ? `الفصل ${c.n}، ` : ''; };
    if (pages.length === 1) return `<a class="src" href="#read-${b.id}-${pages[0]}" aria-label="عرض المصدر في الكتاب: ${esc(b.title)}، ${at(pages[0])}صفحة ${pages[0]}">${ICON.book}<span><u>${esc(b.title)}</u><i>${at(pages[0])}صفحة ${pages[0]}</i></span></a>`;
    return `<div class="src many">${ICON.book}<span><b>${esc(b.title)}</b><span class="pgs">${pages.map((p, i) => `<a href="#read-${b.id}-${p}" aria-label="عرض المصدر في الكتاب: ${esc(b.title)}، ${at(p)}صفحة ${p}"><u>${i && at(p) === at(pages[i - 1]) ? '' : at(p)}صفحة ${p}</u></a>`).join('')}</span></span></div>`;
  }
  async function explain(on, k = 'd') {
    if (!on) { general(false); info.hidden = true; v.classList.remove('has'); shownOnce = moved = false; sync(); view ? settle() : pads(); return; }
    const me = turn; if (sel) { sel = null; title(); view.select(null); list.querySelectorAll('.pr').forEach(x => x.setAttribute('aria-selected', false)); info.hidden = true; } general(true); join(true); sync();
    const top = `<div class="bnIh"><h2>شرح المجسم<small>${esc(spec.name || dev.name)}</small></h2><span class="bnTl"><button class="rnd" data-p="close" type="button" aria-label="إغلاق الشرح" data-tip="إغلاق">${ICON.close}</button></span></div>`;
    let html; try {
      const A = (await about())[slug][`${sj.key}-${spec.id}`], P = ready ? view.parts : [];
      const say = L => L?.length ? L.map(x => `<p>${esc(x[1])}</p>`).join('') + source([...new Set(L.map(x => x[0]))]) : none('هذه المعلومة غير متوفرة في المصدر.'), K = (A?.k || []).map(id => P.findIndex(p => p.id === id)).filter(i => i >= 0);
      html = !A ? none('معلومات هذا المجسم غير متوفرة في المصدر.') : `<div class="bnM" role="group" aria-label="شرح المجسم">${part('d', 'التعريف', say(A.d))}${part('w', 'الوظيفة', say(A.w))}${part('h', 'طريقة العمل', say(A.h))}${part('k', 'المكونات', K.length ? `<div class="cmp">${K.map(i => `<button type="button" data-k="${i}">${esc(P[i].n)}</button>`).join('')}</div>` : none(ready ? 'هذه المعلومة غير متوفرة في المصدر.' : 'تظهر المكونات بعد تحميل المجسم.'))}</div>`;
    } catch { html = none('تعذر تحميل الشرح. تحقق من الاتصال ثم افتحه مجددًا.'); }
    if (dead || me !== turn || !gen) return; info.innerHTML = top + html; info.style.animation = shownOnce ? 'none' : ''; shownOnce = true; info.hidden = false; v.classList.add('has');
    if (k && info.querySelector('.bnQh')) read(k); else { room(); settle(); } if (!view) pads();
  }
  /* where an open heading would leave the model too little room, the text tightens a little */
  const room = () => { if (info.hidden) return; const H = v.clientHeight, L = info.classList, top = info.offsetTop, max = sheet.matches ? H * .43 : low.matches ? H - top - 8 : H - top - (gen ? 128 : 150); const b = info.querySelector('.bnQb:not([hidden])'); if (b) b.style.maxHeight = ''; L.remove('tight', 'scr'); if (info.offsetHeight > max) L.add('tight'); /* a long list of parts on a very small screen moves inside its own place */ const over = info.offsetHeight - max; if (gen && b && over > 0) { b.style.maxHeight = Math.max(72, b.offsetHeight - over) + 'px'; L.add('scr'); } };
  /* one heading at a time; the same press closes it */
  const read = k => { info.querySelectorAll('.bnQh').forEach(h => { const on = h.dataset.q === k && h.getAttribute('aria-expanded') !== 'true'; h.setAttribute('aria-expanded', on); h.nextElementSibling.hidden = !on; }); room(); settle(300); };
  /* a part that is most of the device (a chassis, a board) is taken well clear of the rest, along its own direction */
  const toggle = p => { const was = join(false, false), out = view.isOut(p), to = p.out.clone(); if (out) to.set(0, 0, 0); else { const z = p.box.getSize(to.clone()), n = to.clone().normalize(), need = (Math.abs(n.x) * z.x + Math.abs(n.y) * z.y + Math.abs(n.z) * z.z) * .7 + view.R * .3; if (z.length() > view.R * 1.1 && to.length() < need) to.setLength(need); } const own = view.own(); view.move(p, to, 750); sync(); if (was || !out || !own) view.frame(); };
  /* alone and back. The picture before melts into the next one, so nothing blinks; no part is moved, built or loaded */
  const alone = p => { const f = view.ghost(); view.solo(p); f?.(); moved = false; sync(); };
  const join = (closing, whole = true) => { if (!view?.only) return false; const f = view.ghost(), own = view.back?.own; view.unsolo(whole && !(closing && !own)); if (closing && !own) view.frame(700); f?.(); sync(); return true; };
  const all = t => { join(false, false); const ms = view.explode(t, 760); sync(); view.frame(ms); };
  const act = () => { if (!ready) return; const back = view.parts.some(p => view.isOut(p)); if (back && sel) choose(null);      /* the whole device again: no part stays chosen, and its own name returns */ all(back ? 0 : 1); };

  /* ---------- opening a subject and a device ---------- */
  function shelf() {
    rail.innerHTML = sj.devices.map(d => { const m = device(d.id); return `<a href="#${home}-${sj.key}-${d.id}" data-swap data-d="${d.id}" aria-label="${d.name || m.name}"><span class="disc">${C.thumb(d.id)}</span><span>${d.short || m.short}</span></a>`; }).join(''); rail.dataset.s = sj.key; rail.scrollLeft = 0; rise(rail);
    menu.querySelectorAll('a').forEach(a => a.dataset.s === sj.key ? a.setAttribute('aria-current', 'true') : a.removeAttribute('aria-current')); pick.querySelector('small').textContent = sj.name; try { localStorage.setItem(slot(slug), sj.key); } catch { /* private mode */ }
  }
  let lean = 0, shown = () => {}, first = new Promise(r => { shown = r; });      /* the first picture is there: the page before this one can go */
  async function open(s, d) {
    stir(300); const me = ++turn, same = () => !dead && me === turn; if (s !== sj) store().then(x => me === turn && x.calm(KEY + d.id)); sj = s; spec = d; dev = device(d.id); ready = false; sel = null; general(false); info.hidden = true; v.classList.remove('has'); if (rail.dataset.s !== s.key) shelf(); ctx.tint(dev.pal); title(); ctx.name?.(spec.name || dev.name);
    rail.querySelectorAll('a').forEach(a => a.dataset.d === d.id ? a.setAttribute('aria-current', 'page') : a.removeAttribute('aria-current')); const on = rail.querySelector('[aria-current]'); rail.scrollTo({ left: rail.scrollLeft + on.getBoundingClientRect().left + on.offsetWidth / 2 - rail.getBoundingClientRect().left - rail.clientWidth / 2, behavior: 'smooth' }); requestAnimationFrame(ends);
    v.classList.remove('ready'); if (!view?.parts.length) v.classList.remove('seen'); load.className = 'bnLoad'; load.innerHTML = '<i></i>'; load.hidden = false; moved = shownOnce = false; list.innerHTML = '';
    /* the device on screen stays until the next one can take its place, then fades over it. A device seen before takes over at once */
    view?.quiet(); sync(); const old = view?.parts.length > 0;
    try {
      const [m, base, st] = await Promise.all([viewer(), dev.get(), store()]); if (!same()) return; if (!view) attach(m);
      /* the device on screen stays until the next one is whole. Most are already there, made ahead of time */
      const [pk] = await Promise.all([st.build(KEY + d.id, slug, d.id, base, { urgent: true }), view.kinds()]); if (!same()) return;
      /* its lists and lettering go to the graphics in small helpings while the device before it is still on show, so the change itself is one light picture */
      if (!pk.loaded) { let t = performance.now(); await view.load(pk, async () => { if (performance.now() - t > 7) { await new Promise(r => requestAnimationFrame(() => setTimeout(r, 0))); t = performance.now(); } return same(); }); if (!same()) return; }
      const fade = old ? view.ghost() : null; if (fade) { await new Promise(r => requestAnimationFrame(() => setTimeout(r, 0))); if (!same()) { fade(); return; } } view.accent(dev.pal.acc); view.setPad(pads()); view.show(compose(s, d, base), pk, { id: KEY + d.id, dir: [dev.a, dev.e], size: SIZES[d.id] }); fade?.(); load.hidden = true; v.classList.add('seen'); shown();
      list.innerHTML = view.parts.map((p, k) => `<div class="pr" aria-selected="false" data-i="${k}"><button type="button" class="pn1"><i></i><span>${esc(p.n)}</span></button><button type="button" class="pt1"></button></div>`).join(''); sync();
    } catch (e) { view?.still?.remove(); console.warn('CompLab bench', e); if (!same()) return; const gl = /webgl/i.test(e.message || ''); if (!gl && tries++ < 2) { await new Promise(r => setTimeout(r, 600 * tries)); if (same()) open(s, d); return; } bad(gl ? 'متصفحك لا يعرض الرسوم ثلاثية الأبعاد. فعّل تسريع الرسوميات أو جرّب متصفحًا آخر.' : 'تعذر تحميل المجسم. تحقق من الاتصال.'); return; }
    ready = true; tries = 0; v.classList.add('ready'); sync(); if (gen) explain(true, info.querySelector('.bnQh[aria-expanded=true]')?.dataset.q || (info.hidden ? 'd' : ''));   /* it was opened before the model came: now its parts can be named */
    if (kept?.at === KEY + s.key + d.id) { const k = kept; kept = null; k.pos.forEach((a, i) => { const p = view.parts[i]; if (p) view.move(p, p.out.clone().fromArray(a), 0); }); if (view.parts[k.sel]) { choose(view.parts[k.sel]); if (k.read) read(k.read); if (k.solo) { view.solo(sel, 0); view.back = k.back; } } if (k.gen) await explain(true, k.read || ''); if (!same()) return; if (!view.seat(k.cam)) view.frame(0); sync(); }
    about().catch(() => {}); setTimeout(ahead, 350, me);
  }
  /* while the student looks at one device, the others of the subject are made in the background, the nearest first, then the first of each other subject.
     Their lists and lettering go to the graphics in the pauses between movements, so opening one of them later is only a change of picture */
  async function ahead(me) {
    if (!me || me !== turn || dead || away) return; const st = await store(), alive = () => !dead && !away && me === turn, still = async () => { while (alive() && view?.active()) await new Promise(r => setTimeout(r, 160)); if (alive()) await calm(); return alive(); }, i = sj.devices.indexOf(spec), own = await still() && view?.layer(true), near = sj.devices.map((d, k) => [Math.abs(k - i - .1), d]).sort((a, b) => a[0] - b[0]).map(x => x[1]).slice(1).concat(SUBJECTS.filter(s => s !== sj).map(s => s.devices[0]));
    for (const d of near) { if (!st.room() || !alive()) break; const m = device(d.id); try { const p = await st.build(KEY + d.id, slug, d.id, await m.get(), { still }); if (alive() && await still()) await view.load(p, still); } catch { return; } }
    if (!alive()) return;
    import('../reader.js').catch(() => {});
  }
  function attach(m) {
    if (stage?.dead) stage = null; owner = v; const on = { pick: p => { if (ready && !view.only) choose(p); }, hover, drag: () => { tip.hidden = true; }, drop: sync, lost: () => { stage?.dispose(); stage = view = null; store().then(s => s.flush()); if (!dead && !away) open(sj, spec); } };
    if (stage) { try { stage.finish(); } catch (e) { stage.box?.remove(); stage = null; throw e; } stage.on = on; stage.wake(q('.bnC')); stage.box?.remove(); stage.box = null; } else { const c = canvas(); q('.bnC').append(c); try { stage = new m.View(c, on); } catch (e) { c.remove(); throw /webgl/i.test(e.message || '') ? e : new Error('webgl ' + e.message); } }
    view = stage;
  }
  /* only when every quiet attempt has really failed; the message does not exist before that */
  const state = () => ({ at: KEY + sj.key + spec.id, sel: view.parts.indexOf(sel), pos: view.parts.map(p => p.to.toArray()), cam: view.place3(), gen, solo: !!view.only, back: view.back, read: info.querySelector('[aria-expanded=true]')?.dataset.q }); let saved = null;
  const bad = t => { load.hidden = false; load.className = 'bnLoad bad'; load.innerHTML = `<p>${t}</p><button class="cta sm" type="button"><span>تحميل المجسم</span></button>`; load.querySelector('button').onclick = () => { tries = 0; open(sj, spec); }; };

  /* ---------- tooltips: on hover, on keyboard focus, on a long press ---------- */
  const say = (t, x, y) => { tip.hidden = false; tip.textContent = t; const w = tip.offsetWidth, h = tip.offsetHeight; tip.style.transform = `translate(${Math.max(8, Math.min(x, v.clientWidth - w - 8))}px,${Math.max(8, Math.min(y, v.clientHeight - h - 8))}px)`; };
  const above = x => { const r = x.getBoundingClientRect(), b = v.getBoundingClientRect(); tip.hidden = false; tip.textContent = x.dataset.tip; const up = r.top - b.top > 70; say(x.dataset.tip, r.left - b.left + r.width / 2 - tip.offsetWidth / 2, up ? r.top - b.top - tip.offsetHeight - 9 : r.bottom - b.top + 9); };
  const hover = (p, x, y) => { if (!view) return; const c = view.c; if (!p || small.matches) { if (!tip.dataset.k) tip.hidden = true; c.style.cursor = ''; return; } say(p.n, x + 16, y + 18); c.style.cursor = p === sel ? 'grab' : 'pointer'; };
  let tt = 0, held = false; const T = e => e.target.closest?.('[data-tip]'), hide = () => { clearTimeout(tt); delete tip.dataset.k; tip.hidden = true; }, soon = (x, ms) => { clearTimeout(tt); tt = setTimeout(() => { if (!x.isConnected) return; tip.dataset.k = 1; above(x); }, ms); };
  v.addEventListener('pointerover', e => { const x = T(e); if (x && e.pointerType === 'mouse' && !x.contains(e.relatedTarget)) soon(x, 260); }); v.addEventListener('pointerout', e => { const x = T(e); if (x && e.pointerType === 'mouse' && !x.contains(e.relatedTarget)) hide(); });
  v.addEventListener('focusin', e => { const x = T(e); if (x && x.matches(':focus-visible')) soon(x, 0); }); v.addEventListener('focusout', hide);
  v.addEventListener('pointerdown', e => { held = false; const x = T(e); if (x && e.pointerType !== 'mouse') { clearTimeout(tt); tt = setTimeout(() => { held = true; tip.dataset.k = 1; above(x); }, 420); } else hide(); });
  const lift = e => { if (e.pointerType === 'mouse') return; clearTimeout(tt); if (held) tt = setTimeout(hide, 1100); }; v.addEventListener('pointerup', lift); v.addEventListener('pointercancel', lift);
  /* a long press only explains: it must not also press the button */
  v.addEventListener('click', e => { if (held) { held = false; e.preventDefault(); e.stopPropagation(); } }, true); v.addEventListener('contextmenu', e => { if (T(e)) e.preventDefault(); });

  /* ---------- choosing a subject ---------- */
  const fold = on => { menu.hidden = !on; pick.setAttribute('aria-expanded', on); v.classList.toggle('pick', on); }; pick.addEventListener('click', () => { fold(menu.hidden); if (!menu.hidden) menu.querySelector('[aria-current]')?.focus({ preventScroll: true }); }); menu.addEventListener('click', e => { if (e.target.closest('a')) { fold(false); pick.focus({ preventScroll: true }); } });
  v.addEventListener('pointerdown', e => { if (!menu.hidden && !e.target.closest('.bnP')) fold(false); }); menu.addEventListener('keydown', e => { const A = [...menu.children], i = A.indexOf(document.activeElement); if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { e.preventDefault(); A[(i + (e.key === 'ArrowDown' ? 1 : A.length - 1)) % A.length].focus(); } });

  /* ---------- controls ---------- */
  ctl.addEventListener('click', e => { const x = e.target.closest('[data-a]'); if (x) { if (x === bOne) { if (view.only) choose(null); else if (sel) alone(sel); } else act(); if (tip.dataset.k) above(x); } });
  list.addEventListener('click', e => { const x = e.target.closest('.pr'); if (!x || !ready) return; const p = view.parts[+x.dataset.i]; if (e.target.closest('.pt1')) { if (sel !== p) choose(p, true); toggle(p); return; } choose(p === sel ? null : p, true); });
  list.addEventListener('dblclick', e => { const x = e.target.closest('.pn1')?.parentElement; if (x && ready) { const p = view.parts[+x.dataset.i]; choose(p, true); view.focus(p); } });
  info.addEventListener('pointerdown', e => { const a = e.target.closest('a[href^="#read-"]'), m = a && /^#read-(.+)-(\d+)$/.exec(a.getAttribute('href')); if (m) import('../reader.js').then(r => r.ahead(m[1], +m[2])).catch(() => {}); });
  info.addEventListener('click', e => { if (e.target.closest('a[href^="#read-"]')) { kept = ready && view ? state() : null; return; } const c = e.target.closest('[data-k]'); if (c) { if (ready) choose(view.parts[+c.dataset.k]); return; } const h = e.target.closest('.bnQh'); if (h) { read(h.dataset.q); return; } const x = e.target.closest('[data-p]'); if (x) x.dataset.p === 'close' ? gen ? (explain(false), bInfo.focus({ preventScroll: true })) : choose(null) : x.dataset.p === 'part' ? toggle(sel) : view.focus(sel); });
  bInfo.addEventListener('pointerdown', () => { about().catch(() => {}); }, { passive: true }); bInfo.addEventListener('click', () => explain(!gen));
  const ends = () => { const m = rail.scrollWidth - rail.clientWidth, x = Math.abs(rail.scrollLeft); q('[data-m="-1"]').disabled = x < 4; q('[data-m="1"]').disabled = x > m - 4; q('.bnN').classList.toggle('fits', m < 4); }; rail.addEventListener('scroll', ends, { passive: true });
  v.querySelectorAll('[data-m]').forEach(x => x.addEventListener('click', () => rail.scrollBy({ left: -x.dataset.m * rail.clientWidth * .7, behavior: 'smooth' })));
  const key = e => { if (/INPUT|TEXTAREA/.test(e.target.tagName) || !ready) return; if (e.key === 'Escape' && !menu.hidden) { fold(false); pick.focus(); } else if (e.key === 'Escape' && view.only) choose(null); else if (e.key === 'Escape' && gen) { explain(false); bInfo.focus({ preventScroll: true }); } else if (e.key === 'Escape' && sel) choose(null); else if ((e.key === 'Enter' || e.key === ' ') && sel && e.target === document.body) { e.preventDefault(); toggle(sel); } else if (e.key === '+' || e.key === '=') view.zoom(.8); else if (e.key === '-') view.zoom(1.25); else if (e.key === '0') view.reset(); };
  /* a finger on the rail: the device is already being made while it is still down */
  rail.addEventListener('pointerdown', e => { const a = e.target.closest('a[data-d]'), m = a && device(a.dataset.d); if (!m || a.dataset.d === spec.id) return; Promise.all([store(), m.get()]).then(([s, b]) => s.build(KEY + a.dataset.d, slug, a.dataset.d, b, { urgent: true })).catch(() => {}); }, { passive: true });
  /* the window has a new size or the phone was turned: the drawing follows first, then the picture is fitted again */
  const rs = () => { ends(); room(); if (!view) { pads(); return; } const own = !ready || view.own(), was = view.w + 'x' + view.h; view.size(); if ((view.setPad(pads()) || was !== view.w + 'x' + view.h) && !own) view.frame(0); }, ears = on => { const f = on ? addEventListener : removeEventListener; f('keydown', key); f('resize', rs); }; ears(true);
  v.bench = () => view; open(sj, spec); pads(); if (sub !== `${sj.key}-${spec.id}`) ctx.replace(`${home}-${sj.key}-${spec.id}`);
  return { first, sub(id) { if (!id) return ctx.replace(`${home}-${sj.key}-${spec.id}`); const f = find(C, slug, id); if (f.d !== spec || f.s !== sj) open(f.s, f.d); if (id !== `${f.s.key}-${f.d.id}`) ctx.replace(`${home}-${f.s.key}-${f.d.id}`); }, sleep() { away = true; store().then(s => s.calm()); clearTimeout(lean); lean = setTimeout(() => away && !dead && store().then(s => s.lean(small.matches ? 3 : 6)), 60000);      /* a minute away: only the models used last stay in memory */ hide(); fold(false); ears(false); if (owner !== v || !view) return; saved = ready ? state() : null; view.sleep(); },
    /* back from another page: everything stands as it was left, unless the stage has shown something else since */
    wake(id) { away = false; clearTimeout(lean); ears(true); if (owner === v && view && !view.dead && ready) { kept = null; view.wake(q('.bnC')); rs(); setTimeout(ahead, 700, turn); } else { view = null; kept = saved || kept; v.classList.remove('seen'); this.first = first = new Promise(r => { shown = r; }); open(sj, spec); } this.sub(id); return this.first; },
    dispose() { dead = true; clearTimeout(tt); clearTimeout(lean); ears(false); if (owner === v) { view?.clear(); view?.sleep(); owner = null; } view = null; } };
}
