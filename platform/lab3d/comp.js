/* reusable electronic pieces. Convention: a piece sits on y = 0; connectors open towards +z with their face at z = 0 */
import { T, rrect, hole, slot, poly, rnd, V } from './kit.js';
const { PI, cos, sin } = Math;

/* chip packages: legs on four sides (qfp), on two sides (so), under-ball (bga), or folded under a socket (plcc) */
export function chip(b, w, d, h, { kind = 'qfp', n = 0, text = '', pitch = .8, body = 'chip', fg = '#b9bdc2', dot = true } = {}) {
  const y0 = kind === 'bga' ? .5 : .25;
  b.box(body, w, h, d, 0, y0 + h / 2, 0, .18);
  if (kind === 'bga') { b.box('pcb', w + 3, .5, d + 3, 0, .25, 0, .05); }
  else {
    const side = (len, off, turn) => { const c = n || Math.floor((len - 1.6) / pitch); b.at(0, 0, 0, k => { for (let i = 0; i < c; i++) { const x = (i - (c - 1) / 2) * ((len - 1.6) / Math.max(1, c - 1 || 1)), t = Math.min(.42, pitch * .55); k.box('tin', t, .14, .7, x, y0 + h * .45, off + .3, .03); k.box('tin', t, h * .5 + .1, .14, x, y0 + h * .22, off + .68, .03); k.box('tin', t, .14, .75, x, .09, off + 1, .03); } }, 0, turn); };
    side(w, d / 2, 0); side(w, d / 2, PI); if (kind !== 'so') { side(d, w / 2, PI / 2); side(d, w / 2, -PI / 2); }
  }
  if (dot) b.cyl('hole', Math.min(.6, w * .06), .02, -w / 2 + w * .12, y0 + h + .005, -d / 2 + d * .12, 'y', 24);
  if (text) b.text(text, w * .84, d * .5, 0, y0 + h + .02, d * .02, 'y', { fg, size: .62, weight: 600 });
}
export const smd = (b, kind, x, z, turn = 0) => b.at(x, 0, z, k => kind === 'c' ? (k.box('brown', 1.1, .6, .9, 0, .3, 0, .06), k.box('tin', .32, .64, .94, -.62, .32, 0, .05), k.box('tin', .32, .64, .94, .62, .32, 0, .05)) : (k.box('black', 1.1, .4, .9, 0, .2, 0, .04), k.box('tin', .3, .42, .92, -.62, .21, 0, .04), k.box('tin', .3, .42, .92, .62, .21, 0, .04)), 0, turn);
export function ecap(b, x, z, r, h, col = 'black') { b.at(x, 0, z, k => { k.cyl('black', r * 1.02, .8, 0, .4, 0); k.lathe(col, [[r, .8], [r, h * .12], [r * .93, h * .15], [r, h * .18], [r, h - .3], [r - .3, h]], 0, 0, 0, 'y', 48); k.cyl('alu', r - .3, .05, 0, h, 0, 'y', 48); k.box('hole', r * 1.3, .04, .16, 0, h + .02, 0, 0); k.box('hole', .16, .04, r * 1.3, 0, h + .02, 0, 0); }); }

