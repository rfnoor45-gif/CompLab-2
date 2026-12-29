/* the 3D stage: builds a device part by part, picks, drags, takes apart and puts back.
   It draws only when something changes, so an idle bench costs nothing. */
import { T, LITE, Kit, mat, NAMES, CLEAR, NA, WHERE, body, everywhere } from './kit.js';
import { trim } from './store.js';
import { studio } from './studio.js';
import { quiet } from '../ui.js';
/* lets a touch or a waiting picture go first */
const mc = new MessageChannel(), waiting = []; mc.port1.onmessage = () => waiting.shift()?.(); const breath = () => new Promise(r => { waiting.push(r); mc.port2.postMessage(0); });
const V = (x = 0, y = 0, z = 0) => new T.Vector3(x, y, z), rad = Math.PI / 180, ease = t => t < .5 ? 4 * t * t * t : 1 - (2 - 2 * t) ** 3 / 2;
const corners = b => { const P = []; for (let i = 0; i < 8; i++) P.push(V(i & 1 ? b.max.x : b.min.x, i & 2 ? b.max.y : b.min.y, i & 4 ? b.max.z : b.min.z)); return P; };

/* a phone with little memory draws at 2.2 dots to a point at most: with smoothed edges the eye sees no difference from 3, and it is half the work and half the memory */
const WEAK = LITE && (navigator.deviceMemory || 8) <= 4;
export class View {
  /* the stage is set up in steps. Asked for at once, they follow each other without a pause; ahead of time (gently), each waits for a quiet moment, so nobody feels the engine start */
  constructor(canvas, on, slow = false) { this.steps = this.setUp(canvas, on, slow); this.steps.next(); if (!slow) this.finish(); }
  finish() { if (this.steps) { const s = this.steps; this.steps = null; while (!s.next().done); } }
  async gently(pause) { while (this.steps && !this.dead) { await pause(); if (this.steps?.next().done) this.steps = null; } }
  *setUp(canvas, on, slow) {
    canvas.getBoundingClientRect = () => (canvas.parentElement || document.body).getBoundingClientRect(); canvas.style.transformOrigin = '0 100%';      /* its place on the page, whatever size its picture is laid out to */
    this.c = canvas; this.k = 1; this.on = on; this.parts = []; this.sel = null; this.hov = null; this.dead = false; this.asleep = slow; this.R = 1; this.tweens = new Set(); this.seen = new Set(); this.only = this.back = null;
    this.clk = this.prev = 0; this.batches = []; this.pid = {}; try { this.gear = Math.min(2, +localStorage.getItem('complab.gear') || 0); } catch { this.gear = 0; }
    yield; const r = this.r = new T.WebGLRenderer({ canvas, antialias: true, alpha: true, powerPreference: 'high-performance' });
    r.debug.checkShaderErrors = false; r.toneMapping = 7 /* neutral */; r.toneMappingExposure = 1.04; /* keeps each material's own colour, so wires, boards and marks read as they are */ r.autoClear = false; r.setClearColor(0, 0);
    /* sized before anything is drawn: a later change of size would have to wait for all the drawing before it */
    yield; const box = canvas.parentElement; this.w = this.h = 0; this.measure(box); this.fits = new Map();
    yield; this.S = studio(r); this.scene = this.S.scene; this.cam = new T.PerspectiveCamera(30, 1, 1, 9000);
    this.pickRT = new T.WebGLRenderTarget(1, 1); this.px = new Uint8Array(4);
    /* accent rim over the chosen part: keeps its own colours visible */
    this.rim = new T.MeshBasicMaterial({ transparent: true, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -1, polygonOffsetUnits: -1 });
    this.rim.onBeforeCompile = s => { s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nvarying vec3 vN,vP;\n' + NA).replace('#include <project_vertex>', '#include <project_vertex>\nvN=normalize(normalMatrix*na.xyz);vP=mvPosition.xyz;'); s.fragmentShader = s.fragmentShader.replace('#include <common>', '#include <common>\nvarying vec3 vN,vP;').replace('#include <opaque_fragment>', 'float f=1.-abs(dot(normalize(vN),normalize(vP)));diffuseColor.a*=.09+.91*pow(f,1.7);\n#include <opaque_fragment>'); };
    /* the chosen part, drawn as a flat mask, becomes a bright line and a glow around it, seen even through what stands in front */
    this.mask = new T.WebGLRenderTarget(1, 1, { depthBuffer: false, samples: 4 }); this.flat = new T.MeshBasicMaterial({ color: 0xffffff, side: T.DoubleSide, toneMapped: false });
    /* the halo is soft, so it is worked out on a picture a third the size and laid over once; only the bright line is drawn at full fineness */
    const FS = 'varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy*2.,0.,1.);}', full = (frag, u, o = {}) => new T.ShaderMaterial({ depthTest: false, depthWrite: false, toneMapped: false, uniforms: { m: { value: null }, px: { value: new T.Vector2() }, ...u }, vertexShader: FS, fragmentShader: 'uniform sampler2D m;uniform vec2 px;varying vec2 u;' + frag, ...o });
    this.soft = [0, 1].map(() => new T.WebGLRenderTarget(1, 1, { depthBuffer: false }));
    this.small = full('void main(){float a=0.;for(int i=0;i<16;i++){a+=texture2D(m,u+(vec2(float(i-i/4*4),float(i/4))-1.5)*px*1.5).a;}gl_FragColor=vec4(a/16.);}');
    this.blur = full('void main(){float g=0.;for(int i=0;i<16;i++){float t=float(i)*.3926991;vec2 d=vec2(cos(t),sin(t))*px;g+=texture2D(m,u+d*5.5).a*1.3+texture2D(m,u+d*10.).a+texture2D(m,u+d*16.).a*.7;}gl_FragColor=vec4(g/48.);}');
    this.glow = full(`uniform sampler2D s;void main(){float a=texture2D(m,u).a,l=0.;for(int i=0;i<12;i++){float t=float(i)*.5235988;l=max(l,texture2D(m,u+vec2(cos(t),sin(t))*px*2.6).a);}
        float g=texture2D(s,u).a,line=l*(1.-a),halo=min(1.,g*1.5)*(1.-a);vec3 hot=vec3(1.,.46,.06),core=vec3(1.,.9,.72);vec3 c=mix(hot,core,line);float k=max(line,max(halo*.85,a*.07));gl_FragColor=vec4(k>0.?c:hot,k);}`, { s: { value: this.soft[1].texture } }, { transparent: true }); this.glow.uniforms.m.value = this.mask.texture; this.small.uniforms.m.value = this.mask.texture; this.blur.uniforms.m.value = this.soft[0].texture;
    this.quad = new T.Mesh(new T.PlaneGeometry(1, 1), this.glow); this.quad.frustumCulled = false; this.top = new T.Scene(); this.top.add(this.quad);
    yield; this.bind(); const o = this.o = new T.OrbitControls(this.cam, canvas); o.enableDamping = !matchMedia('(prefers-reduced-motion:reduce)').matches; o.dampingFactor = .09; o.rotateSpeed = .8; o.zoomToCursor = true; o.addEventListener('change', () => { this.moving(); }); o.addEventListener('start', () => { this.stopCam(); });
    this.ro = new ResizeObserver(() => this.size()); this.pad = this.pd = { t: 0, r: 0, b: 0, l: 0 }; if (!slow) this.wake(canvas.parentElement);
  }
  /* leaving the bench only puts the stage to sleep: the graphics context, light and models are ready for the next visit */
  sleep() { this.asleep = true; clearTimeout(this.rest); cancelAnimationFrame(this.raf); this.raf = 0; this.ro?.disconnect(); this.hov = null; if (this.still) { this.still.remove(); this.still.width = this.still.height = 1; } }
  wake(box) { this.finish(); this.asleep = false; if (this.c.parentElement !== box) box.append(this.c); this.ro.observe(box); this.size(); }
  /* ---------- drawing ---------- */
  /* the drawing surface is replaced only when its size really changes */
  measure(p) { const w = Math.max(1, p.clientWidth), h = Math.max(1, p.clientHeight), full = Math.min(Math.max(1.6, devicePixelRatio || 1), WEAK ? 2.2 : 3, Math.sqrt((WEAK ? 3.2e6 : LITE ? 5.2e6 : 8.3e6) / (w * h))); if (w === this.w && h === this.h && full === this.full) return false; this.w = w; this.h = h; this.full = full; this.buffer(full); return true; }
  buffer(pr) { this.pr = pr; this.k = 1; this.c.style.transform = ''; this.r.setDrawingBufferSize(this.w, this.h, pr); }
  /* coarser for the length of a movement: the picture is drawn into a corner of the same drawing and laid out to full size by the screen.
     Nothing is allocated, so changing the fineness costs nothing, where a new drawing surface would halt the very movement it is meant to help */
  scale(k) { if (this.k === k) return; this.k = k; const W = this.c.width, H = this.c.height, a = Math.round(W * k), b = Math.round(H * k); this.r.setViewport(0, 0, a / this.pr, b / this.pr); this.c.style.transform = k < 1 ? `scale(${W / a},${H / b})` : ''; }
  size() { this.measure(this.c.parentElement); this.view(); this.draw(); }
  view(p = this.pd) { const { w, h } = this, cx = (p.l + (w - p.r)) / 2 - w / 2, cy = (p.t + (h - p.b)) / 2 - h / 2; this.cam.aspect = w / h; this.cam.setViewOffset(w, h, -cx, -cy, w, h); this.cam.updateProjectionMatrix(); }
  /* the free part of the screen. With a time, the picture glides to its new place instead of jumping. Returns whether anything changed */
  setPad(p, ms = 0) {
    const a = this.pd, k = ['t', 'r', 'b', 'l'], same = k.every(x => Math.abs(p[x] - this.pad[x]) < 1); if (same && ms) return false; this.pad = p; if (this.padT) this.tweens.delete(this.padT); this.padT = null;
    if (!ms) { this.pd = p; this.view(); this.draw(); return !same; } const s = this.clk;
    this.padT = now => { const u = Math.min(1, Math.max(0, now - s) / ms), e = ease(u); this.pd = Object.fromEntries(k.map(x => [x, a[x] + (p[x] - a[x]) * e])); this.view(); if (u >= 1) this.padT = null; return u < 1; }; this.tweens.add(this.padT); this.draw(); return true;
  }
  draw() { if (!this.raf && !this.dead && !this.asleep) this.raf = requestAnimationFrame(t => this.tick(t)); }
  moving() { this.busy = performance.now(); this.draw(); }
  active() { return this.tweens.size > 0 || !!this.raf || performance.now() - (this.busy || 0) < 700; }
  tick(now) {
    this.raf = 0; if (this.dead || this.asleep) return; let again = false;
    /* everything that moves follows this clock. A picture that comes late moves it on by one ordinary step, so parts glide on instead of leaping.
       Where every picture is late the clock keeps real time after a moment, so a movement never drags on */
    if (this.prev) { const real = Math.max(0, now - this.prev), step = this.debt > 600 ? real : Math.min(50, real); this.debt += real - step; this.clk += step; } else { this.debt = 0; this.clk += 16; }
    if (this.tweens.size) { this.busy = performance.now(); for (const f of this.tweens) { if (f(this.clk)) again = true; else this.tweens.delete(f); } }
    if (this.o.enabled && this.o.update()) again = true;
    const d = this.cam.position.distanceTo(this.o.target); this.cam.near = Math.max(.5, d / 120); this.cam.far = d * 6 + this.R * 14; this.cam.updateProjectionMatrix();
    /* a model at rest is always at full sharpness. Graphics that cannot keep up with a movement draw it a step or two coarser, only while it moves; what was learnt is used from the first picture of the next movement */
    if (this.prev) { this.avg = (this.avg || 16) * .85 + Math.min(100, now - this.prev) * .15; this.run = (this.run || 0) + 1; const poor = this.avg > 40 && this.run > 2; if (again && this.gear < 2 && now > this.keen && (poor || (this.run > 6 && this.avg > 25))) { this.gear = poor ? 2 : this.gear + 1; this.avg = 18; this.run = 0; this.learn(); } else if (this.gear && this.again && this.run > 45 && this.avg < 17.6) { this.gear--; this.again = false; this.run = 0; this.learn(); } }
    if (again) this.scale(this.pace());
    this.last = now; this.prev = again ? now : 0; this.paint(); clearTimeout(this.rest); if (again) this.draw(); else this.rest = setTimeout(() => this.settle(), this.fingers ? 420 : 110);
  }
  /* what this phone can keep up with is remembered for the next visit */
  learn() { try { localStorage.setItem('complab.gear', this.gear); } catch { /* private mode */ } }
  pace() { return this.gear ? Math.min(1, Math.max(1.2 / this.full, this.gear > 1 ? .64 : .8)) : 1; }
  /* everything has stopped: one sharp picture, and then not a single frame until something changes */
  settle() { if (this.dead || this.asleep || this.raf) return; this.last = this.run = this.prev = 0; this.avg = 16; const more = this.k !== 1; if (more) { this.scale(1); this.paint(); } this.on.rest?.(more); }
  paint() {
    const { r, scene, cam } = this; cam.updateMatrixWorld(); this.S.face(cam); r.clear(); cam.layers.set(0); r.render(scene, cam);
    const pass = (layer, a) => { cam.layers.set(layer); scene.overrideMaterial = this.rim; this.rim.opacity = a; r.render(scene, cam); scene.overrideMaterial = null; };
    if (this.sel && !this.only) { this.rim.color.set('#ff9a2e'); pass(1, .42); this.outline(); this.rim.color.copy(this.acc); } if (this.hov && this.hov !== this.sel && !this.only) pass(2, .42); cam.layers.set(0);
  }
  outline() {
    const { r, scene, cam, sel, mask } = this, k = this.pr > 1.4 ? this.pr / 2 : this.pr, W = Math.round(this.w * k), H = Math.round(this.h * k); /* half as fine is enough for a soft glow, and a quarter of the work */ if (mask.width !== W || mask.height !== H) mask.setSize(W, H);
    /* only the part's own corner of the screen is touched */
    const b = sel.box, P = V(); let x0 = 1, x1 = -1, y0 = 1, y1 = -1, near = false; for (let i = 0; i < 8; i++) { P.set(i & 1 ? b.max.x : b.min.x, i & 2 ? b.max.y : b.min.y, i & 4 ? b.max.z : b.min.z).add(sel.cur).applyMatrix4(cam.matrixWorldInverse); if (P.z > -cam.near) near = true; P.applyMatrix4(cam.projectionMatrix); x0 = Math.min(x0, P.x); x1 = Math.max(x1, P.x); y0 = Math.min(y0, P.y); y1 = Math.max(y1, P.y); }
    if (near) x0 = y0 = -1, x1 = y1 = 1; const s = this.k, q = 20, sx = Math.max(0, (x0 + 1) / 2 * this.w - q), sy = Math.max(0, (y0 + 1) / 2 * this.h - q), ex = Math.min(this.w, (x1 + 1) / 2 * this.w + q), ey = Math.min(this.h, (y1 + 1) / 2 * this.h + q); if (ex <= sx || ey <= sy) return;
    r.setRenderTarget(mask); r.clear(); cam.layers.set(1); scene.overrideMaterial = this.flat; r.render(scene, cam); scene.overrideMaterial = null; r.setRenderTarget(null); cam.layers.set(0);
    const [a0, a1] = this.soft, w6 = Math.max(1, Math.round(this.w / 3)), h6 = Math.max(1, Math.round(this.h / 3)); if (a0.width !== w6 || a0.height !== h6) { a0.setSize(w6, h6); a1.setSize(w6, h6); }
    for (const [m, to] of [[this.small, a0], [this.blur, a1]]) { m.uniforms.px.value.set(1 / this.w, 1 / this.h); this.quad.material = m; r.setRenderTarget(to); r.clear(); r.render(this.top, cam); } this.quad.material = this.glow; r.setRenderTarget(null);
    this.glow.uniforms.px.value.set(1 / this.w, 1 / this.h); r.setScissorTest(true); r.setScissor(sx * s, sy * s, (ex - sx) * s, (ey - sy) * s); r.render(this.top, cam); r.setScissorTest(false);
  }
  /* every kind of surface is prepared once: there are only a handful, shared by all devices, so no device brings a pause of its own.
     Ahead of time (pause) one at a time and only in quiet moments; once somebody waits for them, one after the other */
  kinds(pause = null) {
    if (!pause) { this.kindsNow = true; this.kindsGo?.(); }
    return this.kindsP ||= (async () => {
      const { r, cam } = this, one = everywhere(body({ P: new Float32Array([0, 0, 0, 1, 0, 0, 0, 1, 0]), N: new Int16Array([0, 0, 32767, 0, 0, 0, 32767, 0, 0, 0, 32767, 0]), X: new Uint16Array([0, 1, 2]) })), k = new Kit(); k.text('A', 9, 9, 0, 0, 0); k.text('A', 9, 9, 0, 0, 0, 'y', { bg: '#fff' });
      const room = this.S.twin(), until = performance.now() + 6000, pace = () => this.kindsNow || !pause ? breath() : Promise.race([pause(), new Promise(f => { this.kindsGo = f; })]);
      for (const o of [...NAMES.map(n => new T.Mesh(one, mat(n, !CLEAR.has(n)))), ...k.labels]) {
        await pace(); if (this.dead) return; if (r.compileAsync) await Promise.race([r.compileAsync(o, cam, room).catch(() => {}), new Promise(f => setTimeout(f, Math.max(0, until - performance.now())))]); if (this.dead) return;
        /* and drawn once, a single dot on the still empty drawing */
        if (!this.parts.length) { room.add(o); o.frustumCulled = false; const l = cam.layers.mask; cam.layers.set(0); r.setViewport(0, 0, 1 / this.pr, 1 / this.pr); r.render(room, cam); r.clear(); r.setViewport(0, 0, this.w, this.h); cam.layers.mask = l; room.remove(o); }
      }
      k.labels.forEach(l => { l.geometry.dispose(); l.material.dispose(); }); this.marks(one).catch(() => {});
    })();
  }
  /* what marks the chosen part (its rim, line and glow) is got ready too, so the first touch on a part answers as fast as the tenth */
  async marks(one) {
    const { r, cam } = this, scene = new T.Scene() /* they are drawn apart from the lamps */, m = new T.Mesh(one, this.rim); m.frustumCulled = false; const step = async (o, to) => { await quiet(400); if (this.dead) return; r.setRenderTarget(to); const c = r.compileAsync?.(o, cam, scene); r.setRenderTarget(null); await Promise.race([c, new Promise(f => setTimeout(f, 2500))]).catch(() => {}); };
    await step(m, null); m.material = this.flat; await step(m, this.pickRT); for (const [q, to] of [[this.small, this.soft[0]], [this.blur, this.soft[1]], [this.glow, null]]) await step(new T.Mesh(this.quad.geometry, q), to); one.dispose();
  }
  /* draws something into a corner nobody sees: whatever it needs is then in the graphics memory */
  quietly(s, over) { const { r, cam } = this, l = cam.layers.mask; s.overrideMaterial = over; cam.layers.set(0); r.setRenderTarget(this.pickRT); r.clear(); r.render(s, cam); r.setRenderTarget(null); cam.layers.mask = l; s.overrideMaterial = null; }
  /* a device made ahead of time also hands its lists and lettering to the graphics ahead of time, a little at a time and only while nothing moves */
  async load(m, still) {
    if (m.loaded) return; const s = new T.Scene(), L = [...m.batches]; m.parts.forEach(g => g.traverse(o => { if (o.isMesh && (o.material.map || CLEAR.has(o.material.name))) L.push(o); }));
    for (const o of L) { if (!await still() || this.dead || m.batches.some(b => b.parent && b.parent !== s)) return; if (o.material.map) { this.r.initTexture(o.material.map); continue; } const q = new T.Mesh(o.geometry, this.flat), d = o.geometry.drawRange, n = d.count; q.frustumCulled = false; d.count = 3; s.add(q); this.quietly(s, null); s.remove(q); d.count = n; }
    m.loaded = true;
  }
  accent(hex) { this.acc = new T.Color(hex); this.rim.color.copy(this.acc); }
  /* ---------- device ---------- */
  /* list: the parts to show, each made of one or more base parts of the made device m. at: { id, dir, size } */
  show(list, m, at) {
    this.clear(); this.keen = performance.now() + 500; this.again = true; const need = new Set(list.flatMap(p => p.of)), W = WHERE.value; W.fill(0);
    list.forEach((p, i) => {
      const g = new T.Group(), q = { ...p, g, box: new T.Box3(), mid: V(), cur: V(), to: V(), out: V(...p.o), ids: [] }; g.matrixAutoUpdate = false; q.pick = new T.MeshBasicMaterial({ color: new T.Color().setRGB((i + 1) / 255, 0, 0, ''), toneMapped: false, side: T.DoubleSide }); this.parts.push(q);
      for (const k of p.of) { const c = m.parts.get(k); g.add(c); q.ids.push(c.userData.pid); W[c.userData.pid * 4 + 3] = 1; for (const o of c.children) q.box.union(o.geometry.boundingBox); } q.box.getCenter(q.mid); g.matrixWorldNeedsUpdate = true; this.scene.add(g);
    });
    this.batches = m.batches; for (const b of m.batches) this.scene.add(b); m.used = performance.now(); m.loaded = true;
    this.key = at.id; this.stage(list.flatMap(p => p.of).map(k => { const [x0, y0, z0, x1, y1, z1] = at.size[k]; return new T.Box3(V(x0, y0, z0), V(x1, y1, z1)); }), at.dir, need.size === m.parts.size ? at.size._ : null); this.draw(); trim([at.id]);
  }
  stage(list, dir, hull) {
    const box = new T.Box3(); list.forEach(b => box.union(b)); this.home = box; this.R = box.getSize(V()).length() / 2; this.o.minDistance = this.least = this.R * .06; this.o.maxDistance = this.R * 34; this.o.zoomSpeed = 1.1;
    const P = hull ? hull.reduce((a, x, i) => (i % 3 ? a : [...a, V(x, hull[i + 1], hull[i + 2])]), []) : list.flatMap(corners); const q = this.pad, key = [this.key, list.length, this.w, this.h, q.t | 0, q.r | 0, q.b | 0, q.l | 0].join(); this.dir = this.fits.get(key); if (!this.dir) this.fits.set(key, this.dir = this.best(P, dir)); this.stopCam(); const n = this.aim(), f = this.even(P, n); this.fly(f.at, f.d, n, 0); this.fitted = f;
  }
  /* one measure of size for every device. The box around it, as seen, fits the free part of the screen; a device that would fill that part from edge to edge
     (a case, a square board) stands back until it covers the same share as the others, which also leaves room to turn it. Nothing is stretched: only the distance changes */
  even(P, n) { const { w, h, pad: p } = this, W = Math.max(40, w - p.l - p.r), H = Math.max(40, h - p.t - p.b), f = this.fit(P, n, .93), k = Math.sqrt(f.w * f.h / (W * H) / .6); if (k > 1) f.d *= k; return f; }
  /* the device's own side, turned and raised a little where that shows it larger on this screen */
  best(P, [a, e]) {
    const F = new Float64Array(P.length * 3); P.forEach((q, i) => { F[i * 3] = q.x; F[i * 3 + 1] = q.y; F[i * 3 + 2] = q.z; }); const Q = new Float64Array(F.length), { w, h, pad: p } = this, W = Math.max(40, w - p.l - p.r), H = Math.max(40, h - p.t - p.b); let top = -1, to = [a, e];
    /* a long thin one is turned further, so it reaches into the depth instead of shrinking to fit across */
    const f0 = this.span(F, Q, Math.sin(a * rad) * Math.cos(e * rad), Math.sin(e * rad), Math.cos(a * rad) * Math.cos(e * rad)), thin = f0.w * f0.h / (W * H) < .42;
    for (const da of thin ? [0, -6, 6, -12, 12, -18, 18, -24, 24, -31, 31, -38, 38, -45, 45] : [0, -6, 6, -12, 12, -18, 18, -24, 24]) for (const de of thin ? [0, 5, 10, 15, 20, 26, 32] : [0, 5, 10, 15, 20]) {
      if (e + de > Math.max(e, 62)) continue; const f = this.span(F, Q, Math.sin((a + da) * rad) * Math.cos((e + de) * rad), Math.sin((e + de) * rad), Math.cos((a + da) * rad) * Math.cos((e + de) * rad)), s = Math.sqrt(Math.min(.6, f.w * f.h / (W * H))) * (1 - Math.abs(da) * .004 - de * .006); if (s > top + 1e-4) { top = s; to = [a + da, e + de]; }
    } return to;
  }
  /* the built pieces go back to the store; only the frame around them is thrown away */
  clear() { this.sel = this.hov = this.only = this.back = null; this.tweens.clear(); for (const b of this.batches) b.removeFromParent(); this.batches = []; for (const p of this.parts) { p.g.traverse(m => { m.layers.disable(1); m.layers.disable(2); }); [...p.g.children].forEach(c => c.removeFromParent()); this.scene.remove(p.g); p.pick.dispose(); } this.parts = []; }
  /* nothing moves any more: the picture is about to be replaced */
  quiet() { cancelAnimationFrame(this.raf); this.raf = 0; clearTimeout(this.rest); this.tweens.clear(); this.padT = this.camT = null; this.pd = this.pad; this.parts.forEach(p => { p.tw = null; }); }
  /* ---------- camera ---------- */
  /* the sheet for the still below, of the right size. Got ready in a quiet moment, so the first change of device is as quick as the later ones */
  layer(warm) { const g = this.still ||= document.createElement('canvas'), c = this.c, k = Math.min(1, 2 / this.pr), W = Math.round(c.width * k), H = Math.round(c.height * k); if (g.width === W && g.height === H) return; g.width = W; g.height = H; if (warm) { this.paint(); g.getContext('2d').drawImage(c, 0, 0, W, H); } }
  /* a still of what is on screen, laid over the drawing: the next device appears under it while it fades, so the lab is never empty */
  ghost() {
    if (!this.parts.length || this.asleep || this.dead) return; const c = this.c; this.layer(); const g = this.still; g.getAnimations().forEach(a => a.cancel()); g.className = 'gst'; const W = g.width, H = g.height, a = Math.round(c.width * this.k), b = Math.round(c.height * this.k), x = g.getContext('2d'); x.clearRect(0, 0, W, H); this.paint(); x.drawImage(c, 0, c.height - b, a, b, 0, 0, W, H); c.after(g);
    const end = () => g.remove();      /* its memory is used again for the next change, and let go when the lab is left */ return () => { const a = g.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 220, easing: 'ease-out', fill: 'forwards' }); a.onfinish = end; };
  }
  /* where the student is looking from, so the way back shows the same picture. Only for the same screen */
  place3() { return { w: this.w, h: this.h, p: this.cam.position.toArray(), t: this.o.target.toArray(), own: this.own() }; }
  seat(k) { if (!k || k.w !== this.w || k.h !== this.h) return false; this.stopCam(); this.o.target.fromArray(k.t); this.cam.position.fromArray(k.p); this.o.update(); this.fitted = k.own ? null : { at: this.o.target.clone(), d: this.cam.position.distanceTo(this.o.target) }; this.draw(); return true; }
  stopCam() { if (this.camT) { this.tweens.delete(this.camT); this.camT = null; } }
  fly(target, dist, dir, ms = 900, done) {
    this.stopCam(); this.fitted = null; const c = this.cam, o = this.o, p0 = c.position.clone().sub(o.target), d0 = p0.length() || 1, n0 = p0.normalize(), t0 = o.target.clone(), n1 = (dir || n0).clone().normalize(), s = this.clk;
    if (!ms) { o.target.copy(target); c.position.copy(target).addScaledVector(n1, dist); o.update(); this.draw(); return; }
    const ang = Math.atan2(n0.x, n0.z), ang1 = Math.atan2(n1.x, n1.z), el = Math.asin(Math.max(-1, Math.min(1, n0.y))), el1 = Math.asin(Math.max(-1, Math.min(1, n1.y))); let da = ang1 - ang; da = Math.atan2(Math.sin(da), Math.cos(da));
    this.camT = now => { const u = Math.min(1, Math.max(0, now - s) / ms), k = ease(u), a = ang + da * k, e = el + (el1 - el) * k; o.target.lerpVectors(t0, target, k); c.position.set(Math.sin(a) * Math.cos(e), Math.sin(e), Math.cos(a) * Math.cos(e)).multiplyScalar(d0 * (dist / d0) ** k).add(o.target); if (u >= 1) { this.camT = null; done?.(); } return u < 1; }; this.tweens.add(this.camT); this.draw();
  }
  /* the closest place from which all the points stay inside the free part of the screen, with the shape in its middle.
     Exact for a perspective picture: nearer points take more room than farther ones */
  fit(P, dir, fill = .95) {
    const { w, h, pad: p } = this, tv = Math.tan(this.cam.fov / 2 * rad), ax = Math.max(.12, (w - p.l - p.r) / h) * fill * tv, ay = Math.max(.12, (h - p.t - p.b) / h) * fill * tv, n = dir.clone().normalize(), rt = V(0, 1, 0).cross(n).normalize(), up = n.clone().cross(rt);
    const Q = P.map(q => [q.dot(rt), q.dot(up), q.dot(n)]), side = (k, a) => { let U = -1e9, L = -1e9; for (const q of Q) { U = Math.max(U, q[2] + q[k] / a); L = Math.max(L, q[2] - q[k] / a); } return (U + L) / 2; }; let z0 = 1e9, z1 = -1e9; for (const q of Q) { z0 = Math.min(z0, q[2]); z1 = Math.max(z1, q[2]); }
    const C = Math.max(side(0, ax), side(1, ay), z1 + this.R * .02), mid = k => { let lo = Math.min(...Q.map(q => q[k])), hi = Math.max(...Q.map(q => q[k])), m = 0, a = 0, b = 0; for (let i = 0; i < 22; i++) { m = (lo + hi) / 2; a = b = 0; for (const q of Q) { const v = (q[k] - m) / (C - q[2]); a = Math.max(a, v); b = Math.max(b, -v); } if (a > b) lo = m; else hi = m; } return [m, a + b]; }, [x, u] = mid(0), [y, v] = mid(1), z = (z0 + z1) / 2, s = h / 2 / tv;
    return { at: rt.multiplyScalar(x).addScaledVector(up, y).addScaledVector(n, z), d: C - z, w: u * s, h: v * s };
  }
  /* the same measure, only how wide and high it comes out: asked a hundred times for one device, so it makes no objects */
  span(F, Q, nx, ny, nz) {
    const { w, h, pad: p } = this, tv = Math.tan(this.cam.fov / 2 * rad), ax = Math.max(.12, (w - p.l - p.r) / h) * .95 * tv, ay = Math.max(.12, (h - p.t - p.b) / h) * .95 * tv, l = 1 / Math.hypot(nx, nz), rx = nz * l, rz = -nx * l, ux = ny * rz, uy = nz * rx - nx * rz, uz = -ny * rx, N = F.length;
    let U0 = -1e9, L0 = -1e9, U1 = -1e9, L1 = -1e9, z1 = -1e9, a0 = 1e9, b0 = -1e9, a1 = 1e9, b1 = -1e9;
    for (let i = 0; i < N; i += 3) { const x = F[i], y = F[i + 1], z = F[i + 2], s = x * rx + z * rz, t = x * ux + y * uy + z * uz, d = x * nx + y * ny + z * nz; Q[i] = s; Q[i + 1] = t; Q[i + 2] = d; U0 = Math.max(U0, d + s / ax); L0 = Math.max(L0, d - s / ax); U1 = Math.max(U1, d + t / ay); L1 = Math.max(L1, d - t / ay); z1 = Math.max(z1, d); a0 = Math.min(a0, s); b0 = Math.max(b0, s); a1 = Math.min(a1, t); b1 = Math.max(b1, t); }
    const C = Math.max((U0 + L0) / 2, (U1 + L1) / 2, z1 + this.R * .02), k = h / 2 / tv, one = (o, lo, hi) => { let a = 0, b = 0; for (let j = 0; j < 22; j++) { const m = (lo + hi) / 2; a = b = 0; for (let i = 0; i < N; i += 3) { const v = (Q[i + o] - m) / (C - Q[i + 2]); if (v > a) a = v; if (-v > b) b = -v; } if (a > b) lo = m; else hi = m; } return a + b; };
    return { w: one(0, a0, b0) * k, h: one(1, a1, b1) * k };
  }
  /* a part's outermost points where it stands now (or is on its way to) */
  points(p) { if (p.box.isEmpty()) return []; p.pts ||= p.g.children.flatMap(g => g.userData.pts); return p.pts.map(q => q.clone().add(p.to)); }
  now() { return (this.only ? [this.only] : this.parts).flatMap(p => this.points(p)); }
  aim() { const [a, e] = this.dir; return V(Math.sin(a * rad) * Math.cos(e * rad), Math.sin(e * rad), Math.cos(a * rad) * Math.cos(e * rad)); }
  /* measured on every part's own shape, so a spread-out device still fills the screen */
  all(n, ms) { const P = this.now(); if (!P.length) return; const f = this.even(P, n); this.fly(f.at, f.d, n, ms); this.fitted = f; }
  reset(now) { this.all(this.aim(), now ? 0 : 900); }
  side() { return this.cam.position.clone().sub(this.o.target).normalize(); }
  frame(ms = 900) { this.all(this.side(), ms); }
  focus(p) { const n = this.side(), f = this.fit(this.points(p), n, .72); this.fly(f.at, Math.max(this.R * .08, f.d), n, 900); }
  /* has the student moved closer or aside by hand since the device was last fitted to the screen? Then the view is left alone. Turning it round does not count */
  own() { const f = this.fitted; if (!f) return true; if (this.camT) return false; const d = this.cam.position.distanceTo(this.o.target); return Math.abs(d / f.d - 1) > .1 || this.o.target.distanceTo(f.at) > f.d * .05; }
  /* moves the view only as much as it takes to bring a part out from under the cards. Returns whether it moved */
  reveal(p) {
    const { cam, w, h, pad: q } = this, b = p.box.clone().translate(p.to), c = b.getCenter(V()), n = cam.position.clone().sub(this.o.target), D = n.length(); n.normalize(); cam.updateMatrixWorld(); this.view(q);
    const rt = V(0, 1, 0).cross(n).normalize(), up = n.clone().cross(rt), z = cam.position.clone().sub(c).dot(n), px = h / 2 / Math.tan(cam.fov / 2 * rad) / Math.max(z, this.R * .02), L = q.l + 10, T0 = q.t + 10, X = w - q.r - 10, Y = h - q.b - 10; let x0 = 1e9, x1 = -1e9, y0 = 1e9, y1 = -1e9;
    for (let i = 0; i < 8; i++) { const v = V(i & 1 ? b.max.x : b.min.x, i & 2 ? b.max.y : b.min.y, i & 4 ? b.max.z : b.min.z).project(cam), x = (v.x + 1) / 2 * w, y = (1 - v.y) / 2 * h; x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y); } this.view();
    if (x0 >= L - 6 && x1 <= X + 6 && y0 >= T0 - 6 && y1 <= Y + 6) return false; const k = Math.max((x1 - x0) / (X - L), (y1 - y0) / (Y - T0));
    if (k > 1) { this.fly(c, D * k * 1.05, n, 520); return true; }
    const dx = x0 < L ? L - x0 : x1 > X ? X - x1 : 0, dy = y0 < T0 ? T0 - y0 : y1 > Y ? Y - y1 : 0; this.fly(this.o.target.clone().addScaledVector(rt, -dx / px).addScaledVector(up, dy / px), D, n, 520); return true;
  }
  zoom(k) { const d = this.cam.position.distanceTo(this.o.target); this.fly(this.o.target.clone(), Math.min(this.o.maxDistance, Math.max(this.o.minDistance, d * k)), null, 320); }
  /* ---------- parts ---------- */
  move(p, to, ms = 700, after = 0) { const a = p.cur.clone(), b = to.clone(), v = V(), s = this.clk + after; p.to.copy(b); if (p.tw) this.tweens.delete(p.tw); if (!ms) { p.tw = null; this.place(p, b); this.draw(); return; } p.tw = now => { const u = Math.min(1, Math.max(0, now - s) / ms); if (u > 0) this.place(p, v.lerpVectors(a, b, ease(u))); if (u >= 1) p.tw = null; return u < 1; }; this.tweens.add(p.tw); this.draw(); }
  place(p, v) { p.cur.copy(v); p.g.position.copy(v); p.g.updateMatrix(); const W = WHERE.value; for (const i of p.ids) { W[i * 4] = v.x; W[i * 4 + 1] = v.y; W[i * 4 + 2] = v.z; } }
  /* which parts are drawn at all */
  lit() { const W = WHERE.value; for (const q of this.parts) { const on = !this.only || q === this.only; q.g.visible = on; for (const i of q.ids) W[i * 4 + 3] = on ? 1 : 0; } }
  /* one part alone in the room. The others are only not drawn: each keeps its place, and the view the student had is there on the way back */
  solo(p, ms = 700) { if (!this.only) this.back = this.place3(); this.only = p; this.hov = null; this.lit(); const P = this.points(p), b = new T.Box3().setFromPoints(P); this.o.minDistance = Math.min(this.least, b.getSize(V()).length() * .6); const n = this.side(), f = this.even(P, n); this.fly(f.at, f.d, n, ms); this.fitted = f; this.draw(); }
  /* with whole: back to where the student was looking from. Otherwise the caller moves the view */
  unsolo(whole = true, ms = 700) {
    if (!this.only) return false; const k = this.back, keep = () => { if (!this.only) this.o.minDistance = this.least; }; this.only = this.back = null; this.lit(); this.draw(); if (!whole) { keep(); return true; }
    if (k && k.w === this.w && k.h === this.h) { const t = V(...k.t), n = V(...k.p).sub(t), d = n.length(); this.fly(t, d, n, ms, keep); this.fitted = k.own ? null : { at: t, d }; } else { keep(); this.frame(ms); } return true;
  }
  explode(t, ms = 0) { const far = [...this.parts].sort((a, b) => b.out.length() - a.out.length()), step = ms ? Math.min(34, 380 / far.length) : 0; if (!t) far.reverse(); far.forEach((p, i) => this.move(p, p.out.clone().multiplyScalar(t), ms, i * step)); return ms + step * far.length; }
  isOut(p) { return p.to.length() > this.R * .004; }
  select(p) { if (this.sel) this.sel.g.traverse(m => m.layers.disable(1)); this.sel = p; p?.g.traverse(m => m.layers.enable(1)); this.draw(); }
  hover(p) { if (p === this.hov) return; if (this.hov) this.hov.g.traverse(m => m.layers.disable(2)); this.hov = p; p?.g.traverse(m => m.layers.enable(2)); this.draw(); }
  /* which part is under a pixel: the scene is drawn once into a single pixel, each part in its own colour */
  pickAt(x, y) {
    const { cam, r, w, h, pd: p } = this, cx = (p.l + (w - p.r)) / 2 - w / 2, cy = (p.t + (h - p.b)) / 2 - h / 2; if (!this.parts.length) return null;
    cam.setViewOffset(w, h, x - cx, y - cy, 1, 1); const keep = [], env = this.scene.environment;
    for (const q of this.parts) q.g.traverse(m => { if (m.isMesh) { keep.push([m, m.material]); m.material = q.pick; } });
    cam.layers.set(3); r.setRenderTarget(this.pickRT); r.setClearColor(0, 0); r.clear(); const tm = r.toneMapping; r.toneMapping = T.NoToneMapping; r.render(this.scene, cam); r.toneMapping = tm; r.readRenderTargetPixels(this.pickRT, 0, 0, 1, 1, this.px); r.setRenderTarget(null);
    keep.forEach(([m, a]) => { m.material = a; }); this.scene.environment = env; cam.layers.set(0); this.view();
    return this.parts[this.px[0] - 1] || null;
  }
  bind() {
    const c = this.c, at = e => { const b = c.getBoundingClientRect(); return [e.clientX - b.left, e.clientY - b.top]; }; let d = null, hT = 0; const ptrs = new Set(); addEventListener('pointerup', () => { this.fingers = 0; }); addEventListener('pointercancel', () => { this.fingers = 0; });
    const ray = (x, y, plane) => { const R = new T.Raycaster(), { w, h } = this; R.setFromCamera(new T.Vector2(x / w * 2 - 1, 1 - y / h * 2), this.cam); return R.ray.intersectPlane(plane, V()); };
    /* could the chosen part be under this place at all? Its box is asked before the graphics are */
    const near = (x, y) => { const R = new T.Raycaster(), { w, h, sel } = this; R.setFromCamera(new T.Vector2(x / w * 2 - 1, 1 - y / h * 2), this.cam); return R.ray.intersectsBox(sel.box.clone().translate(sel.cur).expandByScalar(this.R * .01)); };
    c.addEventListener('pointerdown', e => {
      ptrs.add(e.pointerId); this.fingers = 1; if (ptrs.size > 1) { if (d?.drag) this.drop(d.p); d = null; this.o.enabled = true; return; } if (e.button) return;
      const [x, y] = at(e), on = this.sel && !this.only && near(x, y), p = on ? this.pickAt(x, y) : null; d = { x, y, p, on, moved: false, drag: false, id: e.pointerId };
      /* the chosen part answers the finger; everything else turns the view */
      if (p && p === this.sel) { this.stopCam(); this.o.enabled = false; c.setPointerCapture(e.pointerId); const n = this.cam.getWorldDirection(V()), m = p.mid.clone().add(p.cur), pl = new T.Plane().setFromNormalAndCoplanarPoint(n, m), hit = ray(x, y, pl); if (hit) Object.assign(d, { pl, off: p.cur.clone().sub(hit) }); }
    });
    c.addEventListener('pointermove', e => {
      const [x, y] = at(e);
      if (d && e.pointerId === d.id) { if (!d.moved && Math.hypot(x - d.x, y - d.y) > (e.pointerType === 'mouse' ? 4 : 8)) { d.moved = true; if (d.pl) { d.drag = true; if (d.p.tw) { this.tweens.delete(d.p.tw); d.p.tw = null; } c.classList.add('grab'); this.on.drag?.(d.p); } } if (d.drag) { const hit = ray(x, y, d.pl); if (hit) { const v = hit.add(d.off); d.p.to.copy(v); this.place(d.p, v); this.moving(); } } return; }
      if (e.pointerType === 'mouse' && !e.buttons && !this.tweens.size && performance.now() - hT > 45) { hT = performance.now(); const p = this.pickAt(x, y); this.hover(p); this.on.hover?.(p, x, y); }
    });
    const up = e => { ptrs.delete(e.pointerId); if (!d || e.pointerId !== d.id) return; const k = d; d = null; this.o.enabled = true; c.classList.remove('grab'); if (k.drag) this.drop(k.p); else if (!k.moved && e.type === 'pointerup') this.on.pick?.(k.on ? k.p : this.pickAt(k.x, k.y)); };
    c.addEventListener('pointerup', up); c.addEventListener('pointercancel', up); c.addEventListener('pointerleave', () => { this.hover(null); this.on.hover?.(null); });
    c.addEventListener('dblclick', e => { const p = this.pickAt(...at(e)); if (p) this.focus(p); else this.all(this.aim(), 900); });
    c.addEventListener('webglcontextlost', () => { if (!this.dead) this.on.lost?.(); });
  }
  drop(p) { if (p.cur.length() < this.R * .035) this.move(p, V(), 260); this.on.drop?.(p); }
  dispose() { this.dead = true; clearTimeout(this.rest); cancelAnimationFrame(this.raf); this.ro.disconnect(); this.o.dispose(); this.clear(); this.S.dispose(); this.pickRT.dispose(); this.mask.dispose(); this.glow.dispose(); this.small.dispose(); this.blur.dispose(); this.soft.forEach(s => s.dispose()); this.flat.dispose(); this.quad.geometry.dispose(); this.r.dispose(); this.r.forceContextLoss(); this.c.remove(); }
}
