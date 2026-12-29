/* modelling kit. Everything is real geometry in millimetres, so edges, pins, vents and copper stay sharp however close
   the camera gets; only printed lettering uses a texture, drawn at a very high density for its size. */
import * as T from '../../vendor/three-lab.js';
export { T };
const { PI } = Math;

/* ---------- materials ----------
   surface grain comes from noise computed in object space, so it never turns into pixels up close */
const NOISE = `
float h31(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float n3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}`;
function grain(m, kind, scale, amount) {
  m.onBeforeCompile = s => {
    s.uniforms.gA = { value: new T.Vector2(scale, amount) };
    s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nvarying vec3 vOb;').replace('#include <begin_vertex>', '#include <begin_vertex>\nvOb=position;');
    const at = kind === 'brush' ? 'vec3(vOb.x*.06,vOb.y,vOb.z)*gA.x' : 'vOb*gA.x';
    s.fragmentShader = s.fragmentShader.replace('#include <common>', '#include <common>\nvarying vec3 vOb;uniform vec2 gA;' + NOISE)
      .replace('#include <roughnessmap_fragment>', `#include <roughnessmap_fragment>\nfloat gz=length(fwidth(vOb))*gA.x,gk=1.-smoothstep(.35,1.4,gz);if(gk>0.){float gn=(n3(${at})-.5)*gA.y*gk;roughnessFactor=clamp(roughnessFactor+gn,.04,1.);diffuseColor.rgb*=1.+gn*${kind === 'brush' ? '.5' : '.35'};}`);
  };
  m.customProgramCacheKey = () => kind;
  return m;
}
const std = (color, roughness, metalness = 0, o = {}) => new T.MeshStandardMaterial({ color, roughness, metalness, ...o });
const DEF = {
  steel: () => grain(std('#b9bdc2', .36, .95), 'brush', 9, .3), galv: () => grain(std('#a9aeb3', .46, .9), 'dots', .9, .42), alu: () => grain(std('#d3d6da', .3, .95), 'brush', 12, .24), mirror: () => std('#e9ecef', .07, 1),
  dark: () => grain(std('#363739', .42, .8), 'brush', 8, .2), chrome: () => std('#e3e6ea', .14, 1), gold: () => std('#e6b45a', .24, 1), copper: () => std('#c9763f', .28, 1), tin: () => std('#cdd1d4', .3, .95), brass: () => std('#c9a04e', .3, 1),
  black: () => grain(std('#19191a', .55), 'dots', 7, .3), blackGloss: () => std('#101113', .18), graphite: () => grain(std('#2d2d2f', .6), 'dots', 6, .3), chip: () => grain(std('#1f1f21', .62), 'dots', 11, .25), grey: () => grain(std('#7d8187', .55), 'dots', 6, .25),
  light: () => grain(std('#c9ccce', .5), 'dots', 6, .25), beige: () => grain(std('#d8d0bb', .55), 'dots', 5, .28), white: () => grain(std('#eceeec', .5), 'dots', 7, .22), cream: () => grain(std('#ebe5d2', .5), 'dots', 6, .2),
  pcb: () => std('#14432f', .4, .1), pcbBlue: () => std('#16325f', .4, .1), pcbRed: () => std('#5e191c', .42, .1), pcbBlack: () => std('#15191c', .36, .1), trace: () => std('#2c6b4b', .34, .3), traceBlue: () => std('#2c5598', .34, .3), traceRed: () => std('#97393c', .34, .3), mask: () => std('#e8ece8', .6),
  blue: () => std('#1f56c4', .42), red: () => std('#c22a2a', .42), green: () => std('#2d9a55', .42), yellow: () => std('#e3b41c', .45), orange: () => std('#dd6d1e', .45), purple: () => std('#7a4fb2', .42), pink: () => std('#d5609a', .45), brown: () => std('#6b3f24', .5), lime: () => std('#7fc64a', .42), cyan: () => std('#3fa9c9', .42),
  wRed: () => std('#c3262b', .4), wBlack: () => std('#17181a', .42), wYellow: () => std('#e9b90f', .42), wOrange: () => std('#e3701b', .42), wBlue: () => std('#2a5fc9', .42), wGreen: () => std('#2f9a4f', .42), wWhite: () => std('#e9e9e6', .45), wGrey: () => std('#8d9196', .45), wPurple: () => std('#7a4fb2', .42), wBrown: () => std('#774626', .45),
  rubber: () => std('#252526', .85), silicon: () => std('#5b6370', .16, .75), glass: () => new T.MeshPhysicalMaterial({ color: '#dfeaf2', roughness: .04, metalness: 0, transparent: true, opacity: .28, clearcoat: 1 }), clear: () => new T.MeshPhysicalMaterial({ color: '#dfeaf2', roughness: .05, transparent: true, opacity: .1, clearcoat: 1, depthWrite: false }), lens: () => new T.MeshPhysicalMaterial({ color: '#27324a', roughness: .03, metalness: .3, clearcoat: 1 }),
  screen: () => new T.MeshPhysicalMaterial({ color: '#0b0d12', roughness: .16, metalness: .1, clearcoat: .7, clearcoatRoughness: .12 }), film: () => std('#3a2a22', .26, .35), ferrite: () => std('#3b3d42', .8, .2), foil: () => std('#d7dade', .24, 1, { side: T.DoubleSide }),
  jacket: () => std('#3b3f45', .6), jacketGrey: () => std('#b7bbbd', .6), jacketBlue: () => std('#2f63ad', .55), dielectric: () => std('#f1efe9', .5), core: () => new T.MeshPhysicalMaterial({ color: '#bfe6ff', roughness: .05, emissive: '#59b7ff', emissiveIntensity: .7, clearcoat: 1 }), clad: () => new T.MeshPhysicalMaterial({ color: '#d8ecf7', roughness: .05, transparent: true, opacity: .42, clearcoat: 1, side: T.DoubleSide, depthWrite: false }),
  ledGreen: () => std('#38e06a', .3, 0, { emissive: '#1fd457', emissiveIntensity: 1.2 }), ledRed: () => std('#ff4a3d', .3, 0, { emissive: '#ff2a1c', emissiveIntensity: 1.2 }), ledAmber: () => std('#ffb03a', .3, 0, { emissive: '#ff9a1c', emissiveIntensity: 1.1 }), paper: () => std('#f4f3ee', .8), laser: () => std('#ff3b30', .2, 0, { emissive: '#ff2a1c', emissiveIntensity: 1.6 }), hole: () => std('#050505', .95)
};
/* even light leaves a wide flat plate one single tone. Its surface direction leans outwards by a few degrees towards the edge of the picture, as in a room close by,
   so light runs softly across it. Metal shows only what it reflects, so its bright and quiet reflections are set a little further apart: it stays metal and does not turn into white plastic. Dark metal gives back so little that its reflections are raised instead */
