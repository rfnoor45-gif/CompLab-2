/* the way in: choose one of the three stages, then one of its two sections: the labs or the books.
   A stage without a lab shows a stand-in. When its lab is ready, give the stage a load() that imports a module
   exporting mount(root, ctx, sub) -> { sub(id), dispose() }; the page then hands it the whole screen. */
import { el, hex, ICON, cat, jacket, plural, back, quiet } from './ui.js';
const P = (bg, acc, ink) => ({ bg: bg.split(' '), acc, ink });
export const STAGES = [
  { slug: 'first', w: 1553, n: '01', name: 'المرحلة الأولى', focus: '50% 50%', load: () => import('./lab3d/bench.js'), pal: P('#3B2A24 #B26E49 #2B2120 #171313 #EFAE80 #E08F58', '#E9A777', '#22140D') },
  { slug: 'second', w: 1280, n: '02', name: 'المرحلة الثانية', focus: '50% 34%', load: () => import('./lab3d/bench.js'), pal: P('#22344E #5F80A8 #1B2A40 #0D1522 #C6DAF2 #6CA6DA', '#BCD6F0', '#13202F') },
  { slug: 'third', w: 1553, n: '03', name: 'المرحلة الثالثة', focus: '66% 50%', load: () => import('./lab3d/bench.js'), pal: P('#242220 #645443 #161514 #0B0A0A #DFA766 #E3983F', '#EBB06C', '#21170B') }
];
export const stageBySlug = s => STAGES.find(x => x.slug === s);
const photo = (s, sizes) => `<img src="img/stage-${s.slug}.webp" srcset="img/stage-${s.slug}-s.webp 900w, img/stage-${s.slug}.webp ${s.w}w" sizes="${sizes}" style="object-position:${s.focus}" alt="" draggable="false" decoding="async">`;
const brand = () => `<a class="acct" href="#" aria-label="CompLab، الواجهة الرئيسية">${hex(ICON.chip)}<div><div class="num">CompLab</div><div class="lbl">مختبر الحاسوب</div></div></a>`;
/* the photos of the pages that come next are fetched and unpacked ahead, so a card never opens empty. They stay in hand for the whole visit */
let ahead = null; export async function photos() {
  if (ahead || navigator.connection?.saveData) return; ahead = []; for (const s of STAGES) { const i = new Image(); i.decoding = 'async'; i.fetchPriority = 'low'; i.sizes = '(max-width:820px) 58vw, 60vw'; i.srcset = `img/stage-${s.slug}-s.webp 900w, img/stage-${s.slug}.webp ${s.w}w`; const l = new Image(); l.decoding = 'async'; l.fetchPriority = 'low'; ahead.push(i, l); await i.decode().catch(() => {}); if (s.load) { l.src = `img/lab-${s.slug}.webp`; await l.decode().catch(() => {}); } }
}
let from = null;   /* where the chosen card stood, so its photo can open out from there */

/* in a quiet moment after the page has settled */
const later = f => quiet(700).then(f);

export function chooser(root, ctx) {
  later(() => import('./lab3d/bench.js').then(m => m.fetchEngine()).catch(() => {}));
  const v = el(`<div class="stp">
    <header class="stpT">${brand()}<h1>اختر مرحلتك</h1>${back()}</header>
    <nav class="stpR" aria-label="المراحل الدراسية">${STAGES.map((s, i) => `<a class="stc" href="#stages-${s.slug}" data-i="${i}" style="--k:${i};--acc:${s.pal.acc};--accInk:${s.pal.ink}"><span class="stcP">${photo(s, '(max-width:820px) 58vw, 60vw')}</span><b dir="ltr">${s.n}</b><span class="stcN"><strong>${s.name}</strong><span class="arrow">${ICON.left}</span></span></a>`).join('')}</nav></div>`);
  root.append(v);
  v.querySelectorAll('.stc').forEach(c => {
    const s = STAGES[c.dataset.i];
    c.addEventListener('pointerenter', e => { if (e.pointerType === 'mouse') ctx.tint(s.pal); });
    c.addEventListener('focus', () => ctx.tint(s.pal));
    c.addEventListener('click', () => { const r = c.getBoundingClientRect(); from = { slug: s.slug, t: r.top, r: innerWidth - r.right, b: innerHeight - r.bottom, l: r.left }; });
  });
}

/* a stage's front door: two separate sections, one card each */
export function stageHome(root, ctx, slug) {
  const s = stageBySlug(slug), k = STAGES.indexOf(s) + 1, B = cat.books.filter(b => b.stage === k); ctx.tint(s.pal);
  const v = el(`<div class="stp sth" style="--acc:${s.pal.acc};--accInk:${s.pal.ink}">
    <header class="stpT">${brand()}<h1>${s.name}</h1>${back()}</header>
    <nav class="stpR" aria-label="أقسام ${s.name}">
      <a class="stc sec" href="#stages-${slug}-lab" style="--k:0"><span class="secP ${s.load ? 'secM' : ''}">${s.load ? `<img src="img/lab-${slug}.webp" alt="" draggable="false">` : photo(s, '50vw')}</span><span class="stcN"><span><strong>المختبرات</strong><small>${s.load ? 'استكشف نماذج الأجهزة ثلاثية الأبعاد وفكّكها' : 'قيد التجهيز'}</small></span><span class="arrow">${ICON.left}</span></span></a>
      <a class="stc sec" href="#stages-${slug}-books" style="--k:1"><span class="secP secB">${B.map(b => jacket(b)).join('')}</span><span class="stcN"><span><strong>مكتبة الكتب</strong><small>${plural(B.length, 'كتاب واحد', 'كتابان', 'كتب', 'كتابًا')} لهذه المرحلة، تتصفحها وتقرؤها كاملة</small></span><span class="arrow">${ICON.left}</span></span></a></nav></div>`);
  root.append(v); if (s.load) later(() => { if (v.isConnected) s.load().then(m => m.warm?.(slug)).then(() => import('./app.js')).then(m => v.isConnected && m.ahead(slug)).catch(() => {}); });
}

export function stagePage(root, ctx, slug) {
  const s = stageBySlug(slug); ctx.tint(s.pal);
  const v = el(`<div class="stg" data-stage="${slug}"><div class="stgP">${photo(s, '100vw')}</div>
    <header class="stpT">${brand()}${back()}</header>
    <div class="stgW" dir="ltr" aria-hidden="true"><span>${s.n}</span></div>
    <main class="stgM"><h1>${s.name}</h1><p>مختبر هذه المرحلة قيد التجهيز.</p><a class="cta" href="#stages-${slug}-books"><span>مكتبة الكتب</span>${ICON.go}</a></main></div>`);
  root.append(v);
  if (from?.slug === slug && !matchMedia('(prefers-reduced-motion:reduce)').matches) {
    const f = from; v.querySelector('.stgP').animate([{ clipPath: `inset(${Math.max(0, f.t)}px ${f.r}px ${Math.max(0, f.b)}px ${f.l}px round 28px)` }, { clipPath: 'inset(0 0 0 0 round 0px)' }], { duration: 760, easing: 'cubic-bezier(.65,0,.2,1)', fill: 'backwards' });
  }
  from = null;
}