export function fan(b, size, depth, { frame = 'black', blades = 'graphite', n = 7, hub = .34, onlyRotor = false, onlyFrame = false, label = '' } = {}) {
  /* axis along y, centred; air opening on top */
  const R = size / 2 - 2.2, H = depth, hr = size * hub / 2;
  if (!onlyRotor) {
    const s = rrect(size, size, size * .07); s.holes.push(hole(0, 0, R + .6)); const o = size / 2 - size * .055; for (const a of [-1, 1]) for (const c of [-1, 1]) s.holes.push(hole(a * o, c * o, size * .026));
    b.ex(frame, s, 3, 0, H / 2 - 3, 0, 'y', .35, 40); b.ex(frame, s, 3, 0, -H / 2, 0, 'y', .35, 40);
    b.lathe(frame, [[R + .6, -H / 2 + 1], [R + 2, -H / 2 + 1], [R + 2, H / 2 - 1], [R + .6, H / 2 - 1], [R + .6, -H / 2 + 1]], 0, 0, 0, 'y', 72);
    for (let i = 0; i < 4; i++) b.at(0, 0, 0, k => k.box(frame, R - hr * .8, 2, 3, (R + hr) / 2, -H / 2 + 1.6, 0, .3), 0, i * PI / 2 + .5); b.cyl(frame, hr * .98, 2.6, 0, -H / 2 + 1.4, 0, 'y', 48);
  }
  if (!onlyFrame) {
    b.lathe(blades, [[0, H * .3], [hr - 1.2, H * .3], [hr, H * .3 - 1.2], [hr, -H * .28], [0, -H * .28]], 0, 0, 0, 'y', 56);
    b.cyl('paper', hr * .78, .06, 0, H * .3 + .03, 0, 'y', 56); if (label) b.text(label, hr * 1.35, hr * .8, 0, H * .3 + .08, 0, 'y', { fg: '#23262a', size: .55 });
    for (let i = 0; i < n; i++) { /* twisted, cambered blades */
      const P = [], N = [], A = 10, Q = 14, th = .55, pt = (u, v, s) => { const r = hr - .4 + u * (R - hr), a0 = i / n * PI * 2 + u * .42, sw = (2 * PI / n) * .86, a = a0 + (v - .5) * sw, pitch = .62 - u * .25, y = (v - .5) * -sw * r * Math.tan(pitch) * .62 + sin(v * PI) * .9 + s * th / 2; return [r * cos(a), Math.max(-H * .4, Math.min(H * .4, y)), -r * sin(a)]; };
      const face = (f, s) => { for (let u = 0; u < A; u++) for (let v = 0; v < Q; v++) { const p = [f(u / A, v / Q), f((u + 1) / A, v / Q), f((u + 1) / A, (v + 1) / Q), f(u / A, (v + 1) / Q)], a = V(...p[1]).sub(V(...p[0])), c = V(...p[3]).sub(V(...p[0])), nn = a.cross(c).normalize(); if (nn.y * s < 0) nn.negate(); const o = s > 0 ? [0, 1, 2, 0, 2, 3] : [0, 2, 1, 0, 3, 2]; for (const j of o) { P.push(...p[j]); N.push(nn.x, nn.y, nn.z); } } };
      face((u, v) => pt(u, v, 1), 1); face((u, v) => pt(u, v, -1), -1);
      const edge = (f, g, m) => { for (let q = 0; q < m; q++) { const p = [f(q / m), f((q + 1) / m), g((q + 1) / m), g(q / m)], nn = V(...p[1]).sub(V(...p[0])).cross(V(...p[3]).sub(V(...p[0]))).normalize(); for (const j of [0, 1, 2, 0, 2, 3, 0, 2, 1, 0, 3, 2]) { P.push(...p[j]); N.push(nn.x, nn.y, nn.z); } } };
      edge(v => pt(1, v, 1), v => pt(1, v, -1), Q); edge(u => pt(u, 0, 1), u => pt(u, 0, -1), A); edge(u => pt(u, 1, 1), u => pt(u, 1, -1), A);
      const g = new T.BufferGeometry(); g.setAttribute('position', new T.BufferAttribute(new Float32Array(P), 3)); g.setAttribute('normal', new T.BufferAttribute(new Float32Array(N), 3)); b.put(blades, g);
    }
  }
}
export const guard = (b, R, z, m = 'chrome') => { for (const k of [.28, .5, .72, .94]) b.torus(m, R * k, .75, 0, 0, z, 'z', 72, 8); for (let i = 0; i < 4; i++) b.at(0, 0, z, q => q.cyl(m, .8, R * 2.02, 0, 0, -.9, 'x', 10), 0, 0, i * PI / 4 + PI / 4); };

