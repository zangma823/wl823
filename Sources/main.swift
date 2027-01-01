import Cocoa
import WebKit

final class AppDelegate: NSObject, NSApplicationDelegate, WKNavigationDelegate, WKUIDelegate, NSWindowDelegate {
    var window: NSWindow!
    var webView: WKWebView!
    var popupWindows: [NSWindow] = []
    var popupWebViews: [WKWebView] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true

        window = makeWindow(width: 1280, height: 800, title: "HOME NETWORK")
        window.contentView = webView
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        if let url = URL(string: "http://192.168.50.5:3080") {
            webView.load(URLRequest(url: url))
        }
        buildMenu()
    }

    func makeWindow(width: CGFloat, height: CGFloat, title: String) -> NSWindow {
        let w = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: width, height: height),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered, defer: false)
        w.title = title
        w.minSize = NSSize(width: 900, height: 600)
        w.isReleasedWhenClosed = false
        w.delegate = self
        return w
    }

    // target=_blank / window.open: open a normal-sized new window.
    // Returning the web view lets WebKit load the request into it.
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        let popup = WKWebView(frame: .zero, configuration: configuration)
        popup.navigationDelegate = self
        popup.uiDelegate = self
        popup.allowsBackForwardNavigationGestures = true

        let host = navigationAction.request.url?.host ?? "HOME NETWORK"
        let win = makeWindow(width: 1100, height: 750, title: host)
        win.contentView = popup
        // Cascade slightly from the main window so it is clearly a new window.
        if let main = window {
            let f = main.frame
            win.setFrameOrigin(NSPoint(x: f.origin.x + 40, y: f.origin.y - 40))
        } else {
            win.center()
        }
        popupWindows.append(win)
        popupWebViews.append(popup)
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        return popup
    }

    func webViewDidClose(_ webView: WKWebView) {
        if let idx = popupWebViews.firstIndex(of: webView) {
            popupWindows[idx].close()
        }
    }

    func windowWillClose(_ notification: Notification) {
        guard let win = notification.object as? NSWindow,
              let idx = popupWindows.firstIndex(of: win) else { return }
        popupWindows.remove(at: idx)
        popupWebViews.remove(at: idx)
    }

    func buildMenu() {
        let mainMenu = NSMenu()
        let appItem = NSMenuItem()
        mainMenu.addItem(appItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "重新加载", action: #selector(reloadPage), keyEquivalent: "r")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "退出 HOME NETWORK", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        NSApp.mainMenu = mainMenu
    }

    @objc func reloadPage() {
        (NSApp.keyWindow?.contentView as? WKWebView ?? webView)?.reload()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
