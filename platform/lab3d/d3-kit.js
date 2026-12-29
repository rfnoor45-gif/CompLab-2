/* what the third stage's models share: part records, solid blocks of a chip's plan, buses made of parallel lines, and small machines */
export * from './comp.js';
import { T, rrect, hole, slot, poly, V } from './comp.js';
const { PI, cos, sin, hypot } = Math, H = PI / 2;
export { H };
/* part records for one book: N makes a part, from() gives an existing shape this book's name, page and text */
export const book = K => ({
  N: (id, n, e, p, w, x, o, f, more) => ({ id, n, e, s: [K, p], w, x, o, f, ...more }),
  from: L => (src, id, n, e, p, w, x, more) => { const q = L.find(y => y.id === src); return { o: q.o, f: q.f, id, n, e, s: [K, p], w, x, ...more }; }
});
export const pick = (L, ids) => b => (Array.isArray(ids) ? ids : ids.split(' ')).forEach(i => L.find(p => p.id === i).f(b));
/* a block of a chip's plan: silicon foot, metal pads round it, coloured cap with its name */
export const cell = (b, m, w, d, t = '', { x = 0, y = 0, z = 0, h = 12, fg = '#fff', size = .5, tw = .88, th = 0, pads = true, lines = 0 } = {}) => b.at(x, y, z, k => {
  k.box('silicon', w, h * .42, d, 0, h * .21, 0, .5); k.box(m, w - 3, h * .58, d - 3, 0, h * .71, 0, 1);
  if (pads) { const nx = Math.max(2, Math.floor((w - 6) / 6)), nz = Math.max(1, Math.floor((d - 6) / 6)); for (let i = 0; i < nx; i++) for (const s of [-1, 1]) k.box('gold', 2.4, .5, 1.1, (i - (nx - 1) / 2) * 6, h * .42 + .2, s * (d / 2 - .8), .05); for (let i = 0; i < nz; i++) for (const s of [-1, 1]) k.box('gold', 1.1, .5, 2.4, s * (w / 2 - .8), h * .42 + .2, (i - (nz - 1) / 2) * 6, .05); }
  if (lines) for (let i = 1; i < lines; i++) k.box('hole', .5, .1, d - 6, (i / lines - .5) * (w - 3), h + .02, 0, 0);
  if (t) k.text(t, (w - 4) * tw, th || Math.min((d - 4) * .8, w * .5), 0, h + .06, 0, 'y', { fg, size, weight: 800 });
});
/* parallel conductors along a path of right-angled steps, arrow heads on the ends that have one */
export const bus = (b, m, pts, n = 4, gap = 2.6, { y = 2.4, r = .85, a = 0, z = 0, head = 1.5 } = {}) => {
  const W = Math.max(5, n * gap + 1.4), P = pts.map(p => [...p]), len = (i, j) => hypot(P[i][0] - P[j][0], P[i][1] - P[j][1]), dir = (p, q) => { const l = hypot(q[0] - p[0], q[1] - p[1]) || 1; return [(q[0] - p[0]) / l, (q[1] - p[1]) / l]; };
  /* a head never takes more than its share of a short run */
  const last = P.length - 1, whole = P.length === 2 && a && z ? .42 : .8, L = Math.min(W * .42 * head + 3, (a ? len(0, 1) : 1e9) * whole, (z ? len(last - 1, last) : 1e9) * whole);
  const arrow = (p, u) => b.at(p[0], y - 1.4, p[1], k => k.ex(m, poly([[0, 0], [-L, W * .5 + 2.6], [-L, -W * .5 - 2.6]]), 2.8, 0, 0, 0, 'y', .35), 0, -Math.atan2(u[1], u[0]));
  if (a) { const u = dir(P[0], P[1]); arrow(P[0], [-u[0], -u[1]]); P[0] = [P[0][0] + u[0] * (L - 1), P[0][1] + u[1] * (L - 1)]; }
  if (z) { const i = P.length - 1, u = dir(P[i - 1], P[i]); arrow(P[i], u); P[i] = [P[i][0] - u[0] * (L - 1), P[i][1] - u[1] * (L - 1)]; }
  const nr = P.slice(1).map((q, i) => { const u = dir(P[i], q); return [-u[1], u[0]]; });
  for (let j = 0; j < n; j++) { const o = (j - (n - 1) / 2) * gap, Q = P.map((p, i) => { const A = nr[i - 1], B = nr[i]; const v = A && B ? (Math.abs(A[0] * B[0] + A[1] * B[1]) > .9 ? A : [A[0] + B[0], A[1] + B[1]]) : A || B; return [p[0] + v[0] * o, p[1] + v[1] * o]; });
    for (let i = 0; i < Q.length - 1; i++) { const [p, q] = [Q[i], Q[i + 1]], l = hypot(q[0] - p[0], q[1] - p[1]); if (l < .05) continue; b.at((p[0] + q[0]) / 2, y, (p[1] + q[1]) / 2, k => k.box(m, l + r * 1.6, r * 1.6, r * 1.6, 0, 0, 0, .2), 0, -Math.atan2(q[1] - p[1], q[0] - p[0])); } }
};
/* a tag standing on the floor beside something */
export const tag = (b, t, w, d, x, z, { fg = '#22262b', m = 'paper', ry = 0, size = .66, y = 0 } = {}) => b.at(x, y, z, k => { k.box(m, w, 1.2, d, 0, .6, 0, .4); k.text(t, w * .92, d * .86, 0, 1.24, 0, 'y', { fg, size, weight: 800 }); }, 0, ry);
/* smooth wire through points; plug ends */
export const wire = (b, m, pts, r = 2, seg = 80) => b.tube(m, pts, r, seg, 12);
/* square-wave ribbon standing up: levels over time */
export const wave = (b, m, bits, u, hgt, { x = 0, z = 0, t = 5, y = 0, w = 3 } = {}) => { let px = x, on = 0; const v = l => y + w / 2 + l * hgt; bits.forEach((l, i) => { if (i && l !== on) b.box(m, w, hgt + w, t, px, y + w / 2 + hgt / 2, z, .4); b.box(m, u + w, w, t, px + u / 2, v(l), z, .4); on = l; px += u; }); };
/* ---------- small machines for whole networks, screens to +z ---------- */
export const pcSet = (b, { tone = 'light', t = '', m = '#1f56c4', kb = true } = {}) => { b.box(tone, 96, 22, 84, 0, 13, 0, 2); for (const x of [-1, 1]) b.box('rubber', 10, 2, 70, x * 36, 1, 0, .4); b.box('graphite', 40, 4, 1.4, -22, 17, 42, .4); b.box('ledGreen', 4, 2.4, 1.2, 38, 17, 42.2, .3); for (let i = 0; i < 5; i++) b.box('hole', 22, 1, .2, 20, 8 + i * 2.2, 42.05, 0); b.box('graphite', 34, 5, 28, 0, 26, -4, 1); b.box('graphite', 10, 14, 8, 0, 34, -8, 1); b.box('graphite', 98, 70, 9, 0, 74, 0, 2.4); b.text(t, 86, 58, 0, 75, 4.7, 'z', { bg: m, fg: '#fff', size: .36, weight: 800 }); if (kb) { b.box(tone, 90, 4, 28, 0, 3, 68, 1); for (let r = 0; r < 4; r++) for (let i = 0; i < 12; i++) b.box('graphite', 5.6, 1.8, 4.6, (i - 5.5) * 6.9, 5.6, 59 + r * 6, .4); } };
export const lapSet = (b, m = '#1f56c4', t = '') => { b.ex('graphite', rrect(110, 76, 5), 7, 0, 1, 0, 'y', 1); for (let r = 0; r < 4; r++) for (let i = 0; i < 12; i++) b.box('dark', 6.4, 1.6, 5.4, (i - 5.5) * 8, 8.6, -20 + r * 7, .4); b.box('dark', 28, .4, 17, 0, 8.2, 24, .1); b.at(0, 8, -37, k => { k.box('graphite', 110, 74, 4, 0, 38, 0, 1.4); k.text(t, 100, 62, 0, 39, 2.1, 'z', { bg: m, fg: '#fff', size: .3, weight: 800 }); }, -.24); };
export const prnSet = b => { b.box('light', 108, 44, 82, 0, 24, 0, 5); b.box('graphite', 100, 8, 60, 0, 49, -6, 2); b.at(0, 52, -30, k => k.box('paper', 66, 46, 1, 0, 20, 0, .1), -.3); b.box('hole', 74, 8, 1, 0, 30, 41.2, .2); b.box('paper', 64, .8, 42, 0, 27, 54, .1); b.box('ledGreen', 5, 2, 3, 42, 46.4, 32, .4); };
export const srvSet = (b, t = 'SERVER') => { b.box('graphite', 96, 190, 130, 0, 101, 0, 4); for (const x of [-1, 1]) for (const z of [-1, 1]) b.cyl('rubber', 8, 8, x * 36, 4, z * 52, 'y', 28); b.box('black', 86, 178, 4, 0, 102, 65, 1.4); for (let i = 0; i < 6; i++) { const y = 176 - i * 15; b.box('steel', 74, 12, 4, 0, y, 67, .8); b.box('dark', 44, 8, 2, -11, y, 69, .4); b.box(i % 2 ? 'ledAmber' : 'ledGreen', 4, 2, 1.4, 30, y + 2, 69.4, .3); } for (let i = 0; i < 9; i++) for (let j = 0; j < 7; j++) b.cyl('hole', 2.2, .2, -32 + i * 8, 24 + j * 7, 67.05, 'z', 10); b.text(t, 64, 11, 0, 84, 67.2, 'z', { fg: '#e6e9ec', weight: 800 }); };
export const hubSet = (b, t = 'HUB', { w = 130, m = 'dark', n = 8, h = 26, d = 90 } = {}) => { b.box(m, w, h, d, 0, h / 2 + 3, 0, 3); for (const x of [-1, 1]) for (const z of [-1, 1]) b.cyl('rubber', 5, 3, x * (w / 2 - 12), 1.5, z * (d / 2 - 12), 'y', 24); b.box('graphite', w - 8, h - 9, 1.4, 0, h / 2 + 3, d / 2, .4); for (let i = 0; i < n; i++) b.box(i % 3 ? 'ledGreen' : 'ledAmber', 5, 3, 1.6, (i - (n - 1) / 2) * (w - 24) / n, h / 2 + 5, d / 2 + 1, .4); b.text(t, w * .62, d * .24, 0, h + 3.1, 0, 'y', { fg: m === 'light' || m === 'beige' ? '#33383e' : '#e6e9ec', weight: 800 }); };
/* dish on a stand, opening along +z after tilt */
export const dish = (b, R, tilt = .6, m = 'white', mast = 60) => { b.lathe('dark', [[0, 0], [R * .5, 0], [R * .5, 5], [R * .12, 12], [R * .09, mast], [0, mast]], 0, 0, 0, 'y', 40); b.at(0, mast + 4, 0, k => { const P = []; for (let i = 0; i <= 14; i++) { const r = R * i / 14; P.push([r, r * r / (R * 1.9)]); } k.lathe(m, [...P.map(([r, y]) => [r, y - 2.2]), ...[...P].reverse()], 0, 0, 0, 'z', 72); k.cyl('steel', R * .1, 8, 0, 0, -5, 'z', 30); for (let i = 0; i < 3; i++) { const a = i / 3 * PI * 2 + H; k.tube('steel', [[R * .93 * cos(a), R * .93 * sin(a), R * .46], [R * .08 * cos(a), R * .08 * sin(a), R * .86]], R * .017, 8, 8); } k.lathe('dark', [[0, 0], [R * .1, 0], [R * .12, R * .06], [R * .06, R * .2], [0, R * .2]], 0, 0, R * .78, 'z', 32); }, -tilt); };
/* lattice mast */
export const mast = (b, hgt, w = 34, m = 'steel') => { const n = Math.round(hgt / w), f = i => w / 2 * (1 - .62 * i / n); for (let i = 0; i < n; i++) { const y0 = hgt * i / n, y1 = hgt * (i + 1) / n, r0 = f(i), r1 = f(i + 1), C = r => [[r, r], [-r, r], [-r, -r], [r, -r]]; for (let c = 0; c < 4; c++) { const p = C(r0)[c], q = C(r1)[c], u = C(r1)[(c + 1) % 4], v = C(r0)[(c + 1) % 4]; b.tube(m, [[p[0], y0, p[1]], [q[0], y1, q[1]]], 1.5, 2, 8); b.tube(m, [[p[0], y0, p[1]], [u[0], y1, u[1]]], .9, 2, 6); b.tube(m, [[q[0], y1, q[1]], [u[0], y1, u[1]]], .9, 2, 6); if (!i) b.tube(m, [[p[0], y0, p[1]], [v[0], y0, v[1]]], 1.2, 2, 6); } } };
/* arcs of a radio signal */
export const rays = (b, x, y, z, m = 'cyan', n = 3, s = 11, ry = 0) => b.at(x, y, z, k => { for (let i = 1; i <= n; i++) { const P = []; for (let j = 0; j <= 24; j++) { const a = -.75 + j / 24 * 1.5; P.push([i * s * sin(a), i * s * cos(a), 0]); } k.tube(m, P, s * .1, 40, 8); } }, 0, ry);
/* dashed beam between two points */
export const beam = (b, m, p, q, n = 14, r = 1.8) => { const A = V(...p), B = V(...q), d = B.clone().sub(A); for (let i = 0; i < n; i++) b.tube(m, [A.clone().addScaledVector(d, (i + .12) / n), A.clone().addScaledVector(d, (i + .72) / n)], r, 2, 10); };
/* square flat plug with eight contacts, contacts forward along +z */
export const plug45 = (b, m = 'jacketGrey') => { b.box('glass', 11.7, 8, 21, 0, 0, 0, .6); for (let i = 0; i < 8; i++) b.box('gold', .5, 3, 6, (i - 3.5) * 1.02, 3, 6.5, .05); b.box('glass', 6, 1.2, 15, 0, -5, 0, .3); b.box(m, 12.5, 9, 16, 0, 0, -16, 2); };
export { T };