/* where every part of the device on show stands now, and whether it is shown: read by all surfaces drawn in one go */
export const PARTS = 96, WHERE = { value: new Float32Array(PARTS * 4) };
/* na: a corner's direction, and the number of its part */
export const NA = 'attribute vec4 na;';
function sheen(m, all) {
  const metal = m.metalness > .7 ? (m.color.g > .15 ? 'light' : 'dark') : '', own = Object.hasOwn(m, 'onBeforeCompile') ? m.onBeforeCompile : null, key = own ? m.customProgramCacheKey() : '';
  m.onBeforeCompile = s => {
    s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\n' + NA + (all ? `uniform vec4 where[${PARTS}];` : '')).replace('#include <beginnormal_vertex>', 'vec3 objectNormal=na.xyz;'); own?.(s);
    if (all) { s.uniforms.where = WHERE; s.vertexShader = s.vertexShader.replace('#include <project_vertex>', 'vec4 wh=where[int(na.w*127.99609375+.5)];transformed=(transformed+wh.xyz)*wh.w;\n#include <project_vertex>'); }
    s.fragmentShader = s.fragmentShader.replace('#include <normal_fragment_maps>', '#include <normal_fragment_maps>\nnormal=normalize(normal+vec3(-vViewPosition.xy/max(vViewPosition.z,1e-3)*1.1,0.));'); if (metal) s.fragmentShader = s.fragmentShader.replace('#include <lights_fragment_maps>', '#include <lights_fragment_maps>\nradiance*=' + (metal === 'light' ? '.6+.25*radiance' : '1.65') + ';');
  };
  m.customProgramCacheKey = () => (all ? 'all' : 'one') + metal + key; return m;
}
const mats = {}, alls = {};
/* surfaces one can look through are drawn part by part, in their right order */
export const CLEAR = new Set(['glass', 'clear', 'clad']), NAMES = Object.keys(DEF);
export const mat = (n, all = false) => (all ? alls : mats)[n] ||= Object.assign(sheen(DEF[n](), all), { name: n });

