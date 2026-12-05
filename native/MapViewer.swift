// MapViewer: a tiny native window for the ARC Raiders map pages.
// One binary is shared by every map app; each app's Info.plist says which page to open (ARCStartPage).
// The page files live in the "app" folder next to the apps, so build.py keeps refreshing them all.
import Cocoa
import WebKit
import UniformTypeIdentifiers

/// Invisible strip along the top of the window: drag it to move the window, double-click to zoom
/// (the title bar is transparent and the page runs underneath it).
final class DragStrip: NSView {
    override func mouseDown(with e: NSEvent) {
        if e.clickCount == 2 { window?.performZoom(nil) } else { window?.performDrag(with: e) }
    }
    override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate,
                         WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
    var window: NSWindow!
    var web: WKWebView!
    var appFolder: URL!
    var titleObs: NSKeyValueObservation?
    var store: [String: String] = [:]

    let info = Bundle.main.infoDictionary ?? [:]
    var appName: String { (info["CFBundleName"] as? String) ?? "ARC Raiders Maps" }
    var startPage: String { (info["ARCStartPage"] as? String) ?? "index.html" }

    // ---------- shared storage (one JSON file for all map apps)
    var storeURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ARC Raiders Maps", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("store.json")
    }
    func loadStore() {
        if let d = try? Data(contentsOf: storeURL),
           let o = try? JSONSerialization.jsonObject(with: d) as? [String: String] { store = o }
    }
    func injectStore() {
        let ucc = web.configuration.userContentController
        ucc.removeAllUserScripts()
        let json = (try? JSONSerialization.data(withJSONObject: store)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
        ucc.addUserScript(WKUserScript(source: "window.__NATIVE_STORE = \(json);",
                                       injectionTime: .atDocumentStart, forMainFrameOnly: true))
    }

    // ---------- automatic backup files: Documents/ARC Raiders Maps Backups (newest 50 kept)
    var backupDir: URL {
        let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ARC Raiders Maps Backups", isDirectory: true)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }
    func backupContent() -> [String: Any] {
        var maps: [String: Any] = [:]
        var trash: [Any] = []
        for (k, v) in store {
            guard let d = v.data(using: .utf8), let arr = try? JSONSerialization.jsonObject(with: d) as? [Any], !arr.isEmpty else { continue }
            if k == "arc-routes-trash" { trash = arr }
            else if k.hasPrefix("arc-routes-") { maps[String(k.dropFirst("arc-routes-".count))] = ["routes": arr] }
        }
        return ["maps": maps, "trash": trash]
    }
    func backupFiles() -> [URL] {
        ((try? FileManager.default.contentsOfDirectory(at: backupDir, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "json" && $0.lastPathComponent.hasPrefix("Routes backup ") }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }
    /// Writes a backup if there are routes and something changed since the newest backup. Returns the file name.
    @discardableResult
    func writeBackup(reason: String) -> String? {
        loadStore()
        let content = backupContent()
        let maps = content["maps"] as? [String: Any] ?? [:], trash = content["trash"] as? [Any] ?? []
        if maps.isEmpty && trash.isEmpty { return nil }
        let sig = try? JSONSerialization.data(withJSONObject: content, options: [.sortedKeys])
        if let last = backupFiles().first, let d = try? Data(contentsOf: last),
           let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] {
            let prev: [String: Any] = ["maps": o["maps"] ?? [String: Any](), "trash": o["trash"] ?? [Any]()]
            if let ps = try? JSONSerialization.data(withJSONObject: prev, options: [.sortedKeys]), ps == sig { return nil }
        }
        var obj = content
        obj["app"] = "arc-raiders-maps"; obj["version"] = 1; obj["kind"] = "backup"; obj["reason"] = reason
        obj["created"] = ISO8601DateFormatter().string(from: Date())
        let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd 'at' HH.mm.ss"
        let name = "Routes backup \(f.string(from: Date())).json"
        guard let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]) else { return nil }
        try? data.write(to: backupDir.appendingPathComponent(name), options: .atomic)
        for old in backupFiles().dropFirst(50) { try? FileManager.default.trashItem(at: old, resultingItemURL: nil) }
        return name
    }

    func findAppFolder() -> URL? {
        var dir = Bundle.main.bundleURL.deletingLastPathComponent()
        for _ in 0..<3 {
            let c = dir.appendingPathComponent("app", isDirectory: true)
            if FileManager.default.fileExists(atPath: c.appendingPathComponent("map.html").path) { return c }
            dir = dir.deletingLastPathComponent()
        }
        return nil
    }

    // ---------- launch
    func applicationDidFinishLaunching(_ note: Notification) {
        buildMenu()
        guard let folder = findAppFolder() else {
            let a = NSAlert()
            a.messageText = "Map files not found"
            a.informativeText = "Keep this app inside the “ARC Raiders Maps” folder, next to the “app” folder."
            a.runModal(); NSApp.terminate(nil); return
        }
        appFolder = folder
        loadStore()
        writeBackup(reason: "App opened")         // snapshot before anything can change this session

        let cfg = WKWebViewConfiguration()
        cfg.userContentController.add(self, name: "store")
        cfg.userContentController.add(self, name: "saveFile")
        cfg.userContentController.add(self, name: "backupNow")
        cfg.userContentController.add(self, name: "openBackups")
        cfg.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        cfg.websiteDataStore = .default()

        web = WKWebView(frame: .zero, configuration: cfg)
        web.navigationDelegate = self
        web.uiDelegate = self
        web.allowsMagnification = true
        web.setValue(false, forKey: "drawsBackground")
        injectStore()

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1440, height: 900),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                          backing: .buffered, defer: false)
        window.title = appName
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.backgroundColor = NSColor(red: 0.86, green: 0.89, blue: 0.93, alpha: 1)
        let root = NSView()
        window.contentView = root
        web.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(web)
        let strip = DragStrip()
        strip.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(strip)
        NSLayoutConstraint.activate([
            web.leadingAnchor.constraint(equalTo: root.leadingAnchor), web.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            web.topAnchor.constraint(equalTo: root.topAnchor), web.bottomAnchor.constraint(equalTo: root.bottomAnchor),
            strip.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 80),   // keep the window buttons clickable
            strip.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            strip.topAnchor.constraint(equalTo: root.topAnchor), strip.heightAnchor.constraint(equalToConstant: 28),
        ])
        window.minSize = NSSize(width: 640, height: 420)
        window.delegate = self
        window.center()
        window.setFrameAutosaveName((info["CFBundleIdentifier"] as? String) ?? "arcmaps")
        window.makeKeyAndOrderFront(nil)
        titleObs = web.observe(\.title) { [weak self] w, _ in
            if let t = w.title, !t.isEmpty { self?.window.title = t }
        }
        web.loadFileURL(folder.appendingPathComponent(startPage), allowingReadAccessTo: folder)
        NSApp.activate(ignoringOtherApps: true)
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ s: NSApplication) -> Bool { true }
    func applicationWillTerminate(_ note: Notification) { writeBackup(reason: "App closed") }

    // ---------- messages from the page
    func userContentController(_ ucc: WKUserContentController, didReceive msg: WKScriptMessage) {
        if msg.name == "backupNow" {
            let name = writeBackup(reason: "Saved by you")
            let arg = name.map { "'\($0.replacingOccurrences(of: "'", with: ""))'" } ?? "null"
            web.evaluateJavaScript("window.__onBackupSaved && window.__onBackupSaved(\(arg))")
            return
        }
        if msg.name == "openBackups" {
            if let f = backupFiles().first { NSWorkspace.shared.activateFileViewerSelecting([f]) }
            else { NSWorkspace.shared.open(backupDir) }
            return
        }
        guard let body = msg.body as? [String: Any] else { return }
        if msg.name == "store", let key = body["key"] as? String {
            loadStore()                                   // pick up changes made by the other map apps
            if let v = body["value"] as? String { store[key] = v } else { store.removeValue(forKey: key) }
            if let d = try? JSONSerialization.data(withJSONObject: store, options: [.prettyPrinted, .sortedKeys]) {
                try? d.write(to: storeURL, options: .atomic)
            }
            injectStore()
        } else if msg.name == "saveFile", let name = body["name"] as? String, let content = body["content"] as? String {
            let p = NSSavePanel()
            p.nameFieldStringValue = name
            p.allowedContentTypes = [.json]
            p.canCreateDirectories = true
            p.beginSheetModal(for: window) { r in
                if r == .OK, let url = p.url { try? content.write(to: url, atomically: true, encoding: .utf8) }
            }
        }
    }

    // ---------- navigation: stay inside the map files, send web links to the browser
    func webView(_ w: WKWebView, decidePolicyFor a: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = a.request.url else { decisionHandler(.allow); return }
        if url.isFileURL || url.scheme == "about" || url.scheme == "blob" || url.scheme == "data" {
            if url.isFileURL && a.targetFrame?.isMainFrame != false { loadStore(); injectStore() }
            decisionHandler(.allow)
        } else if a.navigationType == .linkActivated || a.targetFrame == nil {
            NSWorkspace.shared.open(url); decisionHandler(.cancel)
        } else {
            decisionHandler(.allow)
        }
    }
    func webView(_ w: WKWebView, createWebViewWith c: WKWebViewConfiguration, for a: WKNavigationAction,
                 windowFeatures f: WKWindowFeatures) -> WKWebView? {
        if let url = a.request.url {
            if url.isFileURL { w.load(a.request) } else { NSWorkspace.shared.open(url) }
        }
        return nil
    }

    // ---------- self-test hook (developer use): ARC_SELFTEST_JS=<file.js> runs it after load, prints the result, quits
    var selfTestDone = false
    func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
        guard !selfTestDone, let path = ProcessInfo.processInfo.environment["ARC_SELFTEST_JS"],
              let js = try? String(contentsOfFile: path, encoding: .utf8) else { return }
        if w.url?.lastPathComponent.hasPrefix("open-") == true { return }   // wait for the redirect to the map
        selfTestDone = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            w.callAsyncJavaScript(js, arguments: [:], in: nil, in: .page) { r in
                switch r {
                case .success(let v): print("SELFTEST:", v ?? "nil")
                case .failure(let e): print("SELFTEST-ERROR:", e)
                }
                fflush(stdout)
                NSApp.terminate(nil)
            }
        }
    }

    // ---------- file picker (route import) and JS dialogs
    func webView(_ w: WKWebView, runOpenPanelWith p: WKOpenPanelParameters, initiatedByFrame f: WKFrameInfo,
                 completionHandler: @escaping ([URL]?) -> Void) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = p.allowsMultipleSelection
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.json]
        panel.directoryURL = backupDir
        panel.beginSheetModal(for: window) { r in completionHandler(r == .OK ? panel.urls : nil) }
    }
    func webView(_ w: WKWebView, runJavaScriptAlertPanelWithMessage m: String, initiatedByFrame f: WKFrameInfo,
                 completionHandler: @escaping () -> Void) {
        let a = NSAlert(); a.messageText = m; a.beginSheetModal(for: window) { _ in completionHandler() }
    }
    func webView(_ w: WKWebView, runJavaScriptConfirmPanelWithMessage m: String, initiatedByFrame f: WKFrameInfo,
                 completionHandler: @escaping (Bool) -> Void) {
        let a = NSAlert(); a.messageText = m; a.addButton(withTitle: "OK"); a.addButton(withTitle: "Cancel")
        a.beginSheetModal(for: window) { r in completionHandler(r == .alertFirstButtonReturn) }
    }

    // ---------- menus (also gives copy/paste in text fields, Cmd+Q, Cmd+W, Cmd+R)
    @objc func reload(_ s: Any?) { loadStore(); injectStore(); web.reload() }
    @objc func zoomIn(_ s: Any?) { web.pageZoom = min(web.pageZoom + 0.1, 2) }
    @objc func zoomOut(_ s: Any?) { web.pageZoom = max(web.pageZoom - 0.1, 0.5) }
    @objc func zoomReset(_ s: Any?) { web.pageZoom = 1 }
    @objc func openDataFolder(_ s: Any?) { NSWorkspace.shared.activateFileViewerSelecting([storeURL]) }
    @objc func openBackupFolder(_ s: Any?) { NSWorkspace.shared.open(backupDir) }

    func buildMenu() {
        let main = NSMenu()
        func add(_ title: String, _ items: [NSMenuItem]) {
            let it = NSMenuItem(); let m = NSMenu(title: title); items.forEach { m.addItem($0) }
            it.submenu = m; main.addItem(it)
        }
        func item(_ t: String, _ a: Selector?, _ k: String, _ mods: NSEvent.ModifierFlags = .command, target: AnyObject? = nil) -> NSMenuItem {
            let i = NSMenuItem(title: t, action: a, keyEquivalent: k); i.keyEquivalentModifierMask = mods; i.target = target; return i
        }
        add(appName, [
            item("About \(appName)", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), ""),
            .separator(),
            item("Hide \(appName)", #selector(NSApplication.hide(_:)), "h"),
            item("Hide Others", #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]),
            .separator(),
            item("Quit \(appName)", #selector(NSApplication.terminate(_:)), "q"),
        ])
        add("Edit", [
            item("Undo", Selector(("undo:")), "z"), item("Redo", Selector(("redo:")), "z", [.command, .shift]),
            .separator(),
            item("Cut", #selector(NSText.cut(_:)), "x"), item("Copy", #selector(NSText.copy(_:)), "c"),
            item("Paste", #selector(NSText.paste(_:)), "v"), item("Select All", #selector(NSText.selectAll(_:)), "a"),
        ])
        add("View", [
            item("Reload", #selector(reload(_:)), "r", target: self),
            .separator(),
            item("Zoom In", #selector(zoomIn(_:)), "=", target: self),
            item("Zoom Out", #selector(zoomOut(_:)), "-", target: self),
            item("Actual Size", #selector(zoomReset(_:)), "0", target: self),
            .separator(),
            item("Enter Full Screen", #selector(NSWindow.toggleFullScreen(_:)), "f", [.command, .control]),
            .separator(),
            item("Show Saved Data in Finder", #selector(openDataFolder(_:)), "", target: self),
            item("Show Route Backups in Finder", #selector(openBackupFolder(_:)), "", target: self),
        ])
        add("Window", [
            item("Minimize", #selector(NSWindow.performMiniaturize(_:)), "m"),
            item("Close", #selector(NSWindow.performClose(_:)), "w"),
        ])
        NSApp.mainMenu = main
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
