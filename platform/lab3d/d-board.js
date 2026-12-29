/* motherboard, processor, memory. Layout follows figure 3-6 of «تجميع الحاسوب» (p. 82) */
import { T, rrect, hole, slot, poly, rnd, V, chip, smd, ecap, fan, heatsink, rj45, usb, dsub, minidin, jack, edgeSlot, dimmSlot, pinHeader, jumper, molex, pcb, traces, parts } from './comp.js';
const { PI } = Math, H = PI / 2;
/* every placed piece also blocks traces and small parts under it: x, z, width, depth */
const BLOCK = [[-26, -82, 74, 74], [-20, 2, 48, 48], [58, -76, 50, 150], [101, -108, 16, 60], [99, -38, 32, 62], [99, 28, 14, 62], [-36, 34, 78, 12], [-46, 56, 92, 12], [-46, 76, 92, 12], [-46, 96, 92, 12], [-26, 132, 146, 14], [62, 62, 40, 40], [98, 84, 24, 24], [66, 112, 26, 26], [28, 112, 24, 14], [92, 140, 48, 12], [-108, -66, 34, 170], [-70, -138, 14, 14]];
const ear = [[-114, -146], [-114, 12], [-114, 144], [38, -146], [38, 12], [38, 144], [114, -146], [114, 12], [114, 144]];
export const mbBoard = (b, lite) => {
  const s = rrect(244, 305, 2); ear.forEach(([x, z]) => s.holes.push(hole(x, -z, 2)));
  pcb(b, s); ear.forEach(([x, z]) => { b.ring('tin', 4.4, 2, .06, x, .03, z, 'y', 40); for (let i = 0; i < 8; i++) b.cyl('hole', .3, .04, x + 3.3 * Math.cos(i * PI / 4), .07, z + 3.3 * Math.sin(i * PI / 4), 'y', 10); });
  traces(b, 'trace', 244, 305, lite ? 90 : 250, 41, { block: ear.map(([x, z]) => [x, z, 12, 12]) });
  parts(b, 240, 300, 330, 77, BLOCK.concat(ear.map(([x, z]) => [x, z, 12, 12])));
  for (const [x, z, r, h] of [[-62, -132, 4, 12], [-50, -136, 4, 12], [-38, -136, 4, 12], [-26, -136, 4, 12], [-14, -136, 4, 12], [-2, -136, 4, 12], [16, -98, 4, 12], [16, -86, 4, 12], [16, -74, 4, 12], [16, -62, 4, 12], [18, 20, 3.2, 9], [84, -140, 3.2, 9], [10, 58, 3.2, 9], [10, 80, 3.2, 9], [10, 100, 3.2, 9], [70, 136, 3.2, 9], [30, 60, 3.2, 9], [112, 58, 3.2, 9]]) ecap(b, x, z, r, h, 'black');
  b.text('MOTHERBOARD', 58, 6, 80, .06, 126, 'y', { fg: '#cfe5d8', size: .8 });
  for (const [t, x, z, w] of [['CPU SOCKET', -26, -47, 26], ['NORTH BRIDGE', -20, 29, 28], ['SOUTH BRIDGE', 62, 84, 30], ['AGP', -84, 34, 12], ['PCI 1', 6, 56, 13], ['PCI 2', 6, 76, 13], ['PCI 3', 6, 96, 13], ['ISA', 54, 132, 10], ['BIOS', 98, 70, 12], ['CMOS', 66, 97, 14], ['JUMPER', 28, 122, 18], ['ATX 12V', -70, -128, 18]]) b.text(t, w, 3.4, x, .06, z, 'y', { fg: '#cfe5d8', size: .82, weight: 600 });
};
/* the buses: copper lines that tie processor, bridges, memory and slots together, drawn as separate bundles */
export const mbBus = b => {
  const run = (n, f, w = .36) => { for (let i = 0; i < n; i++) b.ribbon('copper', f(i), w, .06); };
  run(26, i => { const o = (i - 12.5) * 1.1; return [[-24 + o, -50], [-24 + o, -38 + Math.abs(o) * .3], [-20 + o * .9, -32 + Math.abs(o) * .3], [-20 + o * .9, -18]]; });                /* processor - north bridge */
  run(30, i => { const o = i * 1.05; return [[2, -13 + o], [10 + o * .35, -13 + o], [22 + o * .35, -25 + o], [26 + o * .35, -40 - o * .5], [36, -50 - o * 2.6]]; });         /* north bridge - memory */
  run(18, i => { const o = (i - 8.5) * 1.4; return [[-20 + o, 22], [-20 + o * 1.2, 26], [-34 + o * 2.6, 28.6]]; });                                                             /* north bridge - AGP */
  run(16, i => { const o = i * 1.1; return [[3, 4 + o], [16, 4 + o], [44 - o * .4, 32 + o * .6], [44, 48 + o * .9]]; });                                                       /* north bridge - south bridge */
  run(20, i => { const o = i * 1; return [[62 - 9 + o, 46], [62 - 9 + o, 26 + o * .4], [80 + o * .5, 8], [84, 0 - o * 2.6], [90, -6 - o * 2.6]]; });                          /* south bridge - IDE */
  run(14, i => { const o = i * 1.1; return [[45, 56 + o], [30 - o * .5, 56 + o], [16 - o * .4, 68 + o * 1.8], [0, 70 + o * 1.8]]; });                                          /* south bridge - PCI */
  run(10, i => { const o = i * 1.1; return [[70 + i, 80], [70 + i, 86 + o * .4], [84, 86 + o * .8], [88, 84 + o * .7]]; });                                                      /* south bridge - BIOS */
};
export const cpuSocket = b => {
  const s = rrect(52, 52, 1); s.holes.push(slot(0, 0, 15, 15)); b.ex('cream', s, 4.6, 0, 0, 0, 'y', .3);
  const G = 1.27, N = 38, P = []; for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) { const x = (i - (N - 1) / 2) * G, z = (j - (N - 1) / 2) * G; if (Math.abs(x) < 9 && Math.abs(z) < 9) continue; if (i + j < 2) continue; P.push([x, z]); }
  P.forEach(([x, z]) => b.pad('hole', .34, 0, x, 4.63, z, 10));
  b.box('cream', 7, 4.6, 52, 29, 2.3, 0, .4); b.tube('chrome', [[29.5, 5.6, 24], [29.5, 5.6, 0], [29.5, 5.6, -20], [29.5, 5.6, -25], [28, 5.4, -26.5]], 1, 40); b.box('chrome', 3, 1.4, 5, 30.5, 5.6, 25, .4); b.text('▲', 4, 4, -23, 4.7, 23.6, 'y', { fg: '#8a8674' });
};
export const cpuChip = b => { /* pins under a square package */
  b.box('pcb', 49, 1.5, 49, 0, 1, 0, .15);
  const s = rrect(38, 38, 2.5); b.ex('alu', s, 1, 0, 1.75, 0, 'y', .3); b.ex('alu', rrect(33, 33, 2), 1.5, 0, 2.6, 0, 'y', .35);
  b.text('PROCESSOR\nCPU', 24, 10, 0, 4.13, -3, 'y', { fg: '#4a4e54', size: .66 }); b.text('▲', 3.4, 3.4, -22.2, 1.78, 22.2, 'y', { fg: '#e6b45a' });
  const G = 1.27, N = 38; for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) { const x = (i - (N - 1) / 2) * G, z = (j - (N - 1) / 2) * G; if (Math.abs(x) < 9 && Math.abs(z) < 9) continue; if (i + j < 2) continue; b.cyl('gold', .24, 2.9, x, -1.2, z, 'y', 6); }
};
export const cpuSink = b => { heatsink(b, 68, 68, 34, 23, { base: 7, cross: 3, t: 1.1 }); b.box('copper', 34, 1.2, 34, 0, -.4, 0, .2); for (const s of [-1, 1]) { b.tube('chrome', [[s * 4, 9, -34], [s * 4, 9, -38], [s * 4, 1, -42]], 1.1, 20); b.tube('chrome', [[s * 4, 9, 34], [s * 4, 9, 38], [s * 4, 1, 42]], 1.1, 20); } };
export const cpuFan = b => { fan(b, 68, 16, { n: 7, label: 'CPU FAN' }); [['wBlack', 0], ['wRed', 1], ['wYellow', 2]].forEach(([c, i]) => b.tube(c, [[30, -6, 20 + i * 1.7], [38, -8, 22 + i * 1.7], [44, -18, 18 + i * 1.7], [50, -34, 14 + i * 1.7]], .75, 40, 8)); b.box('white', 5, 9, 9, 50, -38, 15.7, .4); };
export const ramStick = (b, face = 1) => { /* stands on its edge, length along x */
  const s = new T.Shape(); s.moveTo(-66.7, 0); s.lineTo(-4.2, 0); s.absarc(-2.4, 2.2, 1.8, PI, 0, true); s.lineTo(-.6, 0); s.lineTo(66.7, 0); s.lineTo(66.7, 14); s.absarc(66.7, 17.2, 1.9, -H, H, true); s.lineTo(66.7, 30); s.lineTo(-66.7, 30); s.lineTo(-66.7, 19); s.absarc(-66.7, 17.2, 1.9, H, -H, true); s.closePath();
  b.ex('pcb', s, 1.27, 0, 0, -.635, 'z', .08);
  for (const q of [1, -1]) { for (let i = 0; i < 92; i++) { const x = -64.8 + i * 1.424; if (Math.abs(x + 2.4) < 2.6) continue; b.box('gold', .95, 3.6, .06, x, 2.2, q * .65, 0); } for (let i = 0; i < 26; i++) b.at(-60 + i * 4.8, 7.4, q * .64, k => smd(k, i % 3 ? 'r' : 'c', 0, 0), q * H); }
};
export const ramChips = b => { for (const q of [1, -1]) for (let i = 0; i < 8; i++) b.at(-57 + i * 16.2 + (i > 3 ? 2 : 0), 18.5, q * .64, k => chip(k, 10.2, 18.4, 1, { kind: 'so', n: 0, text: 'SDRAM', body: 'chip' }), q * H, 0, q > 0 ? 0 : PI); };
export const ramFull = b => { ramStick(b); ramChips(b); b.text('MEMORY  RAM', 40, 4.4, 30, 27.4, .7, 'z', { fg: '#e8f2ea' }); };
export const plcc = b => { b.box('black', 19, 3.6, 21.5, 0, 1.8, 0, .4); b.box('hole', 14.6, .1, 17, 0, 3.6, 0, 0); };
export const biosChip = b => { plcc(b); b.box('chip', 14, 2.6, 16.4, 0, 3.6, 0, .3); for (let i = 0; i < 9; i++) for (const s of [-1, 1]) b.box('tin', .5, 1.6, .7, s * 7.1, 3.2, (i - 4) * 1.6, .1); for (let i = 0; i < 7; i++) for (const s of [-1, 1]) b.box('tin', .7, 1.6, .5, (i - 3) * 1.6, 3.2, s * 8.3, .1); b.box('paper', 11.5, .08, 12, 0, 4.92, 0, 0); b.text('BIOS\nROM', 10, 9, 0, 4.98, 0, 'y', { fg: '#23272c', size: .66 }); };
export const battery = b => { b.lathe('black', [[12.4, 0], [12.4, 5], [10.6, 5], [10.6, 1.4], [0, 1.4]], 0, 0, 0, 'y', 64); b.box('black', 8, 5, 6, -12, 2.5, 0, .4); b.lathe('steel', [[10.1, 1.6], [10.1, 4.4], [9.6, 4.9], [0, 4.9]], 0, 0, 0, 'y', 80); b.tube('chrome', [[-13, 5, 0], [-9, 5.8, 0], [-4, 5.3, 0]], .7, 16); b.box('chrome', 3.4, .5, 5, 11, 5.2, 0, .1); b.text('+\n3V  CR2032', 13, 8, 0, 4.95, 0, 'y', { fg: '#5a5f66', size: .6 }); };
export const nbChip = b => { chip(b, 34, 34, 1.7, { kind: 'bga', text: 'NORTH BRIDGE' }); };
export const nbSink = b => heatsink(b, 40, 40, 26, 11, { base: 3.4, m: 'alu', cross: 6, t: 1.4 });
export const sbChip = b => chip(b, 31, 31, 1.6, { kind: 'bga', text: 'SOUTH BRIDGE' });
const JB = b => { for (let i = 0; i < 3; i++) b.at(-7 + i * 7, 0, 0, k => { pinHeader(k, 3, 1, { h: 8.5 }); k.at(-1.27, 2.6, 0, q => jumper(q, ['blue', 'red', 'yellow'][i])); }, 0, H); };
const FP = b => pinHeader(b, 10, 2, { skip: [9] });
const fpCol = b => { ['red', 'red', 'green', 'green', 'blue', 'blue', 'yellow', 'yellow', 'orange'].forEach((c, i) => b.box(c, 2.3, .5, 5.2, (i - 4.5) * 2.54, 2.6, 0, .1)); };
/* ports sit on the left edge and open towards -x */
const port = (z, fn, y = 0) => b => b.at(-126, y, z, fn, 0, -H);
export const MB = [
  { id: 'pcb', n: 'اللوحة المطبوعة', e: 'Printed Circuit Board', s: ['a', 77], t: 'لوحة إلكترونية مطبوعة مستطيلة الشكل، وأحيانًا مربعة، تحمل مقابس متعددة لتوصيل أجهزة الحاسوب، وتصل بينها وتنظم نقل البيانات.', o: [0, -60, 0], f: mbBoard },
  { id: 'bus', n: 'النواقل', e: 'Buses', s: ['a', 85], t: 'خطوط نحاسية مطبوعة على اللوحة الأم تصل بين أجزائها وتنقل البيانات. أهمها ناقل النظام بين المعالج والجسر الشمالي، وبين الذاكرة والجسر الجنوبي.', o: [0, 34, 0], f: mbBus },
  { id: 'socket', n: 'مقبس المعالج', e: 'Processor Socket', s: ['a', 80], t: 'مربع بلاستيكي فيه ثقوب تلائم حجم إبر المعالج، يصله باللوحة الأم لتبادل البيانات. لكل معالج مقبس خاص به.', o: [0, 96, -20], f: b => b.at(-26, 0, -82, cpuSocket) },
  { id: 'ram', n: 'فتحات الذاكرة العشوائية', e: 'RAM Slots', s: ['a', 80], t: 'فتحات طويلة تقع إلى يمين مقبس المعالج، تحمل قطع الذاكرة العشوائية. عددها من فتحة واحدة إلى أربع.', o: [30, 100, -40], f: b => [44, 58, 72].forEach(x => b.at(x, 0, -76, k => dimmSlot(k), 0, H)) },
  { id: 'nb', n: 'الجسر الشمالي', e: 'North Bridge', s: ['a', 82], t: 'شريحة تحكم في الجزء الشمالي من اللوحة، تصل المعالج والذاكرة العشوائية وبطاقة الشاشة وتنظم نقل البيانات بينها، وتحدد نوع المعالج والذاكرة المدعومين.', o: [0, 66, 0], f: b => b.at(-20, 0, 2, nbChip) },
  { id: 'nbh', n: 'مبرد الجسر الشمالي', e: 'North Bridge Cooler', s: ['a', 83], t: 'يصدر الجسر الشمالي كميات كبيرة من الحرارة، لذلك يزود بمبرد لطردها.', o: [0, 138, 0], f: b => b.at(-20, 2.3, 2, nbSink) },
  { id: 'sb', n: 'الجسر الجنوبي', e: 'South Bridge', s: ['a', 82], t: 'شريحة في الجزء الجنوبي من اللوحة، تصل أجهزة الإدخال والإخراج ببعضها ثم بالمعالج والذاكرة، وتحدد سرعة نقل البيانات بين اللوحة والقرص الصلب. لا يحتاج إلى مبرد.', o: [16, 72, 16], f: b => b.at(62, 0, 62, sbChip) },
  { id: 'agp', n: 'فتحة AGP', e: 'AGP Slot', s: ['a', 145], t: 'منفذ توسع أعلن عنه عام 1997 مختص ببطاقات عرض الفيديو. لونه بني (المبادئ الأساسية، ص 17).', o: [-50, 82, 0], f: b => b.at(-36, 0, 34, k => edgeSlot(k, 72, { col: 'brown', key: [.3] })) },
  { id: 'pci', n: 'فتحات PCI', e: 'PCI Slots', s: ['a', 145], t: 'من أشهر منافذ التوسع، طول الواحدة 3.5 بوصة. تربط بها بطاقات مثل المودم والصوت والعرض. لونها أبيض عادة (المبادئ الأساسية، ص 17).', o: [-64, 60, 26], f: b => [56, 76, 96].forEach(z => b.at(-46, 0, z, k => edgeSlot(k, 85, { col: 'white', key: [.78] }))) },
  { id: 'isa', n: 'فتحة ISA', e: 'ISA Slot', s: ['a', 144], t: 'من أقدم منافذ التوسع وأكبرها حجمًا، يبلغ طولها نحو 6 بوصات، ونادرًا ما تستعمل الآن. لونها أسود (المبادئ الأساسية، ص 17).', o: [-30, 60, 74], f: b => b.at(-26, 0, 132, k => edgeSlot(k, 138, { col: 'black', w: 10, h: 12, key: [.62], pins: 46 })) },
  { id: 'bios', n: 'شريحة BIOS', e: 'Basic Input/Output System', s: ['a', 83], t: 'شريحة ذاكرة من نوع ROM للقراءة فقط. تفحص أجزاء الحاسوب المهمة عند التشغيل (POST) ثم تبحث عن نظام التشغيل وتقلعه، وهي الوسيط بين المكونات المادية والبرامج.', o: [70, 92, 34], f: b => b.at(98, 0, 84, biosChip) },
  { id: 'cmos', n: 'بطارية CMOS', e: 'CMOS Battery', s: ['b', 25], t: 'وظيفتها المحافظة على مواصفات الجهاز والوقت عند إغلاق الجهاز.', o: [44, 62, 64], f: b => b.at(66, 0, 112, battery) },
  { id: 'ide', n: 'منافذ مشغلات الأقراص IDE', e: 'IDE Connectors', s: ['a', 84], t: 'موصلات مستطيلة فيها عدد معين من الإبر، يربط بها مشغل الأقراص باللوحة الأم بكيبل ناقل البيانات.', o: [86, 66, -6], f: b => { b.at(93, 0, -38, k => pinHeader(k, 20, 2, { shroud: 'blue', skip: [30] }), 0, H); b.at(107, 0, -38, k => pinHeader(k, 20, 2, { shroud: 'black', skip: [30] }), 0, H); } },
  { id: 'fdd', n: 'مقبس مشغل الأقراص المرنة', e: 'FDD Connector', s: ['b', 25], t: 'مقبس يوصل به مشغل الأقراص المرنة، ويرمز له على اللوحة الأم FDD.', o: [104, 50, 36], f: b => b.at(99, 0, 28, k => pinHeader(k, 17, 2, { shroud: 'black', skip: [21] }), 0, H) },
  { id: 'power', n: 'منفذ الطاقة', e: 'Power Connector', s: ['a', 85], t: 'منفذ فيه ثقوب يتصل بكيبل من مزود الطاقة لتزويد اللوحة الأم بالكهرباء اللازمة.', o: [84, 84, -50], f: b => b.at(101, 0, -108, k => molex(k, 10, 2, { col: 'white' }), 0, H) },
  { id: 'atx', n: 'منفذ ATX 12V', e: 'ATX 12V', s: ['a', 82], t: 'منفذ طاقة صغير يظهر في مخطط اللوحة الأم، الشكل (3–6).', o: [-44, 74, -70], f: b => b.at(-70, 0, -138, k => molex(k, 2, 2, { col: 'white' })) },
  { id: 'jump', n: 'القافزات', e: 'Jumpers', s: ['a', 84], t: 'قطع بلاستيكية صغيرة جدًا بداخلها موصلات نحاسية، تثبت على إبر في اللوحة الأم. استعيض عن بعضها حديثًا بخيارات في إعدادات BIOS.', o: [10, 96, 54], f: b => b.at(28, 0, 112, JB) },
  { id: 'pins', n: 'إبر التوصيل', e: 'Connection Pins', s: ['a', 82], t: 'صف من الإبر في الطرف الجنوبي من اللوحة، يظهر في مخطط اللوحة الأم، الشكل (3–6).', o: [74, 40, 86], f: b => b.at(92, 0, 140, k => { FP(k); fpCol(k); }) },
  { id: 'pms', n: 'منفذ الفأرة PS/2', e: 'PS/2 Mouse Port', s: ['a', 60], t: 'منفذ مدور في قالب الإدخال والإخراج لتوصيل الفأرة من نوع PS/2.', o: [-92, 66, -34], f: port(-138, k => minidin(k, 'green'), 13.4) },
  { id: 'pkb', n: 'منفذ لوحة المفاتيح', e: 'Keyboard Port', s: ['a', 60], t: 'منفذ في قالب الإدخال والإخراج لتوصيل لوحة المفاتيح.', o: [-92, 30, -34], f: port(-138, k => minidin(k, 'purple')) },
  { id: 'lpt', n: 'المنفذ المتوازي LPT', e: 'Parallel Port', s: ['a', 60], t: 'منفذ لتوصيل الطابعة من النوع LPT ويسمى Parallel Port.', o: [-108, 84, -8], f: port(-94, k => dsub(k, [13, 12], { insert: 'pink', w: 41 }), 13.2) },
  { id: 'com', n: 'المنفذ التسلسلي', e: 'Serial Port', s: ['a', 60], t: 'منفذ لتوصيل الفأرة من النوع التسلسلي Serial.', o: [-112, 40, -20], f: port(-110, k => dsub(k, [5, 4], { insert: 'cyan', male: true, w: 19 })) },
  { id: 'vga', n: 'منفذ الشاشة VGA', e: 'VGA Port', s: ['a', 60], t: 'منفذ في قالب الإدخال والإخراج لتوصيل الشاشة.', o: [-112, 34, 6], f: port(-78, k => dsub(k, [5, 5, 5], { insert: 'blue', w: 19, pitch: 2.3 })) },
  { id: 'lan', n: 'منفذ الشبكة', e: 'LAN Port', s: ['a', 172], t: 'منفذ الشبكة في الواجهة الخلفية، يظهر في الشكل (6–1).', o: [-100, 78, 12], f: port(-49, k => rj45(k), 13.8) },
  { id: 'usb', n: 'منافذ USB', e: 'Universal Serial Bus', s: ['a', 178], t: 'ممر تسلسلي عام لتوصيل الفأرة والطابعة والماسح الضوئي وغيرها. يمكن توصيل أجهزته وفكها في أثناء تشغيل الحاسب.', o: [-100, 40, 20], f: port(-49, k => { usb(k); k.at(0, 6.9, 0, q => usb(q)); }) },
  { id: 'game', n: 'منفذ عصا التحكم', e: 'Game Port', s: ['a', 60], t: 'منفذ لتوصيل عصا التحكم للألعاب.', o: [-108, 78, 40], f: port(-14, k => dsub(k, [8, 7], { insert: 'yellow', w: 27 }), 12.8) },
  { id: 'audio', n: 'منافذ الصوت', e: 'Audio Ports', s: ['a', 172], t: 'منافذ السماعة واللاقطة: اللون الأحمر للاقطة، والأخضر للسماعات.', o: [-108, 34, 48], f: port(-14, k => ['pink', 'green', 'cyan'].forEach((c, i) => k.at((i - 1) * 13, 0, 0, q => jack(q, c)))) }
];
export const CPU = [
  { id: 'fan', n: 'مروحة المعالج', e: 'Processor Fan', s: ['a', 65], t: 'تثبت على المشتت الموضوع فوق وحدة المعالجة المركزية، وتبردها في أثناء عملها.', o: [0, 84, 0], f: b => b.at(0, 48, 0, cpuFan) },
  { id: 'sink', n: 'مشتت الحرارة', e: 'Heat Sink', s: ['a', 65], t: 'قطعة معدنية توضع فوق وحدة المعالجة المركزية وتثبت عليها المروحة.', o: [0, 50, 0], f: b => b.at(0, 9.4, 0, k => { k.M = k.M.clone(); cpuSink(k); }) },
  { id: 'pack', n: 'غلاف المعالج', e: 'CPU Package', s: ['a', 91], t: 'القطعة المربعة خفيفة الوزن التي تثبت عليها شريحة السليكون أو داخلها، لإيصالها بالإبر أسفل الغلاف.', o: [0, 22, 0], f: b => b.at(0, 4.7, 0, k => { const s = rrect(38, 38, 2.5); s.holes.push(slot(0, 0, 15, 15)); k.ex('alu', s, 1.9, 0, 1.75, 0, 'y', .1); k.ex('alu', rrect(33, 33, 2), 1.1, 0, 3.6, 0, 'y', .3); k.text('PROCESSOR\nCPU', 24, 10, 0, 4.73, 0, 'y', { fg: '#4a4e54', size: .66 }); }) },
  { id: 'die', n: 'شريحة السليكون', e: 'Silicon Die', s: ['a', 91], t: 'شريحة صغيرة جدًا من السليكون تجمع ملايين الترانزستورات وبعض العناصر الإلكترونية.', o: [0, 7, 0], f: b => b.at(0, 4.7, 0, k => { k.box('silicon', 13, .9, 13, 0, 2.2, 0, .06); k.text('', 12.4, 12.4, 0, 2.67, 0, 'y', { rough: .2, draw: (g, w, h) => { const R = rnd(9), P = ['#4c6fa8', '#8a5b9d', '#4f8f86', '#b98a4a', '#5f6fb5', '#93506a', '#3f7f9e']; g.fillStyle = '#39415a'; g.fillRect(0, 0, w, h); const cut = (x, y, a, c, n) => { if (n && (a > w / 14 && c > h / 14)) { const t = .3 + R() * .4; a > c ? (cut(x, y, a * t, c, n - 1), cut(x + a * t, y, a * (1 - t), c, n - 1)) : (cut(x, y, a, c * t, n - 1), cut(x, y + c * t, a, c * (1 - t), n - 1)); return; } g.fillStyle = P[Math.floor(R() * P.length)]; g.globalAlpha = .75; g.fillRect(x + 1, y + 1, a - 2, c - 2); g.globalAlpha = .35; g.fillStyle = '#0d1220'; const s = 3 + R() * 7; for (let q = x + 2; q < x + a - 2; q += s) g.fillRect(q, y + 2, 1, c - 4); for (let q = y + 2; q < y + c - 2; q += s * 1.6) g.fillRect(x + 2, q, a - 4, 1); g.globalAlpha = 1; }; cut(0, 0, w, h, 7); } }); }) },
  { id: 'pins', n: 'إبر المعالج', e: 'Pins', s: ['a', 91], t: 'إبر أسفل المعالج تصله بمقبس اللوحة الأم لتبادل البيانات بينهما.', o: [0, -16, 0], f: b => b.at(0, 4.7, 0, k => { k.box('pcb', 49, 1.5, 49, 0, 1, 0, .15); const G = 1.27, N = 38; for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) { const x = (i - (N - 1) / 2) * G, z = (j - (N - 1) / 2) * G; if (Math.abs(x) < 9 && Math.abs(z) < 9 || i + j < 2) continue; k.cyl('gold', .24, 2.9, x, -1.2, z, 'y', 10); } k.text('▲', 3.4, 3.4, -22.2, 1.78, 22.2, 'y', { fg: '#e6b45a' }); }) },
  { id: 'socket', n: 'مقبس المعالج', e: 'Processor Socket', s: ['a', 80], t: 'مربع بلاستيكي فيه ثقوب تلائم حجم إبر المعالج، يصله باللوحة الأم لتبادل البيانات.', o: [0, -44, 0], f: cpuSocket }
];
export const RAM = [
  { id: 'chips', n: 'شرائح الذاكرة', e: 'Memory Chips', s: ['b', 35], t: 'دوائر متكاملة مركبة من ملايين الخلايا، تتكون كل خلية من ترانزستور ومكثف. قد يختلف عدد الشرائح من بطاقة إلى أخرى.', o: [0, 44, 46], f: b => b.at(0, 3, 0, ramChips) },
  { id: 'board', n: 'بطاقة الذاكرة', e: 'Memory Module', s: ['b', 35], t: 'بطاقة تحمل شرائح الذاكرة، وتتوفر بأحجام منها 64 و128 و256 ميغابايت، و1 و2 غيغابايت.', o: [0, 34, 0], f: b => b.at(0, 3, 0, k => { ramStick(k); k.text('MEMORY  RAM', 40, 4.4, 30, 27.4, .7, 'z', { fg: '#e8f2ea' }); }) },
  { id: 'slot', n: 'فتحة الذاكرة', e: 'RAM Slot', s: ['a', 80], t: 'فتحة طويلة على اللوحة الأم تحمل قطعة الذاكرة العشوائية.', o: [0, -16, 0], f: b => dimmSlot(b) }
];