/* ---------- ports (open towards +z) ---------- */
export function rj45(b, { leds = true, shell = 'steel', n = 8, w = 15.8, h = 13.4, d = 16, jack = 11.8 } = {}) {
  const s = rrect(w, h, .5), jh = 7.4, y = -.6; s.holes.push(poly([[-jack / 2, y - jh / 2], [-jack / 2, y + jh / 2 - 1.4], [-3.2, y + jh / 2 - 1.4], [-3.2, y + jh / 2 + 1], [3.2, y + jh / 2 + 1], [3.2, y + jh / 2 - 1.4], [jack / 2, y + jh / 2 - 1.4], [jack / 2, y - jh / 2]].reverse()));
  b.ex(shell, s, d - 1.5, 0, h / 2, -d + 1.5, 'z', .2); b.box('black', w - 1, h - 1, 1.6, 0, h / 2, -d + .9, .1); b.box('black', jack, .8, d - 3, 0, h / 2 + y - jh / 2 + .35, -d / 2, .05);
  for (let i = 0; i < n; i++) b.at((i - (n - 1) / 2) * 1.02, h / 2 + y + 1.2, -6.5, k => k.box('gold', .42, .3, 9, 0, 0, 0, .06), .42);
  if (leds) { b.box('ledGreen', 2.4, 1.6, .5, -w / 2 + 2, h - 1.6, .1, .2); b.box('ledAmber', 2.4, 1.6, .5, w / 2 - 2, h - 1.6, .1, .2); }
}
export function usb(b, { tongue = 'white', shell = 'steel', d = 14 } = {}) { const s = rrect(13.2, 5.8, .5); s.holes.push(rrect(12, 4.6, .3)); b.ex(shell, s, d, 0, 2.9, -d, 'z', .12); b.box('black', 12.2, 4.8, .8, 0, 2.9, -d + .6, .05); b.box(tongue, 11, 1.7, d - 2, 0, 3.8, -d / 2 - .6, .12); for (let i = 0; i < 4; i++) b.box('gold', 1, .16, d - 5, (i - 1.5) * 2.5, 2.92, -d / 2 - .4, .03); }
const dsh = (w, h, r = 2) => { const k = h * .1763; const s = new T.Shape(), a = w / 2, y = h / 2; s.moveTo(-a + r, y); s.lineTo(a - r, y); s.quadraticCurveTo(a, y, a - .5, y - r); s.lineTo(a - k - .4, -y + r); s.quadraticCurveTo(a - k - .7, -y, a - k - r, -y); s.lineTo(-a + k + r, -y); s.quadraticCurveTo(-a + k + .7, -y, -a + k + .4, -y + r); s.lineTo(-a + .5, y - r); s.quadraticCurveTo(-a, y, -a + r, y); return s; };
/* D-sub: rows of pin counts from the top; colour is the insert */
export function dsub(b, rows, { insert = 'black', male = false, pitch = 2.77, w = 0, nuts = true, h = 8.4, plate = true } = {}) {
  const W = w || Math.max(...rows) * pitch + 3.4, H = 12.6; if (plate) { const p = rrect(W + 15, H, 1.2); b.ex('steel', p, .9, 0, H / 2, -1.2, 'z', .15); }
  const ring = dsh(W, h); ring.holes.push(dsh(W - 1.1, h - 1.1)); b.ex('chrome', ring, male ? 6 : 6, 0, H / 2, -.6, 'z', .1); b.ex(insert, dsh(W - 1.2, h - 1.2), male ? 1.4 : 5.4, 0, H / 2, -.6, 'z', .1); b.box('black', W + 2, H - 1, 9, 0, H / 2, -5.7, .4);
  const dy = rows.length > 2 ? 1.98 : 2.84; rows.forEach((n, r) => { for (let i = 0; i < n; i++) { const x = (i - (n - 1) / 2) * pitch + (rows.length > 2 && r === 1 ? -pitch / 4 : 0), y = H / 2 + ((rows.length - 1) / 2 - r) * dy; male ? b.lathe('gold', [[0, 5.2], [.35, 4.9], [.5, 4.4], [.5, 0]], x, y, .6, 'z', 14) : b.ring('gold', .68, .42, .1, x, y, 4.86, 'z', 16) && b.cyl('hole', .43, .04, x, y, 4.84, 'z', 14); } });
  if (nuts) for (const s of [-1, 1]) { const x = s * (W / 2 + 4.4); b.cyl('steel', 2.7, 4.6, x, H / 2, 2, 'z', 6); b.cyl('hole', 1.3, .06, x, H / 2, 4.32, 'z', 20); b.ring('steel', 1.75, 1.3, .1, x, H / 2, 4.33, 'z', 20); }
}
export function minidin(b, col) { b.box('black', 14, 13, 12, 0, 6.5, -7, .5); b.box('steel', 14.4, .5, 12, 0, 13.2, -7, .1); b.ring(col, 6.4, 4.6, 2.4, 0, 6.5, 0, 'z', 48); b.ring('steel', 4.7, 4.3, 5, 0, 6.5, -1.6, 'z', 48); b.cyl(col, 4.3, 1, 0, 6.5, -3.2, 'z', 40); b.box('hole', 1.5, .9, .08, 0, 4.9, -2.66, 0); for (const [x, y] of [[-1.7, 9], [1.7, 9], [-3, 7.2], [3, 7.2], [-1.2, 6.2], [1.2, 6.2]]) b.cyl('hole', .5, .08, x, y - .5, -2.66, 'z', 14); }
export function jack(b, col, r = 5.2) { b.box('black', 11.6, 12, 13, 0, 6, -7.4, .4); b.lathe(col, [[1.85, -5], [1.85, .9], [r - .5, .9], [r, .4], [r, -1.4]], 0, 6, 0, 'z', 48); b.ring('steel', 1.95, 1.7, 5, 0, 6, -1.8, 'z', 32); b.cyl('hole', 1.75, .1, 0, 6, -4.2, 'z', 28); }

