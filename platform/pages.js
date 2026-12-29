/* the scrolling pages: the books of a stage, and one book with its chapters */
import { RIGHTS, quiet, back, el, esc, num, hex, ICON, cat, book, jacket, cta, lastPage, plural, pagesText, chaptersText, emWidth } from './ui.js';
const SHELF = { bg: '#242220 #645443 #161514 #0B0A0A #DFA766 #E3983F'.split(' '), acc: '#EBB06C', ink: '#21170B' };

const read = (b, p) => `#read-${b.id}-${p}`;
const totals = b => `${chaptersText(b.chapters.length)} · ${pagesText(b.pages)}`;

/* page frame: same corners as the landing (logo right, current item left), the giant word, then the content over it */
function frame(root, { num, title, tags, desc, word = 'Library', cls = '' }) {
  const v = el(`<div class="pg ${cls}" style="--em:${emWidth(word).toFixed(3)}">
    <header class="pgTop"><a class="acct" href="#" aria-label="CompLab، الواجهة الرئيسية">${hex(ICON.chip)}<div><div class="num">CompLab</div><div class="lbl">مختبر الحاسوب</div></div></a>
      <div class="prod"><div class="row">${hex(`<b>${num}</b>`)}<div><h1 class="t">${esc(title)}</h1><div class="s">${tags}</div></div></div><p class="info">${desc}</p></div>${back()}</header>
    <div class="pgWord" dir="ltr" aria-hidden="true"><span>${word}</span></div>
    <main class="pgMain"></main>
    <footer class="pgFoot"><p>مصدر المحتوى الدراسي: الكتب المنهجية الصادرة عن وزارة التربية، المديرية العامة للتعليم المهني. العبارات التعريفية القصيرة وأغلفة العرض من إعداد CompLab.</p>${RIGHTS}</footer></div>`);
  root.append(v); return v.querySelector('.pgMain');
}

const volA = b => { const l = lastPage(b.id); return `${cta(read(b, l || 1), l ? `تابع من صفحة ${l}` : 'اقرأ الكتاب', 'sm')}<a class="lnk" href="#book-${b.id}">الفصول</a>`; };
const volume = (b, s) => { return `<article class="vol" style="--acc:${b.pal.acc};--accInk:${b.pal.ink}"><a class="volJ" href="${read(b, lastPage(b.id) || 1)}" data-b="${b.id}" aria-label="اقرأ ${esc(b.title)}، ${s}">${jacket(b)}</a>
        <div class="volT"><h3>${esc(b.title)}</h3><p>${totals(b)}</p><div class="volA">${volA(b)}</div></div></article>`; };

/* a kept page changes only its reading buttons, and only when the last page read has changed */
const fresh = (bs, fill) => { const mark = () => bs.map(b => lastPage(b.id)).join(); let was = mark(); return { wake() { const n = mark(); if (n !== was) { was = n; fill(); } } }; };

/* ---------- one stage's library: its books only, apart from its labs ---------- */
export function stageBooks(root, ctx, slug, k) {
  const s = cat.stages[k - 1], bs = cat.books.filter(b => b.stage === k); ctx.tint(SHELF);
  const m = frame(root, { num: k, title: 'مكتبة الكتب', tags: s, desc: `${plural(bs.length, 'كتاب', 'كتابان', 'كتب', 'كتابًا')} · ${pagesText(bs.reduce((t, b) => t + b.pages, 0))}`, cls: 'pgLib' });
  m.innerHTML = `<section class="shelf one"><div class="shelfR">${bs.map(b => volume(b, s)).join('')}</div></section>`;
  /* the reader and its engine are fetched in a quiet moment, and the book under the finger starts on its way at once */
  quiet(700).then(() => m.isConnected && import('./reader.js').then(r => r.warm())).catch(() => {});
  m.addEventListener('pointerdown', e => { const a = e.target.closest('.vol'); if (a) import('./reader.js').then(r => r.ahead(a.querySelector('.volJ').dataset.b)).catch(() => {}); }, { passive: true });
  return fresh(bs, () => m.querySelectorAll('.volA').forEach((x, i) => { x.innerHTML = volA(bs[i]); x.closest('.vol').querySelector('.volJ').href = read(bs[i], lastPage(bs[i].id) || 1); }));
}

/* ---------- one book ---------- */
export function bookPage(root, ctx, id, openCh) {
  const b = book(id); if (!b) return ctx.swap('stages');
  ctx.tint(b.pal);
  const m = frame(root, { num: b.stage, title: b.title, tags: `${b.stageName} · ${cat.branch}`, desc: `${totals(b)}<br>${b.edition}، ${b.year}`, word: b.word, cls: 'pgBook' });
  const act = () => { const l = lastPage(id); return `${cta(read(b, l || 1), l ? `تابع من صفحة ${l}` : 'ابدأ القراءة')}${l ? `<a class="lnk" href="${read(b, 1)}">من الغلاف</a>` : ''}`; };
  m.innerHTML = `<div class="bk"><div class="bkJ">${jacket(b, 'big')}<div class="bkA">${act()}</div></div>
    <div class="bkC"><h2>الفصول والمواضيع</h2>${b.chapters.map(c => `<details class="ch" ${c.n === (b.chapters.some(x => x.n === openCh) ? openCh : 1) ? 'open' : ''} id="ch-${b.id}-${c.n}"><summary><b>${c.n}</b><span>${esc(c.t)}</span><i>${c.p}–${c.e}</i></summary>
      <ul>${c.items.map(i => `<li class="k-${i.k}"><a href="${read(b, i.p)}"><em>${i.k === 'x' ? 'تمرين ' + num(i.n) : i.k === 'q' ? 'أسئلة' : num(i.n)}</em><span>${esc(i.t)}</span><i>${i.p}</i></a></li>`).join('')}</ul></details>`).join('')}</div></div>`;
  const c = openCh && m.querySelector(`#ch-${b.id}-${openCh}`); if (c) { root.scrollTop = Math.max(0, c.getBoundingClientRect().top - root.getBoundingClientRect().top - 90); }
  return fresh([b], () => { m.querySelector('.bkA').innerHTML = act(); });
}
