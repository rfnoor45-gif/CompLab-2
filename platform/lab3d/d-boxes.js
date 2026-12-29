/* switch, repeater, bridge, router, modem and server, each in pieces. q: 0 the case with its ports, 1 the lid, 2 the board inside; the server has 3 disks and 4 power unit */
import { rrect, hole, slot, rj45, usb } from './comp.js';
import { tray, lid, board, ics, blocks, magnet, crystal, feed, SERVE } from './guts.js';
const { PI } = Math;
const feet = (b, w, d) => { for (const x of [-1, 1]) for (const z of [-1, 1]) b.cyl('rubber', 5, 3, x * (w / 2 - 12), 1.5, z * (d / 2 - 12), 'y', 32); };
const ports = (n, rows, w, y) => b => { for (let r = 0; r < rows; r++) for (let i = 0; i < n; i++) b.at((i - (n - 1) / 2) * 16.6 + w + Math.floor(i / 4) * 3 - Math.floor((n - 1) / 4) * 1.5, y + r * 14.4, 0, k => rj45(k)); };
const shell = (b, q, w, h, d, m, fm, front) => { if (q) return lid(b, w, h, d, m); tray(b, w, h, d, m, { vents: 12, fm, front }); feet(b, w, d); };
export const switchBox = (b, q = 0) => {
  const w = 330, h = 44, d = 170;
  if (q === 2) return b.at(0, 9, -4, k => { const C = [[-60, -6, 34, 34, 'PROCESSOR', 'bga'], [20, -10, 24, 24, 'SWITCH'], [66, -10, 24, 24, 'SWITCH']]; board(k, 312, 150, { seed: 9, n: 90, lines: 90, name: 'SWITCH', keep: [...blocks(C), [-120, -30, 50, 36], [18, 38, 220, 16]] }); ics(k, C); for (let i = 0; i < 12; i++) magnet(k, -76 + i * 17.2, 40, 14, 9); feed(k, -120, -30); crystal(k, -20, 16); });
  shell(b, q, w, h, d, 'dark', 'black', [[16, 23, 206, 30], [142, 23, 18, 30]]); if (q) return b.text('SWITCH', 90, 18, -90, h + 3.1, 40, 'y', { fg: '#c9ccd0', weight: 800 });
  b.at(16, 0, d / 2 + 1, k => ports(12, 2, 0, 9)(k)); b.at(142, 9, d / 2 + 1, k => { rj45(k); k.at(0, 14.4, 0, u => rj45(u)); }); b.text('SWITCH', 48, 9, -132, 34, d / 2 + .1, 'z', { fg: '#c9ccd0', weight: 800 }); for (let i = 0; i < 4; i++) b.box('ledGreen', 4, 2.4, 1.4, -148 + i * 9, 20, d / 2 + .4, .4); for (const s of [-1, 1]) b.box('steel', 3, 40, 26, s * (w / 2 + 1.6), h / 2 + 3, 60, .6);
};
export const repeaterBox = (b, q = 0) => {
  if (q === 2) return b.at(0, 8.6, -4, k => { const C = [[6, -8, 20, 20, 'AMPLIFIER']]; board(k, 98, 66, { seed: 3, n: 26, lines: 34, keep: [...blocks(C), [-30, -14, 36, 30], [0, 16, 74, 14]] }); ics(k, C); for (const x of [-20, 20]) magnet(k, x, 18, 16, 9); feed(k, -28, -16); });
  shell(b, q, 110, 30, 84, 'light', 'grey', [[-20, 15.3, 16.6, 14.4], [20, 15.3, 16.6, 14.4]]); if (q) return b.text('REPEATER', 56, 9, 0, 33.1, 14, 'y', { fg: '#3a3f45', weight: 800 });
  for (const x of [-20, 20]) b.at(x, 8.6, 43, k => rj45(k)); b.box('ledGreen', 4, 2.4, 1.4, 44, 20, 42.4, .4);
};
export const bridgeBox = (b, q = 0) => {
  if (q === 2) return b.at(0, 10, -4, k => { const C = [[-4, -8, 22, 22, 'BRIDGE'], [32, -8, 12, 22, 'MEMORY', 'so']]; board(k, 128, 82, { seed: 13, n: 40, lines: 44, keep: [...blocks(C), [-42, -18, 40, 32], [0, 24, 108, 14]] }); ics(k, C); for (const x of [-44, 44]) magnet(k, x, 26, 16, 9); feed(k, -42, -18); crystal(k, 8, 12); });
  shell(b, q, 140, 34, 100, 'beige', 'grey', [[-44, 16.7, 16.6, 14.4], [44, 16.7, 16.6, 14.4]]); if (q) return b.text('BRIDGE', 50, 10, 0, 37.1, 20, 'y', { fg: '#3a3f45', weight: 800 });
  [-44, 44].forEach((x, i) => { b.at(x, 10, 51, k => rj45(k)); b.text('LAN ' + (i + 1), 20, 5, x, 29, 50.1, 'z', { fg: '#f0f0ec' }); }); b.box('ledGreen', 4, 2.4, 1.4, -6, 20, 50.4, .4); b.box('ledAmber', 4, 2.4, 1.4, 6, 20, 50.4, .4);
};
export const routerBox = (b, q = 0) => {
  const w = 260, h = 48, d = 180;
  if (q === 2) return b.at(0, 10, -4, k => { const C = [[0, -20, 34, 34, 'ROUTER', 'bga'], [44, -30, 22, 12, '', 'so'], [44, -10, 22, 12, '', 'so'], [-30, 24, 20, 20, 'LAN']]; board(k, 244, 162, { seed: 17, n: 80, lines: 84, name: 'ROUTER', keep: [...blocks(C), [-84, -44, 50, 36], [70, 44, 110, 14]] }); ics(k, C); for (let i = 0; i < 4; i++) magnet(k, 29 + i * 17.4, 46, 15, 9); magnet(k, 108, 46, 15, 9); feed(k, -84, -44); crystal(k, 10, 14); });
  shell(b, q, w, h, d, 'grey', 'dark', [[56, 16.7, 70, 14.4], [108, 16.7, 16.6, 14.4]]); if (q) { for (let i = 0; i < 16; i++) b.box('hole', 90, .1, 2, 60, h + 3.05, -60 + i * 6, 0); return; }
  b.text('ROUTER', 62, 12, -78, 36, d / 2 + .1, 'z', { fg: '#e6e9ec', weight: 800 }); for (let i = 0; i < 6; i++) b.box(i === 4 ? 'ledAmber' : 'ledGreen', 4, 2.4, 1.4, -100 + i * 9, 20, d / 2 + .4, .4); b.at(56, 10, d / 2 + 1, k => ports(4, 1, 0, 0)(k)); b.at(108, 10, d / 2 + 1, k => rj45(k, { leds: false })); b.text('LAN', 24, 5, 56, 31, d / 2 + .1, 'z', { fg: '#e6e9ec' }); b.text('WAN', 16, 5, 108, 31, d / 2 + .1, 'z', { fg: '#e6e9ec' });
};
/* external modem, 150 x 30 x 110; sockets on its back. bare: the case without lights and sockets */
export const modemBox = (b, q = 0, bare = false) => {
  if (q === 2) return b.at(0, 8, 0, k => { const C = [[-20, 6, 24, 24, 'MODULATOR'], [22, 6, 24, 24, 'DEMODULATOR']]; board(k, 138, 98, { seed: 21, n: 46, lines: 54, name: 'MODEM', keep: [...blocks(C), [50, -32, 40, 32], [-14, -36, 60, 22]] }); ics(k, C); k.box('black', 16, 13, 14, -30, 6.6, -30, .6); k.box('white', 13, .3, 9, -30, 13.2, -30, .1); magnet(k, -4, -30, 16, 12); crystal(k, 2, 30); feed(k, 46, -30); });
  if (q === 1) { b.box('graphite', 150, 3, 110, 0, 30.5, 0, 1.4); b.text('MODEM', 44, 8, -36, 32.1, 24, 'y', { fg: '#c9ccd0', align: 'left' }); for (let i = 0; i < 12; i++) b.box('hole', 40, .1, 1.6, 42, 32.05, -36 + i * 4, 0); return; }
  tray(b, 150, 30, 110, 'graphite', { y: 2, t: 2.6, fm: 'black', back: bare ? [[-30, 14, 13.6, 12.6], [8, 11, 13.6, 6.4], [48, 15, 4.6]] : [[-30, 14, 13.6, 12.6], [-8, 11, 13.6, 6.4], [30, 15, 4.6]] }); ['PWR', 'LINE', 'DATA', 'PC'].forEach((t, i) => b.text(t, 15, 4, -46 + i * 24, 12, 55.1, 'z', { fg: '#c9ccd0' })); for (const x of [-60, 60]) for (const z of [-42, 42]) b.cyl('rubber', 6, 3, x, 1.5, z, 'y', 32);
  if (bare) return; for (let i = 0; i < 4; i++) b.box(i === 2 ? 'ledAmber' : 'ledGreen', 6, 2.6, 1.6, -46 + i * 24, 19, 55.4, .5);
  b.at(0, 8, -55, k => { k.at(30, 0, 0, u => rj45(u, { leds: false, n: 4, w: 13, h: 12, jack: 7.6 })); k.at(8, 0, 0, u => usb(u)); k.lathe('black', [[1.4, 1], [1.4, -6], [4.4, -6], [4.4, 1], [1.4, 1]], -30, 7, 0, 'z', 40); k.cyl('chrome', .9, 7, -30, 7, -2, 'z', 20); }, 0, PI);
};
export const serverBox = (b, q = 0) => {
  const w = 210, h = 460, d = 420; if (q === 1) { b.box('graphite', 4, h - 4, d - 14, w / 2 - 2, h / 2 + 8, -2, 1); for (let i = 0; i < 9; i++) b.box('hole', .2, 4, 120, w / 2 + .05, 90 + i * 11, -90, 0); return; } if (q === 2) return SERVE.board(b, w, h, d); if (q === 3) return SERVE.disks(b, w, h, d); if (q === 4) return SERVE.power(b, w, h, d);
  b.box('graphite', w, 4, d, 0, 10, 0, 1.4); b.box('graphite', w, 4, d, 0, h + 6, 0, 1.4); b.box('graphite', 4, h - 4, d, -w / 2 + 2, h / 2 + 8, 0, 1); b.box('graphite', w, h - 4, 4, 0, h / 2 + 8, -d / 2 + 2, 1); for (const x of [-1, 1]) for (const z of [-1, 1]) b.cyl('rubber', 13, 8, x * 80, 4, z * 180, 'y', 36);
  const g = rrect(w - 2, h - 4, 4); for (let r = 0; r < 6; r++) g.holes.push(slot(0, 176 - r * 34, 164, 28)); for (let i = 0; i < 16; i++) for (let j = 0; j < 14; j++) g.holes.push(hole(-82 + i * 11 + (j % 2) * 5, -196 + j * 11, 3.6)); b.ex('black', g, 5, 0, h / 2 + 8, d / 2 - .5, 'z', .8, 8);
  for (let r = 0; r < 6; r++) { const y = h / 2 + 184 - r * 34; b.box('steel', 162, 25, 5, 0, y, d / 2 + .6, 1); b.box('dark', 96, 17, 2, -26, y, d / 2 + 3, .6); for (let i = 0; i < 11; i++) b.box('hole', 4, 10, .2, -66 + i * 8, y, d / 2 + 4.05, 0); b.box('ledGreen', 5, 2.4, 1.4, 66, y + 4, d / 2 + 3.4, .4); b.box(r % 2 ? 'ledAmber' : 'ledGreen', 5, 2.4, 1.4, 66, y - 3, d / 2 + 3.4, .4); b.text('DISK ' + r, 20, 6, 42, y, d / 2 + 3.2, 'z', { fg: '#33373c' }); } b.text('SERVER', 90, 18, -40, 26, d / 2 + 4.7, 'z', { fg: '#e6e9ec', weight: 800 });
};
