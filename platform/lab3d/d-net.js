/* cables and network devices of «مبادئ الاتصالات والشبكات», chapter 3 */
import { T, rrect, hole, slot, poly, rnd, V, rj45, usb, fan } from './comp.js';
import { board, ics, blocks, magnet, crystal, feed } from './guts.js';
import { switchBox, repeaterBox, bridgeBox, routerBox, modemBox, serverBox } from './d-boxes.js';
const { PI, cos, sin } = Math, H = PI / 2;
/* cables run along x, cut back in steps; lengths in mm at a scale that shows the layers (outer diameter about 60) */
const sleeve = (b, m, R, r, x0, x1, seg = 96) => b.lathe(m, [[r, x0], [R - .4, x0], [R, x0 + .4], [R, x1 - .4], [R - .4, x1], [r, x1], [r, x0]], 0, 0, 0, 'x', seg);
export const COAX = [
  { id: 'core', n: 'السلك الموصل', e: 'Copper Conductor', s: ['c', 60], t: 'سلك موصل من النحاس في مركز القابلو.', o: [150, 0, 0], f: b => { b.cyl('copper', 5.4, 300, 20, 0, 0, 'x', 72); b.lathe('copper', [[5.4, 170], [4.4, 171], [0, 171]], 0, 0, 0, 'x', 72); } },
  { id: 'ins', n: 'العازل البلاستيكي', e: 'Plastic Insulator', s: ['c', 60], t: 'عازل من البلاستك يحيط بالسلك الموصل.', o: [70, 0, 0], f: b => sleeve(b, 'dielectric', 19, 5.6, -130, 110) },
  { id: 'mesh', n: 'الشبكة الشعرية', e: 'Shield', s: ['c', 60], t: 'طبقة من الأسلاك الشعرية تلف على العازل وتحيط به.', o: [-14, 0, 0], f: b => { const R = 20.6, N = 20, L0 = -130, L1 = 56; for (const s of [-1, 1]) for (let i = 0; i < N; i++) for (let w = 0; w < 3; w++) { const P = [], a0 = i / N * PI * 2 + w * .052; for (let k = 0; k <= 44; k++) { const x = L0 + (L1 - L0) * k / 44, a = a0 + s * k * .118, r = R + .55 * cos((k * .118 * N / PI + (s > 0 ? 0 : PI))) + .2; P.push(V(x, r * cos(a), r * sin(a))); } b.tube('copper', P, .52, 88, 6); } } },
  { id: 'jack', n: 'الغلاف الخارجي PVC', e: 'PVC Jacket', s: ['c', 60], t: 'مادة بلاستيكية عازلة من كلوريد البولي فينيل PVC تغلف القابلو.', o: [-120, 0, 0], f: b => { sleeve(b, 'jacket', 28, 22.4, -130, 0); b.at(-66, 0, 0, k => k.text('COAXIAL CABLE', 92, 9, 0, 0, 28.1, 'z', { fg: '#dfe2e5', size: .8 })); } }
];
const PC4 = [['wBlue', 'الأزرق'], ['wOrange', 'البرتقالي'], ['wGreen', 'الأخضر'], ['wBrown', 'البني']];
const pair = (i, col) => b => { const a = i * H + PI / 4, C = 9.4, dy = C * cos(a), dz = C * sin(a), sp = i === 0 || i === 1 ? 1 : -1; for (const q of [0, 1]) { const P = [], n = 90; for (let k = 0; k <= n; k++) { const u = k / n, x = -128 + 240 * u, f = Math.max(0, (u - .58) / .42), tw = u * 40 * (1 + i * .12) + q * PI, r = 3.7; P.push(V(x + f * 6, dy * (1 + f * f * 3.4) + r * cos(tw), dz * (1 + f * f * 3.4) + r * sin(tw) * 1)); } b.tube(q ? 'wWhite' : col, P, 3.4, 260, 14); if (q) { const S = P.map((p, k) => V(p.x, p.y + 3.42 * cos(k * .9), p.z + 3.42 * sin(k * .9))); b.tube(col, S, .5, 360, 5); } const e = P[P.length - 1], d = e.clone().sub(P[P.length - 2]).normalize(); b.tube('copper', [e.clone().addScaledVector(d, -1), e.clone().addScaledVector(d, 6), e.clone().addScaledVector(d, 13)], 1.5, 12, 14); } };
export const TP = [
  ...PC4.map(([c, n], i) => ({ id: 'p' + i, n: `الزوج ${n}`, e: 'Twisted Pair', s: ['c', 61], t: 'سلكان معزولان يبرم أحدهما على الآخر. يتكون القابلو المجدول من عدة أسلاك يلف كل زوج منها على حدة.', o: [40, [38, -38, -38, 38][i], [38, 38, -38, -38][i]], f: pair(i, c) })),
  { id: 'foil', n: 'الغلاف المعدني', e: 'Shield (STP)', s: ['c', 62], t: 'الغلاف الذي يميز قابلو STP عن قابلو UTP، كما يظهر في الشكل (3–13).', o: [0, 92, 0], f: b => { sleeve(b, 'foil', 21.6, 21, -128, -4, 72); const P = []; for (let i = 0; i < 5; i++) b.lathe('foil', [[21.7, -110 + i * 24], [22, -109 + i * 24], [21.7, -108 + i * 24]], 0, 0, 0, 'x', 72); void P; } },
  { id: 'jack', n: 'الغلاف البلاستيكي', e: 'Plastic Jacket', s: ['c', 61], t: 'مادة بلاستيكية تغلف أزواج الأسلاك المجدولة.', o: [-110, 0, 0], f: b => { sleeve(b, 'jacketGrey', 26, 22.6, -128, -36); b.text('TWISTED PAIR', 76, 8, -82, 0, 26.1, 'z', { fg: '#4a4f55', size: .8 }); } }
];
export const FIBER = [
  { id: 'core', n: 'القلب', e: 'Core', s: ['c', 62], t: 'زجاج رفيع أسطواني ينتقل فيه الضوء، ويصنع من السليكا المطعمة بالجرمانيوم.', o: [150, 0, 0], f: b => { b.cyl('core', 6, 300, 20, 0, 0, 'x', 72); b.lathe('core', [[6, 170], [5.4, 170.8], [0, 171]], 0, 0, 0, 'x', 72); } },
  { id: 'clad', n: 'العاكس', e: 'Cladding', s: ['c', 62], t: 'مادة أسطوانية تحيط باللب الزجاجي وتحفظ الضوء في مركز الليف. معامل انكسارها أصغر من معامل انكسار القلب، فيحصل الانعكاس الداخلي الكلي.', o: [60, 0, 0], f: b => sleeve(b, 'clad', 19, 6.2, -130, 100) },
  { id: 'buf', n: 'الغطاء الواقي', e: 'Buffer Coating', s: ['c', 62], t: 'غلاف بلاستيكي يحمي الليف البصري من الرطوبة ومن الضرر والكسر.', o: [-70, 0, 0], f: b => { sleeve(b, 'orange', 27, 19.4, -130, 20); b.text('OPTICAL FIBER', 86, 9, -56, 0, 27.1, 'z', { fg: '#fff4ea', size: .8 }); } }
];
/* ---------- devices ---------- */
const feet = (b, w, d) => { for (const x of [-1, 1]) for (const z of [-1, 1]) b.cyl('rubber', 5, 3, x * (w / 2 - 12), 1.5, z * (d / 2 - 12), 'y', 32); };
const dc = b => { b.lathe('black', [[1.3, 1.4], [1.3, -8], [5, -8], [5, 1.4], [1.3, 1.4]], 0, 7, 0, 'z', 44); b.cyl('chrome', .95, 8, 0, 7, -2, 'z', 20); };
const box = (b, w, h, d, m, vents = true) => { b.box(m, w, h, d, 0, h / 2 + 3, 0, 4); feet(b, w, d); if (vents) for (const s of [-1, 1]) for (let i = 0; i < 12; i++) b.box('hole', .1, h * .4, 2, s * (w / 2 + .02), h / 2 + 3, (i - 5.5) * d * .055, 0); };
const front = (b, w, h, d, m) => b.box(m, w - 10, h - 9, 1.4, 0, h / 2 + 3, d / 2 + .1, .6);
const ports = (n, rows, w, y) => b => { for (let r = 0; r < rows; r++) for (let i = 0; i < n; i++) b.at((i - (n - 1) / 2) * 16.6 + w + Math.floor(i / 4) * 3 - Math.floor((n - 1) / 4) * 1.5, y + r * 14.4, 0, k => rj45(k)); };
const HB = 10.6, SIG = [[-10, 8, 30, 30, 'HUB CONTROLLER'], [-52, 12, 16, 16, 'PHY'], [30, 10, 14, 10, '', 'so']], inner = p => /cov|sig|feed|brd/.test(p.id), turned = f => b => b.at(-250, 0, 130, k => k.at(0, 0, 0, f, 0, PI)), at = (x, z, fn, q = 0) => b => b.at(x, 0, z, k => fn(k, q));
export const HUB = [
  { id: 'led', n: 'ثنائيات الإصدار الضوئي', e: 'LEDs', s: ['c', 55], t: 'مجموعة في واجهة المجمع تشير إلى حالة كل منفذ من منافذ الشبكة، وإلى حجم المرور عبر الشبكة.', o: [0, 30, 70], f: b => { for (let i = 0; i < 8; i++) for (const r of [0, 1]) { b.box(r ? 'ledGreen' : i % 3 ? 'ledGreen' : 'ledAmber', 5, 2.6, 3, -64 + i * 13, 17 + r * 7, 66.6, .5); } } },
  { id: 'ports', n: 'منافذ الشبكة', e: 'Ports', s: ['c', 56], t: 'المنافذ في الجهة الخلفية التي يوصل بواسطتها كل جهاز في الشبكة. المجمعات عادة بين 8 و12 منفذًا (ص 55).', o: [0, 30, -80], f: b => b.at(-16, 0, -67, k => ports(8, 1, 0, 11)(k), 0, PI) },
  { id: 'pwr', n: 'منفذ توصيل الكهرباء', e: 'Power Inlet', s: ['c', 56], t: 'منفذ في الجهة الخلفية لتوصيل المجمع بالكهرباء.', o: [40, 30, -80], f: b => b.at(78, 11, -66, dc, 0, PI) },
  { id: 'cov', n: 'الغطاء العلوي', e: 'Top Cover', s: ['c', 55], o: [0, 170, 0], f: b => { b.box('graphite', 190, 3, 134, 0, 37.5, 0, 1.4); b.text('HUB', 40, 11, -66, 39.1, 30, 'y', { fg: '#c9ccd0', align: 'left', weight: 800 }); } },
  { id: 'sig', n: 'دائرة توليد الإشارات', e: 'Signal Regeneration Circuit', s: ['c', 55], o: [0, 124, 10], f: b => b.at(0, HB, 0, k => { ics(k, SIG); crystal(k, 24, 34); for (let i = 0; i < 4; i++) magnet(k, -49 + i * 22, -38, 19, 9); }) },
  { id: 'feed', n: 'دائرة التغذية الكهربائية', e: 'Power Circuit', s: ['c', 56], o: [40, 88, -10], f: b => b.at(64, HB, -34, k => feed(k, 0, 0)) },
  { id: 'brd', n: 'اللوحة الإلكترونية', e: 'Circuit Board', s: ['c', 55], o: [0, 50, 0], f: b => b.at(0, HB, -2, k => board(k, 180, 118, { seed: 5, n: 60, lines: 64, name: 'HUB', keep: [...blocks(SIG), [66, -32, 50, 36], [-16, -36, 90, 18]] })) },
  { id: 'body', n: 'المجمع', e: 'Hub', s: ['c', 54], t: 'جهاز لتوصيل مجموعة من أجهزة الحاسوب مع بعضها في حيز مكاني صغير. المجمعات النشطة تعيد توليد إشارات البيانات وإرسالها كما يعمل المكرر.', o: [0, -26, 0], f: b => { const w = 190, h = 36, d = 134; b.box('graphite', w, 2, d, 0, 4, 0, .8); for (const s of [-1, 1]) { const q = rrect(d, h, 2); for (let i = 0; i < 14; i++) q.holes.push(slot((i - 6.5) * 6.5, 1, 2.4, 16)); b.ex('graphite', q, 2, s * (w / 2 - 1) - 1, h / 2 + 3, 0, 'x', .3); } const f = rrect(w, h, 2); for (let i = 0; i < 8; i++) for (const r of [0, 1]) f.holes.push(slot(-64 + i * 13, -4 + r * 7, 5.4, 3)); b.ex('graphite', f, 2, 0, h / 2 + 3, d / 2 - 1, 'z', .3); const r = rrect(w, h, 2); r.holes.push(slot(-16, -3.4, 137, 14.4)); r.holes.push(hole(78, -3, 5.4)); b.at(0, h / 2 + 3, -d / 2 + 1, k => k.ex('graphite', r, 2, 0, 0, 0, 'z', .3), 0, 0); feet(b, w, d); for (let i = 0; i < 8; i++) b.text(String(i + 1), 5, 4, -64 + i * 13, 32, 68.2, 'z', { fg: '#c9ccd0' }); } }
];
const cable = (pts, col = 'jacketBlue') => b => { b.tube(col, pts, 3, 120, 14); const plug = (p, q) => { const d = V(...p).sub(V(...q)).normalize(), m = new T.Matrix4().makeBasis(V(0, 1, 0).cross(d).normalize(), V(0, 1, 0), d).setPosition(V(...p)); b.frame(m, k => { k.box(col, 11, 9, 18, 0, 0, -6, 1.6); k.box('glass', 11.6, 8, 21, 0, 0, 12, .6); for (let i = 0; i < 8; i++) k.box('gold', .5, 3, 6, (i - 3.5) * 1.02, 3, 18, .05); k.box('glass', 6, 1.2, 15, 0, 5, 12, .3); }); }; plug(pts[0], pts[1]); plug(pts[pts.length - 1], pts[pts.length - 2]); };
export const NET = [
  { id: 'hub', n: 'المجمع', e: 'Hub', s: ['c', 54], open: 'hub', t: 'جهاز لتوصيل مجموعة من أجهزة الحاسوب مع بعضها في حيز مكاني صغير، ويكرر الإشارة المرسلة إلى الأجهزة المتصلة به.', o: [-60, 130, 60], f: turned(b => HUB.forEach(p => inner(p) || p.f(b))) },
  { id: 'switch', n: 'المبدل', e: 'Switch', s: ['c', 56], t: 'الجيل المتطور للمجمعات. فيه عدد أكبر من المنافذ ومنفذ سريع واحد على الأقل، ويعطي كل البوابات السرعة القصوى.', o: [30, 150, 60], f: at(20, 100, switchBox) },
  { id: 'rep', n: 'مكرر الإشارة', e: 'Repeater', s: ['c', 57], t: 'يعمل في المستوى المادي. يقوي الإشارة ويكررها لزيادة المسافة التي يمتد إليها القابلو.', o: [-60, 110, 160], f: at(-230, 320, repeaterBox) },
  { id: 'bridge', n: 'الجسر', e: 'Bridge', s: ['c', 58], t: 'يربط شبكتي LAN بحيث تعملان كشبكة واحدة، وينشئ جدول توجيه بالعناوين الفعلية للأجهزة، ويحد من ازدحام الشبكة.', o: [0, 110, 190], f: at(-50, 330, bridgeBox) },
  { id: 'router', n: 'الموجه', e: 'Router', s: ['c', 59], t: 'يستخدم في شبكات WAN، وداخل شبكات LAN عند اختلاف أرقام الشبكات، للبحث عن أفضل وأسرع مسار بين المرسل والمستقبل.', o: [110, 130, 160], f: at(170, 320, routerBox) },
  { id: 'modem', n: 'المودم', e: 'Modem', s: ['c', 71], t: 'يحول الإشارات الرقمية إلى تماثلية وبالعكس ليصبح إرسال البيانات ممكنًا على خطوط الهاتف.', o: [170, 120, 60], f: at(300, 110, modemBox) },
  { id: 'server', n: 'خادم الشبكة', e: 'Network Server', s: ['c', 67], t: 'نظام حاسوبي متصل بشبكة، متخصص في أداء وظيفة معينة وتلبية طلبات الحواسيب الأخرى، ومصمم للعمل فترات طويلة بلا انقطاع.', o: [0, 120, -260], f: at(-150, -220, serverBox) },
  { id: 'cable', n: 'القابلو المجدول', e: 'Twisted Pair Cable', s: ['c', 61], open: 'twisted', t: 'أحد أنواع القابلوات المستخدمة في ربط شبكات الإيثرنت.', o: [120, 40, 260], f: cable([[8, 18, 212], [10, 18, 236], [30, 10, 250], [70, 4, 240], [130, 4, 232], [190, 4, 440], [226, 8, 470], [226, 19, 442], [226, 19, 432]]) },
  /* the lid and the board of each device */
  { id: 'hubc', n: 'غطاء المجمع', e: 'Hub Cover', s: ['c', 55], o: [-60, 290, 60], f: turned(b => HUB.find(p => p.id === 'cov').f(b)) },
  { id: 'hubb', n: 'لوحة المجمع الإلكترونية', e: 'Hub Board', s: ['c', 55], o: [-60, 205, 60], f: turned(b => HUB.forEach(p => /sig|feed|brd/.test(p.id) && p.f(b))) },
  { id: 'switchc', n: 'غطاء المبدل', e: 'Switch Cover', s: ['c', 56], o: [30, 330, 60], f: at(20, 100, switchBox, 1) },
  { id: 'switchb', n: 'المعالج الداخلي ولوحة المبدل', e: 'Internal Processor and Board', s: ['c', 56], o: [30, 236, 60], f: at(20, 100, switchBox, 2) },
  { id: 'repc', n: 'غطاء المكرر', e: 'Repeater Cover', s: ['c', 57], o: [-60, 230, 160], f: at(-230, 320, repeaterBox, 1) },
  { id: 'repb', n: 'دائرة تقوية الإشارة', e: 'Signal Amplifying Circuit', s: ['c', 57], o: [-60, 170, 160], f: at(-230, 320, repeaterBox, 2) },
  { id: 'bridgec', n: 'غطاء الجسر', e: 'Bridge Cover', s: ['c', 58], o: [0, 240, 190], f: at(-50, 330, bridgeBox, 1) },
  { id: 'bridgeb', n: 'ذاكرة الجسر ولوحته', e: 'Bridge Memory and Board', s: ['c', 57], o: [0, 174, 190], f: at(-50, 330, bridgeBox, 2) },
  { id: 'routerc', n: 'غطاء الموجه', e: 'Router Cover', s: ['c', 59], o: [110, 300, 160], f: at(170, 320, routerBox, 1) },
  { id: 'routerb', n: 'لوحة الموجه الإلكترونية', e: 'Router Board', s: ['c', 59], o: [110, 212, 160], f: at(170, 320, routerBox, 2) },
  { id: 'modemc', n: 'غطاء المودم', e: 'Modem Cover', s: ['c', 71], o: [170, 250, 60], f: at(300, 110, modemBox, 1) },
  { id: 'modemb', n: 'المضمن وكاشف التضمين', e: 'Modulator and Demodulator', s: ['c', 71], o: [170, 184, 60], f: at(300, 110, modemBox, 2) },
  { id: 'serverc', n: 'الغطاء الجانبي للخادم', e: 'Server Side Panel', s: ['c', 67], o: [490, 120, -260], f: at(-150, -220, serverBox, 1) },
  { id: 'serverb', n: 'لوحة الخادم والمعالجات والذاكرة', e: 'Server Board', s: ['c', 67], o: [280, 120, -260], f: at(-150, -220, serverBox, 2) },
  { id: 'serverd', n: 'أقراص الخادم الصلبة', e: 'Server Hard Disks', s: ['c', 67], o: [180, 150, -60], f: at(-150, -220, serverBox, 3) },
  { id: 'serverp', n: 'مجهز قدرة الخادم', e: 'Server Power Supply', s: ['c', 67], o: [180, 90, -340], f: at(-150, -220, serverBox, 4) }
];
