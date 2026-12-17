import AppKit
import ServiceManagement

@main
struct NeonCursorMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var overlay: OverlayManager!
    private var settingsWindow: SettingsWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        overlay = OverlayManager()
        overlay.start()
        buildMenu()
        NotificationCenter.default.addObserver(self, selector: #selector(refreshScreens), name: NSApplication.didChangeScreenParametersNotification, object: nil)
    }

    @objc private func refreshScreens() { overlay.rebuildWindows() }

    private func buildMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.title = "🌈"
        let menu = NSMenu()
        let toggle = NSMenuItem(title: "关闭光效", action: #selector(toggleEffect), keyEquivalent: "")
        toggle.target = self
        toggle.tag = 100
        menu.addItem(toggle)
        menu.addItem(.separator())
        let settings = NSMenuItem(title: "设置…", action: #selector(openSettings), keyEquivalent: ",")
        settings.target = self
        menu.addItem(settings)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "退出 NeonCursor", action: #selector(quit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        statusItem.menu = menu
        updateMenuTitle()
    }

    private func updateMenuTitle() {
        guard let item = statusItem.menu?.item(withTag: 100) else { return }
        item.title = SettingsStore.shared.enabled ? "关闭光效" : "开启光效"
    }

    @objc private func toggleEffect() {
        SettingsStore.shared.enabled.toggle()
        overlay.applySettings()
        updateMenuTitle()
    }

    @objc private func openSettings() {
        if settingsWindow == nil { settingsWindow = SettingsWindowController(onChange: { [weak self] in self?.overlay.applySettings(); self?.updateMenuTitle() }) }
        settingsWindow?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
