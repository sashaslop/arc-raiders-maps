// Shared key/value storage.
// Inside the Mac apps, values live in one JSON file on disk
// (~/Library/Application Support/ARC Raiders Maps/store.json), shared by every map app.
// In a normal browser it falls back to localStorage.
(function () {
  const native = !!(window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.store);
  const mem = native ? Object.assign({}, window.__NATIVE_STORE || {}) : null;
  window.Store = {
    native,
    get(key) {
      let raw = null;
      try { raw = native ? (key in mem ? mem[key] : null) : localStorage.getItem(key); } catch (e) {}
      if (raw == null) return null;
      try { return JSON.parse(raw); } catch (e) { return raw; }
    },
    set(key, value) {
      const raw = value == null ? null : JSON.stringify(value);
      if (native) {
        if (raw == null) delete mem[key]; else mem[key] = raw;
        try { window.webkit.messageHandlers.store.postMessage({ key, value: raw }); } catch (e) {}
      } else {
        try { raw == null ? localStorage.removeItem(key) : localStorage.setItem(key, raw); } catch (e) {}
      }
    },
    // save a text file: native save dialog in the app, a download in a browser
    saveFile(name, text) {
      if (native && window.webkit.messageHandlers.saveFile) {
        window.webkit.messageHandlers.saveFile.postMessage({ name, content: text });
        return;
      }
      const a = document.createElement('a');
      a.href = URL.createObjectURL(new Blob([text], { type: 'application/json' }));
      a.download = name; document.body.append(a); a.click();
      setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 1000);
    },
  };
})();