/* ---------- geometry helpers ---------- */
const tri = (P, N, a, b, c) => { const u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], v = [c[0] - a[0], c[1] - a[1], c[2] - a[2]], n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]], l = Math.hypot(...n) || 1; P.push(...a, ...b, ...c); for (let i = 0; i < 3; i++) N.push(n[0] / l, n[1] / l, n[2] / l); };
const geo = (P, N) => { const g = new T.BufferGeometry(); g.setAttribute('position', new T.BufferAttribute(new Float32Array(P), 3)); g.setAttribute('normal', new T.BufferAttribute(new Float32Array(N), 3)); return g; };
/* box with chamfered edges: real edges catch light, plain cubes do not */
function chamfer(w, h, d, c) {
  const P = [], N = [], x = w / 2, y = h / 2, z = d / 2; c = Math.min(c, x * .98, y * .98, z * .98);
  const q = (a, b, e, f) => { tri(P, N, a, b, e); tri(P, N, a, e, f); };
  if (c <= 0) c = 0;
  for (const s of [1, -1]) {
    const o = (a, b, e, f) => s > 0 ? q(a, b, e, f) : q(f, e, b, a);
    o([s * x, -y + c, -z + c], [s * x, y - c, -z + c], [s * x, y - c, z - c], [s * x, -y + c, z - c]);
    o([-x + c, s * y, -z + c], [-x + c, s * y, z - c], [x - c, s * y, z - c], [x - c, s * y, -z + c]);
    o([-x + c, -y + c, s * z], [x - c, -y + c, s * z], [x - c, y - c, s * z], [-x + c, y - c, s * z]);
  }
  if (c) for (const a of [1, -1]) for (const b of [1, -1]) {
    const o = (k, p, r, e, f) => k > 0 ? q(p, r, e, f) : q(f, e, r, p);
    o(a * b, [a * x, b * (y - c), -z + c], [a * (x - c), b * y, -z + c], [a * (x - c), b * y, z - c], [a * x, b * (y - c), z - c]);
    o(a * b, [-x + c, a * y, b * (z - c)], [-x + c, a * (y - c), b * z], [x - c, a * (y - c), b * z], [x - c, a * y, b * (z - c)]);
    o(a * b, [a * (x - c), -y + c, b * z], [a * x, -y + c, b * (z - c)], [a * x, y - c, b * (z - c)], [a * (x - c), y - c, b * z]);
    for (const e of [1, -1]) { const A = [a * x, b * (y - c), e * (z - c)], B = [a * (x - c), b * y, e * (z - c)], C = [a * (x - c), b * (y - c), e * z]; a * b * e > 0 ? tri(P, N, A, B, C) : tri(P, N, C, B, A); }
  }
  return geo(P, N);
}
/* the same box, filled in from a pattern: every chamfered box has the same corners and the same normals, only the measures differ.
   Models are mostly boxes, so this is most of the building time */
