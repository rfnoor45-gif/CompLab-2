/* Draws the launcher icon and the opening picture from the site's own mark: its hexagon, its chip, its typeface.
   Needs Playwright with Chromium. Run only when the mark changes: node scripts/make-icons.cjs */
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..'), res = path.join(root, 'android/app/src/main/res');
const face = fs.readFileSync(path.join(root, 'index.html'), 'utf8').match(/@font-face\{font-family:'SG'[^}]+\}/)[0];
const HEX = '<path d="M50 5 L93 30 L93 82 L50 107 L7 82 L7 30 Z" fill="#fff" stroke="#E9A777" stroke-width="8" stroke-linejoin="round"/>';
const CHIP = '<g transform="translate(25 31) scale(2.0833)" fill="none" stroke="#1F1E20" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="6" y="6" width="12" height="12" rx="2.5"/><rect x="10" y="10" width="4" height="4" rx=".8" fill="#1F1E20"/><path d="M9.5 6V2.5M14.5 6V2.5M9.5 21.5V18M14.5 21.5V18M6 9.5H2.5M6 14.5H2.5M21.5 9.5H18M21.5 14.5H18"/></g>';
const mark = h => `<svg viewBox="0 0 100 112" style="display:block;height:${h}px;width:${h * 100 / 112}px">${HEX}${CHIP}</svg>`;
const GROUND = 'radial-gradient(circle at 50% 78%,#B26E49,#5E3E30 52%,#3B2A24)', D = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 };
(async () => {
  const b = await chromium.launch();
  const shoot = async (html, size, scale, file) => {
    const p = await b.newPage({ viewport: { width: size, height: size }, deviceScaleFactor: scale });
    await p.setContent(`<style>${face}*{margin:0;box-sizing:border-box}body{width:${size}px;height:${size}px;display:grid;place-items:center;background:transparent}</style>${html}`);
    await p.evaluate(() => document.fonts.load('800 30px SG', 'CompLab')); await p.evaluate(() => document.fonts.ready);
    fs.mkdirSync(path.dirname(file), { recursive: true }); await p.screenshot({ path: file, omitBackground: true }); await p.close();
  };
  for (const [d, s] of Object.entries(D)) {
    const at = n => path.join(res, `mipmap-${d}`, n + '.png');
    /* Android 7 only: later versions use the drawings in mipmap-anydpi-v26 */
    for (const [n, r] of [['ic_launcher', '10px'], ['ic_launcher_round', '50%']]) await shoot(`<div style="width:44px;height:44px;border-radius:${r};background:${GROUND};display:grid;place-items:center">${mark(29)}</div>`, 48, s, at(n));
    /* 288dp square, everything inside the 192dp circle that Android 12 and later leave visible */
    await shoot(`<div style="display:grid;justify-items:center;gap:12px">${mark(92)}<b style="font:800 34px/1 SG;letter-spacing:-.02em;color:#F7F4F0">CompLab</b></div>`, 288, s, path.join(res, `drawable-${d}`, 'splash_mark.png'));
  }
  await b.close();
})();
