// Routes: draw, save, show/hide, edit, rename, change color, delete, export and import.
// Saved per map under the key "arc-routes-<map id>" via Store (store.js).
window.initRoutes = function ({ map, D, listEl }) {
  const KEY = 'arc-routes-' + D.id;
  const COLORS = ['#ffa62b', '#4db6ff', '#ec6078', '#26d6c4', '#b18cff', '#9be15d', '#ffffff'];
  const esc = v => String(v).replace(/[&<>"]/g, ch => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[ch]));
  const uid = () => Date.now().toString(36) + Math.random().toString(36).slice(2, 7);

  let routes = (Store.get(KEY) || []).filter(r => r && Array.isArray(r.pts));
  let pointTimer = null;
  const save = () => {
    Store.set(KEY, routes);
    clearTimeout(pointTimer);                       // restore point a few seconds after any change
    pointTimer = setTimeout(() => addRestorePoint('Autosave after changes'), 3000);
    try { remind(); } catch (e) {}                  // refresh the backup reminder (browser only)
  };

  map.createPane('routes').style.zIndex = 450;          // above the marker canvas, below popups
  const svg = L.svg({ pane: 'routes' });
  const layers = {};                                     // route id -> layerGroup
  const ALLOFF = 'arc-routes-off-' + D.id;
  let allOff = !!Store.get(ALLOFF);                       // set by the sidebar's Hide all

  // ---------- helpers
  const dist = pts => {
    let u = 0;
    for (let i = 1; i < pts.length; i++) u += Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]);
    return u;
  };
  const fmt = pts => {
    if (!D.mpu) return `${pts.length} pts`;
    const m = dist(pts) * D.mpu;
    return m >= 1000 ? `${(m / 1000).toFixed(2)} km` : `${Math.round(m)} m`;
  };
  function toast(msg) {
    const t = document.createElement('div'); t.className = 'rt-toast'; t.textContent = msg;
    document.body.append(t); requestAnimationFrame(() => t.classList.add('on'));
    setTimeout(() => { t.classList.remove('on'); setTimeout(() => t.remove(), 300); }, 2400);
  }

  function drawRoute(r) {
    layers[r.id]?.remove();
    const g = L.layerGroup();
    if (r.pts.length > 1) {
      L.polyline(r.pts, { renderer: svg, color: '#000', weight: 8, opacity: 0.45, interactive: false }).addTo(g);
      L.polyline(r.pts, { renderer: svg, color: r.color, weight: 4, opacity: 0.95, lineJoin: 'round' })
        .bindPopup(`<div class="pp"><b>${esc(r.name)}</b><div class="k">Route · ${fmt(r.pts)} · ${r.pts.length} points</div></div>`)
        .addTo(g);
    }
    r.pts.forEach((p, i) => {
      const end = i === 0 || i === r.pts.length - 1;
      L.circleMarker(p, { renderer: svg, radius: end ? 7 : 4, color: '#000', weight: 2, fillColor: i === 0 ? '#fff' : r.color,
        fillOpacity: 1, interactive: false }).addTo(g);
    });
    if (r.pts.length) {
      L.marker(r.pts[0], { interactive: false, keyboard: false, icon: L.divIcon({ className: '',
        html: `<div class="rt-name" style="border-color:${r.color}">${esc(r.name)}</div>`, iconSize: [0, 0] }) }).addTo(g);
    }
    layers[r.id] = g;
    if (!r.hidden && !allOff) g.addTo(map);
  }

  // ---------- sidebar section
  const sec = document.createElement('div');
  sec.className = 'sec rt-sec';
  sec.innerHTML = `
    <div class="sec-h rt-h"><span class="chev"><svg viewBox="0 0 12 12" width="10" height="10"><path d="M3 4.5l3 3 3-3" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg></span><span class="t">My routes</span>
      <button class="mini rt-eyeall" title="Show or hide all your routes on this map"></button>
      <button class="mini rt-new" title="Draw a new route (R)">+ New</button></div>
    <div class="rt-body">
      <div class="rt-list"></div>
      <div class="rt-empty">No routes yet. Tap <b>+ New</b>, then click on the map to add points.</div>
      <div class="rt-io"><button class="rt-export">Export routes</button><button class="rt-import">Import routes</button>
        <input type="file" accept=".json,application/json" hidden></div>
      <div class="rt-io"><button class="rt-backups">↺ Backups &amp; recently deleted</button></div>
      <div class="rt-remind" hidden></div>
    </div>`;
  listEl.prepend(sec);
  const listBox = sec.querySelector('.rt-list'), empty = sec.querySelector('.rt-empty');
  if (Store.get('arc-routes-closed')) sec.classList.add('closed');
  sec.querySelector('.rt-h').onclick = e => {
    if (e.target.closest('button')) return;
    sec.classList.toggle('closed'); Store.set('arc-routes-closed', sec.classList.contains('closed') ? 1 : 0);
  };
  sec.querySelector('.rt-new').onclick = () => startEdit(null);

  function renderList() {
    listBox.innerHTML = '';
    const ea = sec.querySelector('.rt-eyeall');
    if (ea) { ea.textContent = allOff ? 'Show' : 'Hide'; ea.classList.toggle('on', allOff); ea.hidden = !routes.length; }
    empty.style.display = routes.length ? 'none' : '';
    for (const r of routes) {
      const row = document.createElement('div');
      row.className = 'rt-row' + (r.hidden || allOff ? ' off' : '');
      row.innerHTML = `
        <button class="rt-dot" title="Change color" style="background:${r.color}"></button>
        <div class="rt-info"><div class="rt-n" title="Double-click to rename">${esc(r.name)}</div><div class="rt-d">${fmt(r.pts)}</div></div>
        <button class="rt-b" data-a="eye" title="${r.hidden ? 'Show' : 'Hide'}">${r.hidden ? '◌' : '●'}</button>
        <button class="rt-b" data-a="zoom" title="Zoom to route">⌖</button>
        <button class="rt-b" data-a="edit" title="Edit points">✎</button>
        <button class="rt-b" data-a="more" title="More">⋯</button>`;
      row.querySelector('.rt-dot').onclick = () => {
        r.color = COLORS[(COLORS.indexOf(r.color) + 1) % COLORS.length]; r.updated = Date.now();
        save(); drawRoute(r); renderList();
      };
      row.querySelector('.rt-n').ondblclick = () => rename(r, row);
      row.querySelectorAll('.rt-b').forEach(b => b.onclick = () => {
        const a = b.dataset.a;
        if (a === 'eye') { if (allOff) { setAllOff(false); r.hidden = false; } else r.hidden = !r.hidden; save(); drawRoute(r); renderList(); }
        if (a === 'zoom' && r.pts.length) { if (r.hidden) { r.hidden = false; save(); drawRoute(r); renderList(); }
          map.flyToBounds(L.latLngBounds(r.pts).pad(0.3), { duration: 0.6, maxZoom: map.getZoom() + 2 }); }
        if (a === 'edit') startEdit(r);
        if (a === 'more') moreMenu(r, row);
      });
      listBox.append(row);
    }
  }

  function rename(r, row) {
    const n = row.querySelector('.rt-n');
    const inp = document.createElement('input'); inp.className = 'rt-rename'; inp.value = r.name; inp.maxLength = 60;
    n.replaceWith(inp); inp.focus(); inp.select();
    const done = ok => { if (ok && inp.value.trim()) { r.name = inp.value.trim(); r.updated = Date.now(); save(); drawRoute(r); } renderList(); };
    inp.onkeydown = e => { if (e.key === 'Enter') done(true); if (e.key === 'Escape') done(false); e.stopPropagation(); };
    inp.onblur = () => done(true);
  }

  function moreMenu(r, row) {
    row.querySelector('.rt-more')?.remove();
    const m = document.createElement('div'); m.className = 'rt-more';
    m.innerHTML = `<button data-a="rename">Rename</button><button data-a="dup">Duplicate</button>
      <button data-a="rev">Reverse direction</button><button data-a="exp">Export this route</button>
      <button data-a="del" class="danger">Delete…</button>`;
    m.onclick = e => {
      const a = e.target.dataset.a; if (!a) return;
      if (a === 'rename') { m.remove(); rename(r, row); return; }
      if (a === 'dup') { const c = { ...r, id: uid(), name: r.name + ' copy', pts: r.pts.map(p => [...p]), updated: Date.now() };
        routes.push(c); save(); drawRoute(c); renderList(); toast('Route duplicated'); }
      if (a === 'rev') { r.pts.reverse(); r.updated = Date.now(); save(); drawRoute(r); renderList(); toast('Direction reversed'); }
      if (a === 'exp') exportRoutes([r], `${D.id}-${r.name}`);
      if (a === 'del') {
        m.innerHTML = `<div class="rt-confirm">Delete “${esc(r.name)}”? This can’t be undone.</div>
          <button data-a="yes" class="danger">Delete route</button><button data-a="no">Cancel</button>`;
        return;
      }
      if (a === 'yes') { toTrash(r); routes = routes.filter(x => x !== r); layers[r.id]?.remove(); delete layers[r.id]; save(); renderList(); toast('Moved to Recently deleted'); return; }
      m.remove();
    };
    row.after(m);
    setTimeout(() => document.addEventListener('mousedown', function off(ev) {
      if (!m.contains(ev.target)) { m.remove(); document.removeEventListener('mousedown', off); }
    }), 0);
  }

  // ---------- export / import
  function exportRoutes(list, base) {
    if (!list.length) { toast('No routes to export'); return; }
    const data = { app: 'arc-raiders-maps', version: 1, map: D.id, mapName: D.name, exported: new Date().toISOString(),
      routes: list.map(({ id, name, color, pts, updated }) => ({ id, name, color, pts, updated })) };
    const safe = base.replace(/[^\w\- ]+/g, '').trim().replace(/\s+/g, '-') || 'routes';
    Store.saveFile(`${safe}.json`, JSON.stringify(data, null, 1));
  }
  sec.querySelector('.rt-export').onclick = () => exportRoutes(routes, `${D.id}-routes`);
  const fileIn = sec.querySelector('input[type=file]');
  sec.querySelector('.rt-import').onclick = () => { fileIn.value = ''; fileIn.click(); };
  fileIn.onchange = () => {
    const f = fileIn.files[0]; if (!f) return;
    const rd = new FileReader();
    rd.onload = () => {
      let data; try { data = JSON.parse(rd.result); } catch (e) { toast('That file is not a routes file'); return; }
      const n = importData(data);
      if (n === null) toast('No routes found in that file');
      else toast(n ? `Imported ${n} route${n > 1 ? 's' : ''}` : 'Nothing new - those routes are already here');
    };
    rd.readAsText(f);
  };

  // ---------- drawing / editing
  const bar = document.createElement('div');
  bar.className = 'rt-bar'; bar.hidden = true;
  bar.innerHTML = `
    <input class="rt-title" maxlength="60" placeholder="Route name">
    <span class="rt-stat"></span>
    <button data-a="undo" title="Undo last point (⌫)">Undo</button>
    <button data-a="clear" title="Remove all points">Clear</button>
    <button data-a="cancel" title="Discard changes (Esc)">Cancel</button>
    <button data-a="save" class="primary" title="Save route (Enter)">Save route</button>
    <div class="rt-hint">Click the map to add points · drag a point to move it · click a point to remove it · click the line to insert a point</div>`;
  document.getElementById('map').append(bar);
  L.DomEvent.disableClickPropagation(bar); L.DomEvent.disableScrollPropagation(bar);

  let ed = null;   // { route|null, pts, color, history, group }
  const titleIn = bar.querySelector('.rt-title'), stat = bar.querySelector('.rt-stat');

  function startEdit(r) {
    if (ed) finish(false);
    if (allOff) setAllOff(false);
    if (r && r.hidden) { r.hidden = false; save(); }
    ed = { route: r, pts: r ? r.pts.map(p => [...p]) : [], color: r ? r.color : COLORS[routes.length % COLORS.length],
           history: [], group: L.layerGroup().addTo(map) };
    if (r) layers[r.id]?.remove();
    titleIn.value = r ? r.name : `Route ${routes.length + 1}`;
    bar.hidden = false; window.__drawing = true;
    map.getContainer().classList.add('rt-drawing');
    map.closePopup();
    redrawEdit();
    if (!r) titleIn.select();
  }
  function snapshot() { ed.history.push(ed.pts.map(p => [...p])); if (ed.history.length > 200) ed.history.shift(); }
  function redrawEdit() {
    ed.group.clearLayers();
    if (ed.pts.length > 1) {
      L.polyline(ed.pts, { renderer: svg, color: '#000', weight: 8, opacity: 0.45, interactive: false }).addTo(ed.group);
      const line = L.polyline(ed.pts, { renderer: svg, color: ed.color, weight: 5, dashArray: '10 6', className: 'rt-editline' }).addTo(ed.group);
      line.on('click', e => {           // insert a point on the nearest segment
        L.DomEvent.stop(e);
        const p = map.latLngToLayerPoint(e.latlng); let best = 0, bd = Infinity;
        for (let i = 1; i < ed.pts.length; i++) {
          const d = L.LineUtil.pointToSegmentDistance(p, map.latLngToLayerPoint(ed.pts[i - 1]), map.latLngToLayerPoint(ed.pts[i]));
          if (d < bd) { bd = d; best = i; }
        }
        snapshot(); ed.pts.splice(best, 0, [+e.latlng.lat.toFixed(1), +e.latlng.lng.toFixed(1)]); redrawEdit();
      });
    }
    ed.pts.forEach((p, i) => {
      const mk = L.marker(p, { draggable: true, keyboard: false, icon: L.divIcon({ className: '',
        html: `<div class="rt-pt" style="background:${i === 0 ? '#fff' : ed.color}">${i + 1}</div>`, iconSize: [22, 22], iconAnchor: [11, 11] }) });
      let moved = false;
      mk.on('dragstart', () => { moved = true; snapshot(); });
      mk.on('drag', ev => { ed.pts[i] = [+ev.latlng.lat.toFixed(1), +ev.latlng.lng.toFixed(1)]; ed.group.eachLayer(l => l instanceof L.Polyline && l.setLatLngs(ed.pts)); updateStat(); });
      mk.on('dragend', () => { redrawEdit(); setTimeout(() => moved = false, 0); });
      mk.on('click', ev => { L.DomEvent.stop(ev); if (moved) return; snapshot(); ed.pts.splice(i, 1); redrawEdit(); });
      mk.addTo(ed.group);
    });
    updateStat();
  }
  function updateStat() { stat.textContent = ed.pts.length ? `${ed.pts.length} pts · ${fmt(ed.pts)}` : 'Click the map to start'; }
  function finish(keep) {
    if (!ed) return;
    if (keep) {
      if (ed.pts.length < 2) { toast('A route needs at least 2 points'); return; }
      const name = titleIn.value.trim() || `Route ${routes.length + 1}`;
      let r = ed.route;
      if (r) { r.pts = ed.pts; r.name = name; r.updated = Date.now(); }
      else { r = { id: uid(), name, color: ed.color, pts: ed.pts, hidden: false, updated: Date.now() }; routes.push(r); }
      save(); drawRoute(r); toast(`Saved “${name}”`);
    } else if (ed.route) drawRoute(ed.route);
    ed.group.remove(); ed = null;
    bar.hidden = true; window.__drawing = false;
    map.getContainer().classList.remove('rt-drawing');
    renderList();
  }
  map.on('click', e => {
    if (!ed) return;
    snapshot(); ed.pts.push([+e.latlng.lat.toFixed(1), +e.latlng.lng.toFixed(1)]); redrawEdit();
  });
  bar.onclick = e => {
    const a = e.target.dataset.a; if (!a || !ed) return;
    if (a === 'undo' && ed.history.length) { ed.pts = ed.history.pop(); redrawEdit(); }
    if (a === 'clear' && ed.pts.length) { snapshot(); ed.pts = []; redrawEdit(); }
    if (a === 'cancel') finish(false);
    if (a === 'save') finish(true);
  };
  titleIn.onkeydown = e => { e.stopPropagation(); if (e.key === 'Enter') finish(true); if (e.key === 'Escape') finish(false); };
  addEventListener('keydown', e => {
    const typing = /INPUT|TEXTAREA/.test(document.activeElement.tagName);
    if (!ed) {
      if (!typing && !e.metaKey && !e.ctrlKey && e.key.toLowerCase() === 'r') { e.preventDefault(); startEdit(null); }
      return;
    }
    if (typing) return;
    if (e.key === 'Escape') finish(false);
    else if (e.key === 'Enter') finish(true);
    else if ((e.key === 'Backspace' || e.key === 'Delete' || (e.key === 'z' && (e.metaKey || e.ctrlKey))) && ed.history.length) {
      e.preventDefault(); ed.pts = ed.history.pop(); redrawEdit();
    }
  });

  // ---------- recovery: recently deleted, restore points, backup files
  const TRASH = 'arc-routes-trash', POINTS = 'arc-restore-points', LASTFILE = 'arc-last-file-backup';
  const MAPS = (window.SHARED && SHARED.maps) || [{ id: D.id, name: D.name }];
  const mapName = id => (MAPS.find(m => m.id === id) || {}).name || id;
  const valid = r => r && Array.isArray(r.pts) && r.pts.length > 1 &&
    r.pts.every(p => Array.isArray(p) && p.length === 2 && p.every(Number.isFinite));
  const ago = t => { const m = Math.round((Date.now() - t) / 60000);
    return m < 1 ? 'just now' : m < 60 ? `${m} min ago` : m < 1440 ? `${Math.round(m / 60)} h ago` : `${Math.round(m / 1440)} days ago`; };
  const when = t => new Date(t).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' });

  function allRoutes() {
    const o = {};
    for (const m of MAPS) { const r = (Store.get('arc-routes-' + m.id) || []).filter(valid); if (r.length) o[m.id] = r; }
    return o;
  }
  function backupObject(reason) {
    const maps = {};
    for (const [id, r] of Object.entries(allRoutes())) maps[id] = { mapName: mapName(id), routes: r };
    return { app: 'arc-raiders-maps', version: 1, kind: 'backup', created: new Date().toISOString(), reason, maps, trash: Store.get(TRASH) || [] };
  }
  // merge routes into a map, skipping ones that are already there (same id, or same name + points)
  function mergeInto(mapId, list) {
    const k = 'arc-routes-' + mapId, cur = (mapId === D.id ? routes : (Store.get(k) || []));
    const ids = new Set(cur.map(r => r.id)), sigs = new Set(cur.map(r => r.name + '|' + JSON.stringify(r.pts)));
    let n = 0;
    for (const r of list) {
      if (!valid(r)) continue;
      const sig = String(r.name) + '|' + JSON.stringify(r.pts);
      if ((r.id && ids.has(r.id)) || sigs.has(sig)) continue;
      cur.push({ id: r.id || uid(), name: String(r.name || 'Restored route').slice(0, 60),
        color: COLORS.includes(r.color) ? r.color : COLORS[0], pts: r.pts, hidden: false, updated: Date.now() });
      ids.add(cur[cur.length - 1].id); sigs.add(sig); n++;
    }
    if (mapId === D.id) { routes = cur; save(); routes.forEach(drawRoute); renderList(); }
    else Store.set(k, cur);
    return n;
  }
  function importData(data) {
    if (data && data.maps && typeof data.maps === 'object') {           // full backup (all maps)
      addRestorePoint('Before importing a backup');
      let n = 0;
      for (const [id, v] of Object.entries(data.maps)) n += mergeInto(id, (v && v.routes) || []);
      return n;
    }
    const list = Array.isArray(data) ? data : data && data.routes;      // single-map export
    if (!Array.isArray(list) || !list.filter(valid).length) return null;
    return mergeInto(data && data.map ? data.map : D.id, list);
  }
  function addRestorePoint(reason) {
    const maps = allRoutes();
    const pts = Store.get(POINTS) || [];
    if (!Object.keys(maps).length) return;
    if (pts.length && JSON.stringify(pts[0].maps) === JSON.stringify(maps)) return;   // nothing changed
    pts.unshift({ t: Date.now(), reason, maps });
    Store.set(POINTS, pts.slice(0, 40));
  }
  function toTrash(r) {
    const cutoff = Date.now() - 30 * 864e5;
    const t = (Store.get(TRASH) || []).filter(x => x.deletedAt > cutoff);
    t.unshift({ ...r, map: D.id, mapName: D.name, deletedAt: Date.now() });
    Store.set(TRASH, t.slice(0, 100));
  }
  function downloadBackup() {
    const b = backupObject('Saved by you');
    const n = Object.values(b.maps).reduce((a, m) => a + m.routes.length, 0);
    if (!n) { toast('No routes to back up yet'); return; }
    if (Store.native && window.webkit.messageHandlers.backupNow) {
      window.webkit.messageHandlers.backupNow.postMessage({});            // Mac app writes it to the backup folder
    } else {
      const d = new Date(), pad = x => String(x).padStart(2, '0');
      Store.saveFile(`ARC Raiders routes backup ${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}.${pad(d.getMinutes())}.json`,
        JSON.stringify(b, null, 1));
      toast('Backup file downloaded');
    }
    Store.set(LASTFILE, Date.now()); remind();
  }
  window.__onBackupSaved = name => toast(name ? 'Backup saved to Documents › ARC Raiders Maps Backups' : 'Nothing changed since the last backup');

  // reminder (browser only): routes exist but no backup file for 7+ days
  const remindEl = sec.querySelector('.rt-remind');
  function remind() {
    if (Store.native) { remindEl.hidden = true; return; }
    const last = Store.get(LASTFILE) || 0, has = Object.keys(allRoutes()).length;
    remindEl.hidden = !(has && Date.now() - last > 7 * 864e5);
    remindEl.innerHTML = `${last ? 'Last backup file: ' + ago(last) : 'You have no backup file yet'} · <a href="#">Download one now</a>`;
    remindEl.querySelector('a').onclick = e => { e.preventDefault(); downloadBackup(); };
  }

  // ---------- the "Backups & recently deleted" window
  const modal = document.createElement('div');
  modal.className = 'rt-modal'; modal.hidden = true;
  document.body.append(modal);
  function openBackups() {
    const trash = (Store.get(TRASH) || []).filter(x => x.deletedAt > Date.now() - 30 * 864e5);
    const points = Store.get(POINTS) || [];
    const count = m => { const v = Object.values(m); const n = v.reduce((a, r) => a + r.length, 0);
      return `${n} route${n === 1 ? '' : 's'} on ${v.length} map${v.length === 1 ? '' : 's'}`; };
    modal.innerHTML = `<div class="rt-dialog" role="dialog" aria-label="Backups and recently deleted">
      <div class="rt-dh"><b>Backups &amp; recovery</b><button class="rt-x" title="Close (Esc)">✕</button></div>
      <div class="rt-dbody">
        <h4>Recently deleted <span>kept for 30 days</span></h4>
        ${trash.length ? trash.map((x, i) => `<div class="rt-li"><div><b>${esc(x.name)}</b><small>${esc(x.mapName || mapName(x.map))} · deleted ${ago(x.deletedAt)}</small></div>
          <button data-trash="${i}">Restore</button><button data-forget="${i}" class="ghost" title="Delete forever">✕</button></div>`).join('')
          : '<p class="rt-none">Nothing deleted recently.</p>'}
        <h4>Automatic restore points <span>saved as you work, and when you open or close a map</span></h4>
        ${points.length ? points.map((p, i) => `<div class="rt-li"><div><b>${when(p.t)}</b><small>${esc(p.reason)} · ${count(p.maps)}</small></div>
          <button data-point="${i}">Restore</button><button data-pfile="${i}" class="ghost" title="Save as a file">⤓</button></div>`).join('')
          : '<p class="rt-none">No restore points yet - they appear once you have routes.</p>'}
        <p class="rt-note">Restoring only adds back routes that are missing. It never deletes or overwrites your current routes.</p>
        <h4>Backup files</h4>
        ${Store.native
          ? `<p class="rt-note">The app saves a backup file automatically every time you open or quit it, in <b>Documents › ARC Raiders Maps Backups</b> (newest 50 kept). To bring one back, click <b>Import a backup file</b>.</p>
             <div class="rt-row2"><button data-act="now">Back up now</button><button data-act="folder">Open backup folder</button><button data-act="import">Import a backup file</button></div>`
          : `<p class="rt-note">Browsers can’t save files by themselves, and clearing your browser data also clears the restore points above. Download a backup file now and then and keep it safe.</p>
             <div class="rt-row2"><button data-act="now">Download backup file</button><button data-act="import">Import a backup file</button></div>
             <p class="rt-note">${Store.get(LASTFILE) ? 'Last backup file: ' + when(Store.get(LASTFILE)) : 'No backup file downloaded yet.'}</p>`}
      </div></div>`;
    modal.hidden = false;
    modal.querySelector('.rt-x').onclick = closeBackups;
    modal.onclick = e => {
      if (e.target === modal) return closeBackups();
      const b = e.target.closest('button'); if (!b) return;
      if (b.dataset.trash != null) {
        const x = trash[+b.dataset.trash], n = mergeInto(x.map, [x]);
        Store.set(TRASH, (Store.get(TRASH) || []).filter(y => !(y.id === x.id && y.deletedAt === x.deletedAt)));
        toast(n ? `Restored “${x.name}”${x.map !== D.id ? ' to ' + (x.mapName || mapName(x.map)) : ''}` : 'That route is already back');
        openBackups();
      } else if (b.dataset.forget != null) {
        const x = trash[+b.dataset.forget];
        Store.set(TRASH, (Store.get(TRASH) || []).filter(y => !(y.id === x.id && y.deletedAt === x.deletedAt)));
        openBackups();
      } else if (b.dataset.point != null) {
        const p = points[+b.dataset.point]; let n = 0;
        for (const [id, list] of Object.entries(p.maps)) n += mergeInto(id, list);
        toast(n ? `Restored ${n} route${n > 1 ? 's' : ''}` : 'Nothing missing - all those routes are already here');
        openBackups();
      } else if (b.dataset.pfile != null) {
        const p = points[+b.dataset.pfile], maps = {};
        for (const [id, r] of Object.entries(p.maps)) maps[id] = { mapName: mapName(id), routes: r };
        Store.saveFile(`ARC Raiders routes restore point ${new Date(p.t).toISOString().slice(0, 16).replace('T', ' ').replace(':', '.')}.json`,
          JSON.stringify({ app: 'arc-raiders-maps', version: 1, kind: 'backup', created: new Date(p.t).toISOString(), reason: p.reason, maps }, null, 1));
      } else if (b.dataset.act === 'now') { downloadBackup(); openBackups(); }
      else if (b.dataset.act === 'folder') window.webkit.messageHandlers.openBackups.postMessage({});
      else if (b.dataset.act === 'import') { fileIn.value = ''; fileIn.click(); }
    };
  }
  function closeBackups() { modal.hidden = true; }
  sec.querySelector('.rt-backups').onclick = openBackups;
  addEventListener('keydown', e => { if (e.key === 'Escape' && !modal.hidden) closeBackups(); });

  addRestorePoint('Opened ' + D.name);                        // snapshot at the start of every session
  addEventListener('pagehide', () => addRestorePoint('Closed ' + D.name));
  document.addEventListener('visibilitychange', () => { if (document.hidden) addRestorePoint('Closed ' + D.name); });

  function setAllOff(v) { allOff = v; Store.set(ALLOFF, v ? 1 : 0); routes.forEach(drawRoute); renderList(); }
  const eyeAll = sec.querySelector('.rt-eyeall');
  eyeAll.onclick = () => setAllOff(!allOff);

  routes.forEach(drawRoute);
  renderList();
  remind();
  return { add: list => mergeInto(D.id, list), toast };
};