const pattern = c => { const g = chamfer(200, 200, 200, c ? 10 : 0), a = g.attributes.position.array, m = g.attributes.normal.array, seen = new Map(), S = [], I = [], n = [], ix = []; for (let i = 0; i < a.length; i += 3) { const key = [a[i], a[i + 1], a[i + 2], m[i], m[i + 1], m[i + 2]].map(x => x.toFixed(3)).join(); let at = seen.get(key); if (at === undefined) { seen.set(key, at = S.length / 3); for (let k = i; k < i + 3; k++) { S.push(Math.sign(a[k])); I.push(c && Math.abs(a[k]) < 95 ? -Math.sign(a[k]) : 0); n.push(m[k]); } } ix.push(at); } g.dispose(); return { S: new Float32Array(S), I: new Float32Array(I), n: new Float32Array(n), k: S.length / 3, ix: new Uint32Array(ix) }; };
const FULL = pattern(1), BARE = pattern(0);
function boxAt(w, h, d, c, X, Y, Z, M) {
  const x = w / 2, y = h / 2, z = d / 2; c = Math.min(c, x * .98, y * .98, z * .98); if (!(c > 0)) c = 0; const { S, I, n, k, ix } = c ? FULL : BARE, e = M.elements, P = new Float32Array(k * 3), N = new Float32Array(k * 3), [a0, a1, a2, , b0, b1, b2, , c0, c1, c2, , t0, t1, t2] = e, q = 1 / Math.hypot(a0, a1, a2);
  for (let i = 0; i < k * 3; i += 3) {
    const u = S[i] * x + I[i] * c + X, v = S[i + 1] * y + I[i + 1] * c + Y, s = S[i + 2] * z + I[i + 2] * c + Z, nx = n[i] * q, ny = n[i + 1] * q, nz = n[i + 2] * q;
    P[i] = a0 * u + b0 * v + c0 * s + t0; P[i + 1] = a1 * u + b1 * v + c1 * s + t1; P[i + 2] = a2 * u + b2 * v + c2 * s + t2; N[i] = a0 * nx + b0 * ny + c0 * nz; N[i + 1] = a1 * nx + b1 * ny + c1 * nz; N[i + 2] = a2 * nx + b2 * ny + c2 * nz;
  }
  return { P, N, ix };
}
/* two triangles of one flat face come as six corners, two of them twice: each is kept once, so the graphics move a third fewer points for the same shape */
function share(p, n, k) {
  const ix = new Uint32Array(k), from = new Uint32Array(k); let m = 0; const same = (a, b) => { a *= 3; b *= 3; return p[a] === p[b] && p[a + 1] === p[b + 1] && p[a + 2] === p[b + 2] && n[a] === n[b] && n[a + 1] === n[b + 1] && n[a + 2] === n[b + 2]; };
  for (let i = 0; i < k; i += 6) for (let j = 0; j < 6 && i + j < k; j++) { let at = -1; if (j > 2) for (let q = 0; q < 3; q++) if (same(i + j, i + q)) { at = ix[i + q]; break; } if (at < 0) { from[m] = i + j; at = m++; } ix[i + j] = at; }
  return { ix, from, m };
}
/* a shape's points and normals, moved by M, with the list that joins them into triangles */
function placed(g, M) {
  const p = g.attributes.position.array, n = g.attributes.normal.array, own = g.index?.array, w = own ? null : share(p, n, p.length / 3), ix = own || w.ix, k = own ? p.length / 3 : w.m, P = new Float32Array(k * 3), N = new Float32Array(k * 3), [a0, a1, a2, , b0, b1, b2, , c0, c1, c2, , t0, t1, t2] = M.elements, q = 1 / Math.hypot(a0, a1, a2);
  for (let v = 0, o = 0; v < k; v++, o += 3) { const i = (w ? w.from[v] : v) * 3, x = p[i], y = p[i + 1], z = p[i + 2], u = n[i] * q, w1 = n[i + 1] * q, r = n[i + 2] * q; P[o] = a0 * x + b0 * y + c0 * z + t0; P[o + 1] = a1 * x + b1 * y + c1 * z + t1; P[o + 2] = a2 * x + b2 * y + c2 * z + t2; N[o] = a0 * u + b0 * w1 + c0 * r; N[o + 1] = a1 * u + b1 * w1 + c1 * r; N[o + 2] = a2 * u + b2 * w1 + c2 * r; }
  g.dispose(); return { P, N, ix };
}
/* many small lists into one long one; pid: the part each belongs to */
export function fuse(L, pid = null) {
  let k = 0, q = 0; for (const x of L) { k += x.P.length; q += x.ix.length; } const n = k / 3, P = new Float32Array(k), N = new Int16Array(n * 4), X = n < 65536 ? new Uint16Array(q) : new Uint32Array(q); k = q = 0; let o = 0;
  L.forEach((x, at) => { P.set(x.P, k); const b = k / 3, s = x.ix, m = x.N, id = (pid ? pid[at] : 0) * 256; for (let i = 0; i < m.length; i += 3) { N[o++] = Math.round(m[i] * 32767); N[o++] = Math.round(m[i + 1] * 32767); N[o++] = Math.round(m[i + 2] * 32767); N[o++] = id; } for (let i = 0; i < s.length; i++) X[q + i] = s[i] + b; q += s.length; k += x.P.length; }); return { P, N, X };
}
/* once in the graphics memory, the page's own copy is let go: half the memory of every model */
const NONE = new Float32Array(0), light = a => { a.onUpload(function () { this.array = NONE; }); return a; };
/* the library shades a shape without a "normal" list as flat facets, so the same list goes by both names; it is stored once */
export function body({ P, N, X }) { const g = new T.BufferGeometry(), na = light(new T.BufferAttribute(N, 4, true)); g.setAttribute('position', light(new T.BufferAttribute(P, 3))); g.setAttribute('na', na); g.setAttribute('normal', na); g.setIndex(light(new T.BufferAttribute(X, 1))); return g; }
/* one part's stretch of a long list, without a copy of it */
export function sheet(all, from, n, [a, b, c, d, e, f]) { const g = new T.BufferGeometry(); g.setAttribute('position', all.attributes.position); g.setAttribute('na', all.attributes.na); g.setAttribute('normal', all.attributes.na); g.setIndex(all.index); g.setDrawRange(from, n); g.boundingBox = new T.Box3(new T.Vector3(a, b, c), new T.Vector3(d, e, f)); const s = new SphereOf(); s.center.set((a + d) / 2, (b + e) / 2, (c + f) / 2); s.radius = Math.hypot(d - a, e - b, f - c) / 2; g.boundingSphere = s; return g; }
/* the lists drawn in one go have no place of their own: their parts move */
export const everywhere = g => { const s = new SphereOf(); s.radius = 1e6; g.boundingSphere = s; return g; };
const one = new T.BufferGeometry(); one.setAttribute('position', new T.BufferAttribute(new Float32Array(9), 3)); one.computeBoundingSphere(); const SphereOf = one.boundingSphere.constructor;
export const rrect = (w, h, r) => { const s = new T.Shape(), x = -w / 2, y = -h / 2; r = Math.min(r, w / 2, h / 2); s.moveTo(x + r, y); s.lineTo(x + w - r, y); s.absarc(x + w - r, y + r, r, -PI / 2, 0); s.lineTo(x + w, y + h - r); s.absarc(x + w - r, y + h - r, r, 0, PI / 2); s.lineTo(x + r, y + h); s.absarc(x + r, y + h - r, r, PI / 2, PI); s.lineTo(x, y + r); s.absarc(x + r, y + r, r, PI, PI * 1.5); return s; };
export const hole = (x, y, r) => { const p = new T.Path(); p.absarc(x, y, r, 0, PI * 2, true); return p; };
export const slot = (x, y, w, h) => { const p = new T.Path(); p.moveTo(x - w / 2, y - h / 2); p.lineTo(x - w / 2, y + h / 2); p.lineTo(x + w / 2, y + h / 2); p.lineTo(x + w / 2, y - h / 2); p.closePath(); return p; };
export const poly = pts => { const s = new T.Shape(); pts.forEach((p, i) => i ? s.lineTo(...p) : s.moveTo(...p)); s.closePath(); return s; };
export const rnd = seed => () => (seed = (seed * 16807) % 2147483647) / 2147483647;
export const V = (x, y, z) => new T.Vector3(x, y, z);

