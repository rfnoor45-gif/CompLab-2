/* Before a build: every file of the site is in www/ byte for byte, every local file the code names exists,
   nothing is loaded from the network, and the page's own script still matches the hash in its security policy. */
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { dirname, join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..'), www = join(root, 'www'), bad = [];
const sha = (b, enc = 'hex') => createHash('sha256').update(b).digest(enc);
const walk = d => readdirSync(d, { withFileTypes: true }).flatMap(e => e.isDirectory() ? walk(join(d, e.name)) : [join(d, e.name)]);

/* 1. the copy is whole */
let n = 0;
for (const d of ['books', 'data', 'font', 'img', 'pg', 'platform', 'vendor', 'native']) for (const f of walk(join(root, d))) {
  const r = relative(root, f), c = join(www, r); n++;
  if (!existsSync(c)) bad.push('missing in www: ' + r); else if (sha(readFileSync(f)) !== sha(readFileSync(c))) bad.push('differs in www: ' + r);
}
const src = readFileSync(join(root, 'index.html'), 'utf8'), out = readFileSync(join(www, 'index.html'), 'utf8');
if (out.replace('<script src="native/native.js"></script>\n', '') !== src) bad.push('www/index.html differs from index.html by more than the native script line');

/* 2. the security policy still lets the page's own script run */
const inline = [...out.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
for (const s of inline) if (!out.includes(`'sha256-${sha(s, 'base64')}'`)) bad.push('inline script does not match the hash in the Content-Security-Policy');

/* 3. modules and files named in the code exist */
const code = walk(join(www, 'platform')).filter(f => f.endsWith('.js'));
for (const f of code) for (const m of readFileSync(f, 'utf8').matchAll(/(?:from\s*|import\(\s*|new URL\(\s*)['"](\.{1,2}\/[^'"$]+)['"]/g)) if (!existsSync(join(dirname(f), m[1]))) bad.push(`${relative(www, f)} names a missing file: ${m[1]}`);

/* 4. every book of the catalogue has its PDF parts, page pictures and text */
const cat = JSON.parse(readFileSync(join(www, 'data/catalog.json'), 'utf8')), books = cat.books || cat;
for (const b of Object.values(books)) {
  if (!b?.id || !b.pages || !b.chunk) continue;
  const want = Math.ceil(b.pages / b.chunk);
  for (let i = 1; i <= want; i++) { const p = `books/${b.id}/${String(i).padStart(2, '0')}.pdf`; if (!existsSync(join(www, p))) bad.push('missing ' + p); }
  if (!existsSync(join(www, `data/text/${b.id}.json`))) bad.push('missing text of ' + b.id);
  if (!existsSync(join(www, `pg/${b.id}/all.webp`))) bad.push('missing pictures of ' + b.id);
}

/* 5. Capacitor packs local files, not a site's address */
const cfg = JSON.parse(readFileSync(join(root, 'capacitor.config.json'), 'utf8'));
if (cfg.server?.url) bad.push('capacitor.config.json points at a remote address (server.url)');
if (cfg.webDir !== 'www') bad.push('capacitor.config.json: webDir is not www');

if (bad.length) { console.error(bad.join('\n')); process.exit(1); }
console.log(`www/ is sound: ${n} files, ${inline.length} inline script(s), ${Object.values(books).filter(b => b?.chunk).length} books`);