/* ---------- board parts ---------- */
export function edgeSlot(b, len, { w = 8.4, h = 11, col = 'white', key = [.72], pins = 0 } = {}) {
  /* lies along x */
  b.box(col, len, 1.6, w, 0, .8, 0, .15); for (const s of [-1, 1]) { b.box(col, len, h, w / 2 - 1, 0, h / 2, s * (w / 4 + .5), .3); } for (const s of [-1, 1]) b.box(col, 3, h, w, s * (len / 2 - 1.5), h / 2, 0, .3);
  for (const k of key) b.box(col, 1.9, h - .4, 2.2, -len / 2 + len * k, (h - .4) / 2, 0, .05); const n = pins || Math.floor((len - 7) / 1.27);
  for (let i = 0; i < n; i++) { const x = -len / 2 + 3.6 + i * ((len - 7.2) / (n - 1)); if (key.some(k => Math.abs(x + len / 2 - len * k) < 1.3)) continue; for (const s of [-1, 1]) b.at(x, h * .55, s * .85, q => q.box('gold', .62, h * .72, .2, 0, 0, 0, .04), s * -.05); }
}
export function dimmSlot(b, len = 141, col = 'black', clip = 'white') { /* along x */
  b.box(col, len, 2, 6.4, 0, 1, 0, .2); for (const s of [-1, 1]) b.box(col, len, 6.4, 2, 0, 3.2, s * 2.2, .25); for (const s of [-1, 1]) { b.box(col, 5, 10, 7.6, s * (len / 2 + 1.5), 5, 0, .5); b.at(s * (len / 2 + 3), 7, 0, k => { k.box(clip, 2.4, 13, 5.4, 0, 3, 0, .5); k.box(clip, 4.6, 2, 5.4, s * 1.4, 9, 0, .5); }, 0, 0, s * -.22); } b.box(col, 1.6, 5.6, 2.4, -2.4, 2.8, 0, .05);
  for (let i = 0; i < 92; i++) { const x = -64.8 + i * 1.424; if (Math.abs(x + 2.4) < 1.2) continue; for (const s of [-1, 1]) b.box('gold', .7, 4, .18, x, 4, s * 1.06, .03); }
}
export function pinHeader(b, nx, nz, { p = 2.54, h = 8.5, shroud = null, sw = 0, sd = 0, key = true, skip = [] } = {}) { /* along x */
  const L = nx * p, D = nz * p; if (shroud) { const W = sw || L + 7.6, Q = sd || 9; b.box(shroud, W, 1.8, Q, 0, .9, 0, .2); const s = 1.2; b.box(shroud, W, 9, s, 0, 4.5, -Q / 2 + s / 2, .2); key ? (b.box(shroud, (W - 5) / 2, 9, s, -(W + 5) / 4, 4.5, Q / 2 - s / 2, .2), b.box(shroud, (W - 5) / 2, 9, s, (W + 5) / 4, 4.5, Q / 2 - s / 2, .2)) : b.box(shroud, W, 9, s, 0, 4.5, Q / 2 - s / 2, .2); for (const e of [-1, 1]) b.box(shroud, s, 9, Q, e * (W / 2 - s / 2), 4.5, 0, .2); } else b.box('black', L - .1, 2.4, D - .1, 0, 1.2, 0, .3);
  for (let i = 0; i < nx; i++) for (let j = 0; j < nz; j++) { if (skip.includes(j * nx + i)) continue; b.box('gold', .64, h, .64, (i - (nx - 1) / 2) * p, h / 2, (j - (nz - 1) / 2) * p, .12); }
}
export const jumper = (b, col = 'blue') => { b.box(col, 4.9, 6, 2.4, 0, 3, 0, .35); b.box('hole', .9, .06, .9, -1.27, 6.01, 0, 0); b.box('hole', .9, .06, .9, 1.27, 6.01, 0, 0); b.box('copper', 3.4, .8, 1, 0, 5.2, 0, .1); };
/* square-pin power connectors: header on a board (socket) or on a cable (plug) */
export function molex(b, nx, nz, { p = 4.2, h = 12.8, col = 'white', plug = false } = {}) { /* along x */
  const W = nx * p + 1.4, D = nz * p + 1.4; if (!plug) { b.box(col, W, 2, D, 0, 1, 0, .2); for (const s of [-1, 1]) { b.box(col, W, h, .8, 0, h / 2, s * (D / 2 - .4), .15); b.box(col, .8, h, D, s * (W / 2 - .4), h / 2, 0, .15); } for (let i = 1; i < nx; i++) b.box(col, .6, h - 3, D - 1, -W / 2 + .7 + i * p, h / 2 - 1, 0, .05); if (nz > 1) b.box(col, W - 1, h - 3, .6, 0, h / 2 - 1, 0, .05); b.box(col, 5, h * .7, 1.8, 0, h * .35, D / 2 + .8, .3); for (let i = 0; i < nx; i++) for (let j = 0; j < nz; j++) b.box('gold', 1.05, h - 2, 1.05, (i - (nx - 1) / 2) * p, h / 2 - .5, (j - (nz - 1) / 2) * p, .2); }
  else { b.box(col, W - 2, 4, D - 2, 0, 2, 0, .3); for (let i = 0; i < nx; i++) for (let j = 0; j < nz; j++) { const x = (i - (nx - 1) / 2) * p, z = (j - (nz - 1) / 2) * p, s = rrect(p - .5, p - .5, (i + j) % 2 ? 1.1 : .25); s.holes.push(hole(0, 0, 1)); b.ex(col, s, 13, x, 2, z, 'y', .15, 6); b.ring('gold', 1, .75, 9, x, 9.6, z, 'y', 14); } b.box(col, 5, 11, 1.4, 0, 9, D / 2 + .9, .3); b.box(col, 5, 1.6, 2.2, 0, 14, D / 2 + .6, .3); }
}
export function heatsink(b, w, d, h, n, { base = 4, m = 'alu', t = .9, cross = 0 } = {}) { b.box(m, w, base, d, 0, base / 2, 0, .3); for (let i = 0; i < n; i++) { const x = (i - (n - 1) / 2) * (w - t) / (n - 1); if (!cross) b.box(m, t, h - base, d, x, base + (h - base) / 2, 0, .2); else for (let j = 0; j < cross; j++) b.box(m, t, h - base, (d - (cross - 1) * 2) / cross, x, base + (h - base) / 2, (j - (cross - 1) / 2) * (d + 2) / cross, .2); } }
/* bundle of wires following one path */
export function wires(b, cols, pts, r = .85, spread = 1.05, seg = 48) { const n = cols.length; cols.forEach((c, i) => { const ring = i === 0 && n > 2 ? 0 : 1, a = i * 2.399, q = n <= 4 ? 1 : Math.sqrt(i / n) * Math.sqrt(n) * .62 + .5; const ox = cos(a) * r * spread * q * (n > 1 ? 1 : 0), oy = sin(a) * r * spread * q * (n > 1 ? 1 : 0); b.tube(c, pts.map((p, k) => { const v = p.isVector3 ? p : V(...p), w = k === 0 || k === pts.length - 1 ? .75 : 1; return V(v.x + ox * w, v.y + oy * w, v.z + ox * .6 * w); }), r, seg, 8); }); }
export function ribbonCable(b, n, pts, { p = 1.27, m = 'jacketGrey', first = 'wRed', dir = 'x' } = {}) { for (let i = 0; i < n; i++) { const o = (i - (n - 1) / 2) * p; b.tube(i ? m : first, pts.map(q => dir === 'x' ? V(q[0] + o, q[1], q[2]) : dir === 'y' ? V(q[0], q[1] + o, q[2]) : V(q[0], q[1], q[2] + o)), p * .5, 36, 6); } }
export function idcPlug(b, n, m = 'black') { b.box(m, n * 1.27 + 7, 6, 6.4, 0, 3, 0, .5); b.box(m, n * 1.27 + 7, 3.4, 5.4, 0, 8.4, 0, .6); b.box(m, 4.6, 5, 1.4, 0, 2.8, 3.6, .3); for (let i = 0; i < n / 2; i++) for (const s of [-1, 1]) b.box('hole', .9, .06, .9, (i - (n / 2 - 1) / 2) * 2.54, -.01, s * 1.27, 0); }
/* printed circuit card: the outline is a shape, so notches and holes are real */
export function traces(b, m, w, d, n, seed, { block = [], y = .03, tw = .32 } = {}) {
  const R = rnd(seed), hit = (x, z) => block.some(q => Math.abs(x - q[0]) < q[2] / 2 && Math.abs(z - q[1]) < q[3] / 2) || Math.abs(x) > w / 2 - 2 || Math.abs(z) > d / 2 - 2;
  for (let k = 0; k < n; k++) { let x = (R() - .5) * (w - 6), z = (R() - .5) * (d - 6); const c = 2 + Math.floor(R() * 7), hor = R() > .5, l1 = 8 + R() * w * .22, l2 = 4 + R() * 14, l3 = 6 + R() * d * .2, s = R() > .5 ? 1 : -1, s2 = R() > .5 ? 1 : -1, gap = tw * 2.3;
    for (let i = 0; i < c; i++) { const o = i * gap, P = hor ? [[x, z + o], [x + s * (l1 - o * .41 * s * s2), z + o], [x + s * (l1 + l2 - o * .41 * s * s2), z + o + s2 * l2], [x + s * (l1 + l2 + l3), z + o + s2 * l2]] : [[x + o, z], [x + o, z + s * (l3 - o * .41 * s * s2)], [x + o + s2 * l2, z + s * (l3 + l2 - o * .41 * s * s2)], [x + o + s2 * l2, z + s * (l3 + l2 + l1 * .7)]]; if (P.some(p => hit(...p))) continue; b.ribbon(m, P, tw, y); for (const e of [P[0], P[3]]) { b.pad('tin', .5, .24, e[0], y + .03, e[1], 10); b.pad('hole', .24, 0, e[0], y + .035, e[1], 8); } } }
}
export function pcb(b, shape, { m = 'pcb', t = 1.6 } = {}) { b.ex(m, shape, t, 0, -t, 0, 'y', .12, 16); }
export function parts(b, w, d, n, seed, block = []) { const R = rnd(seed); for (let i = 0; i < n; i++) { const x = (R() - .5) * (w - 8), z = (R() - .5) * (d - 8); if (block.some(q => Math.abs(x - q[0]) < q[2] / 2 + 1.2 && Math.abs(z - q[1]) < q[3] / 2 + 1.2)) continue; smd(b, R() > .5 ? 'c' : 'r', x, z, R() > .5 ? PI / 2 : 0); } }
export { T, rrect, hole, slot, poly, rnd, V };
