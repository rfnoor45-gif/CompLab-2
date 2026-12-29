/* the insides of closed devices: hollow cases with a lid that lifts, and the boards, power circuits, batteries and drives they hold */
import { LITE } from './kit.js';
import { rrect, hole, slot, poly, chip, smd, ecap, fan, heatsink, dimmSlot, pcb, traces, parts, wires } from './comp.js';
const { PI, cos, sin } = Math, H = PI / 2;
/* openings are given where they sit on the device: [x, y, width, height] or a round one [x, y, radius] */
const plate = (w, h, cy, L, r = 1) => { const s = rrect(w, h, r); L.forEach(q => s.holes.push(q.length === 3 ? hole(q[0], q[1] - cy, q[2]) : slot(q[0], q[1] - cy, q[2], q[3]))); return s; };
/* an open box: floor, two sides, front and back. y: height of its underside */
export const tray = (b, w, h, d, m, { y = 3, t = 2.4, front = [], back = [], fm = m, bm = m, vents = 0 } = {}) => {
  const hw = h - t, cy = y + hw / 2, side = rrect(d - 2 * t, hw, .4); for (let i = 0; i < vents; i++) side.holes.push(slot((i - (vents - 1) / 2) * d * .055, 1, 2.4, hw * .5));
  b.box(m, w, t, d, 0, y + t / 2, 0, .8);
  for (const s of [-1, 1]) b.ex(m, side, t, s > 0 ? w / 2 - t : -w / 2, cy, 0, 'x', .2);
  b.ex(fm, plate(w, hw, cy, front), t, 0, cy, d / 2 - t, 'z', .2); b.ex(bm, plate(w, hw, cy, back), t, 0, cy, -d / 2, 'z', .2);
};
export const lid = (b, w, h, d, m, { y = 3, t = 2.4, r = 3 } = {}) => b.ex(m, rrect(w, d, r), t, 0, y + h - t, 0, 'y', .7);
/* the same with rounded corners: a ring wall on a floor */
export const bowl = (b, w, h, d, r, m, { y = 3, t = 2.4, floor = m } = {}) => { const s = rrect(w, d, r); s.holes.push(rrect(w - 2 * t, d - 2 * t, Math.max(.5, r - t))); b.ex(m, s, h, 0, y, 0, 'y', .4); b.ex(floor, rrect(w - 1, d - 1, r - .5), t, 0, y, 0, 'y', .3); };
/* circuit board, top face at y = 0, on brass posts */
export const board = (b, w, d, { m = 'pcb', tr = 'trace', seed = 7, n = 46, lines = 46, keep = [], name = '', post = 4, shape = null } = {}) => {
  const s = shape || rrect(w, d, 2); if (!shape) for (const x of [-1, 1]) for (const z of [-1, 1]) s.holes.push(hole(x * (w / 2 - 4), z * (d / 2 - 4), 1.7));
  pcb(b, s, { m }); traces(b, tr, w - 10, d - 10, lines, seed, { block: keep }); parts(b, w - 12, d - 12, LITE ? Math.round(n * .4) : n, seed + 4, keep);
  for (const x of [-1, 1]) for (const z of [-1, 1]) { b.cyl('brass', 2.6, post, x * (w / 2 - 4), -1.6 - post / 2, z * (d / 2 - 4), 'y', 6); b.cyl('chrome', 2.8, 1, x * (w / 2 - 4), .5, z * (d / 2 - 4), 'y', 18); }
  if (name) b.text(name, w * .3, 5, -w * .5 + w * .19 + 6, .06, d / 2 - 5, 'y', { fg: '#d5eadd' });
};
/* [x, z, width, depth, text, kind] */
export const ics = (b, L) => L.forEach(([x, z, w, d, text = '', kind = 'qfp']) => b.at(x, 0, z, k => chip(k, w, d, kind === 'so' ? 3 : 2, { text, kind, pitch: kind === 'so' ? 2 : LITE ? 1.5 : 1 })));
export const blocks = L => L.map(([x, z, w, d]) => [x, z, w + 7, d + 7]);
/* isolating transformers behind a row of ports */
export const magnet = (b, x, z, w = 18, d = 9) => { b.box('black', w, 5.4, d, x, 3.2, z, .5); const n = Math.floor(w / 2.4); for (let i = 0; i < n; i++) for (const s of [-1, 1]) b.box('tin', .8, 2.4, 2, x + (i - (n - 1) / 2) * 2.2, 1.2, z + s * (d / 2 + .8), .1); };
export const crystal = (b, x, z) => { b.ex('chrome', rrect(11, 4.4, 2.2), 3.8, x, .3, z, 'y', .5); b.text('25.000', 8, 2.6, x, 4.16, z, 'y', { fg: '#3a3f45' }); };
export const coil = (b, x, z, R = 7, y = 0) => { b.torus('ferrite', R, R * .34, x, y + R * .42, z, 'y', 40, 10); for (let i = 0; i < 16; i++) { const a = i / 16 * PI * 2; b.at(x + R * cos(a), y + R * .42, z + R * sin(a), k => k.torus('copper', R * .42, .7, 0, 0, 0, 'x', 18, 6), 0, H - a); } };
/* transformer: iron core with a yellow winding */
export const trafo = (b, x, y, z, w = 30, d = 26, h = 28) => b.at(x, y, z, k => { for (let i = 0; i < 9; i++) { const q = (i - 4) * d * .068; k.box(i % 2 ? 'dark' : 'steel', w, h * .2, d * .066, 0, h * .1, q, .1); k.box(i % 2 ? 'dark' : 'steel', w, h * .2, d * .066, 0, h * .9, q, .1); for (const s of [-1, 1]) k.box(i % 2 ? 'dark' : 'steel', w * .17, h * .62, d * .066, s * w * .415, h / 2, q, .1); } k.box('yellow', w * .6, h * .56, d, 0, h / 2, 0, 2); k.box('wRed', w * .5, h * .12, d + .5, 0, h * .56, 0, .5); });
/* power circuit of a small device: smoothing capacitors, coil, regulator on its cooling plate, diodes */
export const feed = (b, x, z, ry = 0) => b.at(x, 0, z, k => {
  ecap(k, -13, -7, 5, 15, 'blue'); ecap(k, -13, 6, 5, 15, 'black'); coil(k, 1, 6, 5.4); ecap(k, 1, -8, 3.6, 10, 'black');
  k.box('alu', 14, 15, 1.6, 15, 7.6, -7, .3); for (let i = 0; i < 5; i++) k.box('alu', 1, 15, 5, 9.4 + i * 2.8, 7.6, -10, .2); k.box('black', 10, 9, 4, 15, 6.4, -4.2, .4); k.box('tin', 10, 5, 1, 15, 13, -5.6, .2); for (const s of [-1, 0, 1]) k.box('tin', .9, 5, .7, 15 + s * 2.5, 1.4, -4, .1);
  for (const q of [4, 10]) { k.cyl('black', 1.7, 6, 15, 2, q, 'x', 20); k.cyl('white', 1.76, 1, 17, 2, q, 'x', 20); k.cyl('tin', .4, 13, 15, 2, q, 'x', 8); }
}, 0, ry);
/* sealed battery with its two terminals */
export const battery = (b, w, h, d, x = 0, y = 0, z = 0, text = '12V') => b.at(x, y, z, k => { k.box('graphite', w, h, d, 0, h / 2, 0, 2.4); k.box('dark', w - 5, 3, d - 5, 0, h + .6, 0, .8); for (const [s, m] of [[-1, 'red'], [1, 'black']]) { k.box(m, w * .15, 4, w * .15, s * w * .28, h + 3, d * .32, .6); k.box('brass', w * .06, 5, 1, s * w * .28, h + 6.4, d * .32, .1); } k.box('blue', w + .3, h * .4, d * .7, 0, h * .52, 0, .2); k.text(text, d * .6, h * .3, w / 2 + .3, h * .52, 0, 'x', { fg: '#fff', weight: 800 }); });
/* ---------- the inside of a power supply, 150 x 86 x 140, floor at y = 0, drawn part by part ---------- */
const PB = 8;
export const PWR = {
  cover: b => { b.box('galv', 152, 1.2, 141, 0, 86.6, 0, .2); const s = rrect(140, 80, 1); for (let i = 0; i < 9; i++) for (let j = 0; j < 4; j++) s.holes.push(slot(-36 + i * 9, -22 + j * 15, 3, 11)); for (const q of [-1, 1]) b.ex('galv', s, 1, q > 0 ? 75 : -76, 46, 0, 'x', .1); },
  trafo: b => { trafo(b, 6, PB, 26, 38, 34, 35); trafo(b, 8, PB, -18, 20, 18, 18); coil(b, -52, 42, 10, PB); },
  caps: b => b.at(0, PB, 0, k => { ecap(k, 58, 16, 11, 36, 'blue'); ecap(k, 58, 42, 11, 36, 'blue'); for (const [x, z, m] of [[-62, 12, 'black'], [-48, 12, 'black'], [-62, -2, 'purple'], [-48, -2, 'purple']]) ecap(k, x, z, 5.4, 22, m); }),
  sinks: b => { for (const s of [-1, 1]) b.at(s > 0 ? 36 : -25, PB, 18, k => { k.box('alu', 3, 48, 78, 0, 24.4, 0, .4); for (let i = 0; i < 8; i++) k.box('alu', 10, 2, 78, s * 5, 20 + i * 3.6, 0, .3); for (let i = 0; i < 3; i++) k.at(-s * 3.6, 0, -24 + i * 24, q => { q.box('black', 4.4, 15, 14, 0, 14, 0, .5); q.cyl('chrome', 2.4, 1, -s * 2.4, 19, 0, 'x', 16); for (const u of [-1, 0, 1]) q.box('tin', .8, 8, 1.2, 0, 3, u * 4, .1); }); }); },
  board: b => { b.at(4, PB, 7, k => { board(k, 136, 116, { m: 'pcbRed', tr: 'traceRed', seed: 11, n: 60, lines: 44, post: 5, keep: [[2, 19, 44, 40]] }); ics(k, [[-18, -40, 20, 7, '', 'so'], [10, -44, 11, 7, '', 'so']]); k.at(52, 0, -38, q => { q.cyl('glass', 2.8, 18, 0, 4.4, 0, 'x', 24); for (const s of [-1, 1]) q.cyl('chrome', 3.1, 5, s * 8, 4.4, 0, 'x', 24); }); for (let i = 0; i < 4; i++) { k.cyl('black', 2.2, 7, 54, 3, -20 + i * 6, 'x', 20); k.cyl('white', 2.26, 1.2, 56.4, 3, -20 + i * 6, 'x', 20); } }); wires(b, ['wBrown', 'wBlue', 'wGreen'], [[47, 58, -58], [50, 44, -50], [56, 20, -44], [58, PB, -40]], 1.1); }
};
/* ---------- the inside of a server tower: board, processors, memory, disks and power unit. x: towards the open side ---------- */
export const SERVE = {
  /* stands on the far wall facing +x: the board's own x runs down, its z runs to the front */
  board: (b, w, h, d) => b.at(-w / 2 + 12, h * .56, -d * .08, q => {
    const L = d * .66, T = h * .62; board(q, T, L, { seed: 23, n: 60, lines: 70, keep: [[-T * .22, -L * .16, 90, 90], [T * .16, -L * .16, 90, 90], [-T * .02, L * .26, T * .7, 70]] });
    for (const x of [-T * .22, T * .16]) q.at(x, 0, -L * .16, u => { const a = Math.min(66, T * .3); u.box('white', a, 5, a, 0, 2.5, 0, .8); heatsink(u, a, a, a * .55, 15, { base: a * .13 }); });
    for (let i = 0; i < 6; i++) q.at(-T * .02, 0, L * (.14 + i * .055), v => { dimmSlot(v, T * .5, 'black'); v.box('pcb', T * .47, 28, 1.3, 0, 18, 0, .2); for (let j = 0; j < 8; j++) v.box('chip', T * .04, 12, 3, (j - 3.5) * T * .056, 19, 0, .2); });
    for (let i = 0; i < 3; i++) q.box(i ? 'white' : 'blue', 8, 10, L * .4, T * (.34 + i * .05), 5, -L * .2, .6); ics(q, [[T * .4, L * .3, 26, 26, 'CHIPSET', 'bga']]);
  }, 0, 0, -H),
  power: (b, w, h, d) => b.at(0, 14, -d * .3, k => { const W = w * .74, T = h * .2, D = d * .32; k.box('galv', W, T, D, 0, T / 2, 0, 1); k.at(0, T / 2, -D / 2 - 1, q => { q.ring('black', T * .4, T * .34, 1.4, 0, 0, 0, 'z', 48); for (let i = 1; i < 4; i++) q.ring('chrome', T * .1 * i, T * .1 * i - .9, 1, 0, 0, 0, 'z', 40); }); for (let i = 0; i < 10; i++) k.box('hole', .2, T * .6, 2.4, W / 2 + .05, T / 2, (i - 4.5) * D * .08, 0); k.text('POWER SUPPLY', D * .7, T * .16, W / 2 + .2, T * .9, 0, 'x', { fg: '#23272c', weight: 800 }); }),
  disks: (b, w, h, d, n = 6, y0 = .34, step = 34) => b.at(0, h / 2 + 8, d * .33, k => { const top = h * .39; for (let i = 0; i < n; i++) k.at(0, top - i * step - 4, 0, q => { q.box('alu', w * .72, step * .6, d * .28, 0, 0, 0, 1); q.box('pcb', w * .66, 1.4, d * .24, 0, -step * .33, 0, .1); q.text('HARD DISK', d * .2, step * .3, w * .36 + .1, 0, 0, 'x', { fg: '#33373c', weight: 800 }); }); for (const s of [-1, 1]) for (const z of [-.13, .13]) k.box('steel', 2, n * step, 10, s * w * .385, top - (n - 1) * step / 2 - 4, z * d, .3); })
};
