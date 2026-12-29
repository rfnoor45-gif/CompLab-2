/* Joins the page to Android. Only the app carries this file; the site itself knows nothing of it.
   It changes nothing on the page: it presses the page's own buttons and listens to what the page already says. */
(() => {
const cap = window.Capacitor; if (!cap?.isNativePlatform?.()) return;
const { App, SplashScreen, SystemTint } = cap.Plugins, root = document.getElementById('labRoot'), quiet = p => p?.catch?.(() => {});

/* ---------- the phone's back button ----------
   first what lies open over the page is closed (the reader's side panel, the lab's list of subjects, a card), as the Escape key does;
   then the page's own back button is pressed; on the first page the app steps into the background and keeps everything as it was */
const page = () => [...root.querySelectorAll(':scope > .host:not(.off,.out,.hold)')].sort((a, b) => b.style.zIndex - a.style.zIndex)[0];
const open = p => p.querySelectorAll('.bnS:not([hidden]),.bnI:not([hidden]),.rdS:not([hidden])').length;
function back() {
  if (root.hidden || !root.classList.contains('on')) { quiet(App.minimizeApp()); return; }
  const p = page(), n = p ? open(p) : 0;
  if (n) { document.activeElement?.blur?.(); document.body.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true, cancelable: true })); if (!p.isConnected || open(p) < n) return; }
  const b = p?.querySelector('[data-back]'); b ? b.click() : history.back();
}
App.addListener('backButton', back);

/* ---------- the opening picture ----------
   it leaves at the very moment the landing begins its own entrance (it drops the class "pre"), so the entrance is seen whole. Capacitor removes it after four seconds in any case */
const stage = document.getElementById('stage'); let gone = false;
const lift = () => { if (gone) return; gone = true; see.disconnect(); quiet(SplashScreen.hide()); };
const see = new MutationObserver(() => { if (!stage.classList.contains('pre')) lift(); }); see.observe(stage, { attributes: true, attributeFilter: ['class'] });
if (!stage.classList.contains('pre')) lift();

/* ---------- the system bars ----------
   a browser paints them in the page's theme-color, which follows the open component or book; here the app does the same */
const bar = document.querySelector('meta[name=theme-color]'), paint = () => quiet(SystemTint?.set({ color: bar.content }));
new MutationObserver(paint).observe(bar, { attributes: true, attributeFilter: ['content'] }); paint();
/* turning the phone sets the bars back to the app's first colour */
let t = 0; addEventListener('resize', () => { clearTimeout(t); t = setTimeout(paint, 120); });
})();
