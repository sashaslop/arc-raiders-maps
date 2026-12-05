// App version + "update available" check against the GitHub releases of this project.
// Bump APP_VERSION for every release and tag the GitHub release with the same number (e.g. v1.1.0).
window.APP_VERSION = '1.1.0';
(function () {
  const REPO = 'sashaslop/arc-raiders-maps', KEY = 'arc-update', EVERY = 6 * 3600e3;
  const num = v => String(v || '').replace(/^v/i, '').split('.').map(x => parseInt(x, 10) || 0);
  const newer = (a, b) => { const x = num(a), y = num(b); for (let i = 0; i < 3; i++) if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) > (y[i] || 0); return false; };
  const isWindows = /Win/i.test(navigator.platform || '') || /Windows/i.test(navigator.userAgent || '');
  const zip = isWindows ? 'ARC-Raiders-Maps-windows.zip' : 'ARC-Raiders-Maps-mac.zip';

  /** Resolves to {tag, page, download} when a newer release exists (and wasn't dismissed), else null. */
  window.checkForUpdate = async function () {
    let c = Store.get(KEY) || {};
    if (!c.t || Date.now() - c.t > EVERY) {
      try {
        const r = await fetch(`https://api.github.com/repos/${REPO}/releases/latest`, { headers: { Accept: 'application/vnd.github+json' } });
        if (r.ok) {
          const j = await r.json();
          c = { t: Date.now(), tag: j.tag_name, page: j.html_url, dismissed: c.dismissed };
          Store.set(KEY, c);
        }
      } catch (e) { /* offline: try again next time */ }
    }
    if (!c.tag || !newer(c.tag, APP_VERSION) || c.dismissed === c.tag) return null;
    return { tag: c.tag, page: c.page || `https://github.com/${REPO}/releases/latest`,
             download: `https://github.com/${REPO}/releases/download/${c.tag}/${zip}` };
  };
  window.dismissUpdate = tag => { const c = Store.get(KEY) || {}; c.dismissed = tag; Store.set(KEY, c); };

  /** Shows the banner inside `host` (an element) when an update exists. */
  window.showUpdateBanner = async function (host, compact) {
    const u = await checkForUpdate(); if (!u || !host) return;
    const el = document.createElement('div');
    el.className = 'upd' + (compact ? ' upd-compact' : '');
    el.innerHTML = `<div class="upd-ic">↓</div>
      <div class="upd-tx"><b>Update available</b><small>Version ${u.tag.replace(/^v/i, '')} · you have ${APP_VERSION}</small></div>
      <div class="upd-btns"><a href="${u.page}" target="_blank" rel="noopener">What's new</a>
        <a class="pri" href="${u.download}" target="_blank" rel="noopener">Download</a>
        <button title="Remind me when the next version comes out">Later</button></div>`;
    el.querySelector('button').onclick = () => { dismissUpdate(u.tag); el.remove(); };
    host.prepend(el);
  };
})();
