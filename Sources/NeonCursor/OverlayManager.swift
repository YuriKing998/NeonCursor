import AppKit

final class OverlayManager {
    private var windows: [OverlayWindow] = []
    private var timer: Timer?
    private var clickMonitor: Any?
    private var history: [(point: NSPoint, time: TimeInterval)] = []
    private var ripples: [ClickRipple] = []

    func start() {
        rebuildWindows()
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] _ in
            guard let self = self, SettingsStore.shared.clickRippleEnabled else { return }
            let clickPoint = NSEvent.mouseLocation
            DispatchQueue.main.async {
                self.ripples.append(ClickRipple(point: clickPoint, time: ProcessInfo.processInfo.systemUptime))
            }
        }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.tick() }
        if let timer { RunLoop.main.add(timer, forMode: .common) }
    }

    deinit {
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        timer?.invalidate()
    }

    func rebuildWindows() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
        for screen in NSScreen.screens {
            let window = OverlayWindow(screen: screen)
            windows.append(window)
        }
        applySettings()
    }

    func applySettings() {
        for window in windows { window.overlayView?.isHidden = !SettingsStore.shared.enabled }
    }

    private func tick() {
        let now = ProcessInfo.processInfo.systemUptime
        let point = NSEvent.mouseLocation
        history.append((point, now))
        let cutoff = now - max(2.0, SettingsStore.shared.trailDuration + 0.2)
        history.removeAll { $0.time < cutoff }
        ripples.removeAll { now - $0.time > 0.8 }
        for window in windows { window.overlayView?.update(cursor: point, history: history, ripples: ripples, now: now) }
    }
}

final class OverlayWindow: NSWindow {
    var overlayView: CursorEffectView? { contentView as? CursorEffectView }

    init(screen: NSScreen) {
        super.init(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        setFrame(screen.frame, display: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        contentView = CursorEffectView(frame: NSRect(origin: .zero, size: screen.frame.size), screenOrigin: screen.frame.origin)
        orderFrontRegardless()
    }
}