/* phones and modest computers get a third fewer sides on round pieces: the outline stays round, the model is far lighter to build and to draw */
const nav = globalThis.navigator || {}, LITE = globalThis.COMPLAB_LITE ?? (globalThis.matchMedia?.('(pointer:coarse)').matches || (nav.deviceMemory || 8) <= 4 || (nav.hardwareConcurrency || 8) <= 4);
export { LITE };
const sides = (n, least = 16) => LITE && n > least ? Math.max(least, Math.round(n * .33) * 2) : n;

const faces = new Map();
/* lets go of a built group: its geometry, and lettering nobody else uses */
export function release(g) { g.traverse(m => { if (!m.isMesh) return; m.geometry.dispose(); const x = m.material.map; if (x) { const f = x.face && faces.get(x.face); if (!f || --f.n <= 0) { x.dispose(); if (f) faces.delete(x.face); } m.material.dispose(); } }); }

/* collects pieces by material; build() returns one mesh per material, so a part of a thousand pieces is a few draw calls */
export class Kit {
  constructor() { this.bins = new Map(); this.labels = []; this.M = new T.Matrix4(); }
  /* run fn in a moved / turned frame */
  at(x, y, z, fn, rx = 0, ry = 0, rz = 0, s = 1) {
    const keep = this.M, m = new T.Matrix4().makeRotationFromEuler(new T.Euler(rx, ry, rz)); m.setPosition(x, y, z); if (s !== 1) m.scale(V(s, s, s));
    this.M = keep.clone().multiply(m); fn(this); this.M = keep; return this;
  }
  frame(m, fn) { const keep = this.M; this.M = keep.clone().multiply(m); fn(this); this.M = keep; return this; }
  put(m, g) { let b = this.bins.get(m); if (!b) this.bins.set(m, b = []); b.push(placed(g, this.M)); return this; }
  box(m, w, h, d, x = 0, y = 0, z = 0, c = .25) { let b = this.bins.get(m); if (!b) this.bins.set(m, b = []); b.push(boxAt(w, h, d, LITE && Math.min(w, h, d) < 1 ? 0 : c, x, y, z, this.M)); return this; }
  /* cylinder along an axis; r2 is the far end */
  cyl(m, r, h, x = 0, y = 0, z = 0, ax = 'y', seg = 32, r2 = r, open = false) { seg = sides(seg); const g = new T.CylinderGeometry(r2, r, h, seg, 1, open); if (ax === 'x') g.rotateZ(-PI / 2); else if (ax === 'z') g.rotateX(PI / 2); return this.put(m, g.translate(x, y, z)); }
  ring(m, R, r, h, x, y, z, ax = 'y', seg = 64) { return this.lathe(m, [[r, -h / 2], [R, -h / 2], [R, h / 2], [r, h / 2], [r, -h / 2]], x, y, z, ax, seg); }
  lathe(m, pts, x = 0, y = 0, z = 0, ax = 'y', seg = 64) {
    seg = sides(seg, 20);
    /* flat-shaded steps between profile points, smooth around */
    const P = [], N = []; for (let k = 0; k < pts.length - 1; k++) { const [r0, y0] = pts[k], [r1, y1] = pts[k + 1], dy = y1 - y0, dr = r1 - r0, l = Math.hypot(dy, dr); if (!l) continue; const nr = dy / l, ny = -dr / l;
      for (let i = 0; i < seg; i++) { const a = i / seg * PI * 2, b = (i + 1) / seg * PI * 2, ca = Math.cos(a), sa = Math.sin(a), cb = Math.cos(b), sb = Math.sin(b), p = [[r0 * ca, y0, -r0 * sa], [r0 * cb, y0, -r0 * sb], [r1 * cb, y1, -r1 * sb], [r1 * ca, y1, -r1 * sa]], n = [[nr * ca, ny, -nr * sa], [nr * cb, ny, -nr * sb]]; for (const [j, o] of [[0, 0], [1, 1], [2, 1], [0, 0], [2, 1], [3, 0]]) { P.push(...p[j]); N.push(...n[o]); } } }
    const g = geo(P, N); if (ax === 'x') g.rotateZ(-PI / 2); else if (ax === 'z') g.rotateX(PI / 2); return this.put(m, g.translate(x, y, z));
  }
  ball(m, r, x, y, z, a = 32, sy = 1) { a = sides(a, 14); return this.put(m, new T.SphereGeometry(r, a, a / 2).scale(1, sy, 1).translate(x, y, z)); }
  torus(m, R, r, x, y, z, ax = 'y', seg = 64, rs = 14) { seg = sides(seg, 20); rs = sides(rs, 6); const g = new T.TorusGeometry(R, r, rs, seg); if (ax === 'y') g.rotateX(PI / 2); else if (ax === 'x') g.rotateY(PI / 2); return this.put(m, g.translate(x, y, z)); }
  /* flat shape pushed out by h. plane: 'y' lies on the floor (shape x,y -> x,-z), 'z' stands facing +z, 'x' stands facing +x (shape x -> -z) */
  ex(m, shape, h, x = 0, y = 0, z = 0, ax = 'y', bevel = 0, seg = 14) { const g = new T.ExtrudeGeometry(shape, { depth: h - bevel * 2, bevelEnabled: bevel > 0, bevelSize: bevel, bevelThickness: bevel, bevelOffset: -bevel, bevelSegments: 2, curveSegments: seg }); g.translate(0, 0, bevel); if (ax === 'y') g.rotateX(-PI / 2); else if (ax === 'x') g.rotateY(PI / 2); return this.put(m, g.translate(x, y, z)); }
  tube(m, pts, r, seg = 40, rs = 10) { seg = sides(seg, 24); rs = sides(rs, 7); return this.put(m, new T.TubeGeometry(new T.CatmullRomCurve3(pts.map(p => p.isVector3 ? p : V(...p))), seg, r, rs)); }
  /* flat copper ribbon on the board, 45 degree corners */
  ribbon(m, pts, w, y = .03) {
    const P = [], N = [], up = [0, 1, 0]; const quad = (a, b, c, d) => { for (const p of [a, b, c, a, c, d]) { P.push(p[0], y, p[1]); N.push(...up); } };
    for (let i = 0; i < pts.length - 1; i++) { const [x0, z0] = pts[i], [x1, z1] = pts[i + 1], l = Math.hypot(x1 - x0, z1 - z0); if (l < .01) continue; const ux = (x1 - x0) / l, uz = (z1 - z0) / l, e = w * .2, nx = -uz * w / 2, nz = ux * w / 2, a = [x0 - ux * e, z0 - uz * e], b = [x1 + ux * e, z1 + uz * e]; quad([a[0] + nx, a[1] + nz], [b[0] + nx, b[1] + nz], [b[0] - nx, b[1] - nz], [a[0] - nx, a[1] - nz]); }
    return P.length ? this.put(m, geo(P, N)) : this;
  }
  /* flat ring or disc facing up: pads, vias, socket holes */
  pad(m, R, r, x, y, z, seg = 10) { const P = [], N = []; for (let i = 0; i < seg; i++) { const a = i / seg * PI * 2, c = (i + 1) / seg * PI * 2, p = (q, t) => [x + q * Math.cos(t), y, z + q * Math.sin(t)]; r ? (tri(P, N, p(R, a), p(r, a), p(r, c)), tri(P, N, p(R, a), p(r, c), p(R, c))) : tri(P, N, [x, y, z], p(R, c), p(R, a)); } for (let i = 1; i < N.length; i += 3) { N[i - 1] = 0; N[i] = 1; N[i + 1] = 0; } return this.put(m, geo(P, N)); }
  /* printed lettering: centre x,y,z, lying on 'y' (readable from above, top towards -z), 'z' or 'x' / '-x' / '-z' */
  text(t, w, h, x, y, z, ax = 'y', { fg = '#e9ecea', bg = null, size = .7, weight = 700, turn = 0, align = 'center', draw = null, rough = .55 } = {}) {
    const key = draw ? null : [t, w, h, fg, bg, size, weight, align].join('|'), had = key && faces.get(key); let tx = had?.tx; if (had) { had.n++; if (tx.todo) this.wait?.push(tx); } else {
    const k = Math.min(2048 / Math.max(w, h), LITE ? Math.max(16, 620 / w) : Math.max(24, 900 / w)), c = document.createElement('canvas'), ink = () => { tx.todo = null; c.width = Math.max(8, Math.round(w * k)); c.height = Math.max(8, Math.round(h * k));
    const g = c.getContext('2d'); if (bg) { g.fillStyle = bg; g.fillRect(0, 0, c.width, c.height); }
    if (draw) draw(g, c.width, c.height, k); else { const L = String(t).split('\n'), lh = c.height / L.length; g.fillStyle = fg; g.textAlign = align; g.textBaseline = 'middle'; let fs = lh * size; g.font = `${weight} ${fs}px SG, AR, sans-serif`; const mw = Math.max(...L.map(s => g.measureText(s).width)); if (mw > c.width * .94) { fs *= c.width * .94 / mw; g.font = `${weight} ${fs}px SG, AR, sans-serif`; } L.forEach((s, i) => g.fillText(s, align === 'center' ? c.width / 2 : align === 'left' ? c.width * .04 : c.width * .96, lh * (i + .54))); } };
    tx = new T.CanvasTexture(c); tx.todo = ink; this.wait ? this.wait.push(tx) : ink(); tx.colorSpace = T.SRGBColorSpace; tx.anisotropy = 8; tx.onUpdate = q => { q.image.width = q.image.height = 1; }; if (key) { tx.face = key; faces.set(key, { tx, n: 1 }); } }
    const p = new T.PlaneGeometry(w, h); p.rotateZ(turn); if (ax === 'y') p.rotateX(-PI / 2); else if (ax === '-y') p.rotateX(PI / 2); else if (ax === 'x') p.rotateY(PI / 2); else if (ax === '-x') p.rotateY(-PI / 2); else if (ax === '-z') p.rotateY(PI);
    p.translate(x, y, z).applyMatrix4(this.M); const nn = p.attributes.normal.array, na = new Int16Array(16); for (let i = 0; i < 4; i++) for (let j = 0; j < 3; j++) na[i * 4 + j] = Math.round(nn[i * 3 + j] * 32767); p.setAttribute('na', new T.BufferAttribute(na, 4, true));
    this.labels.push(new T.Mesh(p, new T.MeshStandardMaterial({ map: tx, transparent: !bg, alphaTest: bg ? 0 : .02, roughness: rough, polygonOffset: true, polygonOffsetFactor: -2, polygonOffsetUnits: -2, depthWrite: !!bg }))); return this;
  }
  build() {
    const g = new T.Group();
    for (const [m, list] of this.bins) { const mesh = new T.Mesh(body(fuse(list)), mat(m)); mesh.geometry.computeBoundingBox(); mesh.geometry.computeBoundingSphere(); g.add(mesh); }
    this.labels.forEach(l => { l.renderOrder = 1; g.add(l); }); this.bins.clear(); return g;
  }
}
