/* Copies the site, untouched, into www/ — the folder Capacitor packs inside the APK.
   The only difference from the site itself is one <script> line in index.html: native/native.js, which joins the page to Android. */
import { cp, mkdir, readFile, rm, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..'), www = join(root, 'www');
const DIRS = ['books', 'data', 'font', 'img', 'pg', 'platform', 'vendor'];
export const TAG = '<script src="native/native.js"></script>\n';

await rm(www, { recursive: true, force: true });
await mkdir(join(www, 'native'), { recursive: true });
for (const d of DIRS) await cp(join(root, d), join(www, d), { recursive: true });
await cp(join(root, 'native', 'native.js'), join(www, 'native', 'native.js'));

const html = await readFile(join(root, 'index.html'), 'utf8'), at = html.lastIndexOf('</body>');
if (at < 0) throw new Error('index.html: </body> not found');
await writeFile(join(www, 'index.html'), html.slice(0, at) + TAG + html.slice(at));
console.log('www/ is ready');
