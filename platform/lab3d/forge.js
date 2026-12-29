/* the background workshop: makes devices while the page stays free. Asked for a device of a stage, it answers with its lists */
let job = Promise.resolve();
self.onmessage = e => { const { n, slug, id, lite } = e.data; globalThis.COMPLAB_LITE = lite; job = job.then(async () => {
  try { const [{ pack }, C] = await Promise.all([import('./pack.js'), import(`./${slug}.js`)]), r = await pack(await C.device(id).get()); self.postMessage({ n, r }, r.mats.flatMap(m => [m.P.buffer, m.N.buffer, m.X.buffer])); }
  catch (x) { self.postMessage({ n, error: String(x && x.message || x) }); } }); };
