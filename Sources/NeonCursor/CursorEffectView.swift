import AppKit

struct ClickRipple {
    let point: NSPoint
    let time: TimeInterval
}

final class CursorEffectView: NSView {
    private let screenOrigin: NSPoint
    private var cursor = NSPoint.zero
    private var history: [(point: NSPoint, time: TimeInterval)] = []
    private var ripples: [ClickRipple] = []
    private var now: TimeInterval = 0

    init(frame: NSRect, screenOrigin: NSPoint) {
        self.screenOrigin = screenOrigin
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func update(cursor: NSPoint, history: [(point: NSPoint, time: TimeInterval)], ripples: [ClickRipple], now: TimeInterval) {
        self.cursor = cursor
        self.history = history
        self.ripples = ripples
        self.now = now
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        guard SettingsStore.shared.enabled, let context = NSGraphicsContext.current?.cgContext else { return }
        let local = NSPoint(x: cursor.x - screenOrigin.x, y: cursor.y - screenOrigin.y)
        let diameter = SettingsStore.shared.diameter
        let radius = diameter / 2
        let duration = max(0.1, SettingsStore.shared.trailDuration)
        let strength = SettingsStore.shared.trailStrength
        let trailWidth = SettingsStore.shared.trailWidth

        // Draw fading cursor trail.
        let visible = history.filter { now - $0.time <= duration }
        if visible.count > 1 {
            for index in 1..<visible.count {
                let a = visible[index - 1]
                let b = visible[index]
                let age = now - b.time
                let fade = max(0, 1 - age / duration) * strength
                let hue = CGFloat((b.time * 0.22).truncatingRemainder(dividingBy: 1))
                let color = NSColor(calibratedHue: hue, saturation: 1, brightness: 1, alpha: fade)
                let p1 = NSPoint(x: a.point.x - screenOrigin.x, y: a.point.y - screenOrigin.y)
                let p2 = NSPoint(x: b.point.x - screenOrigin.x, y: b.point.y - screenOrigin.y)
                context.saveGState()
                context.setLineCap(.round)
                context.setLineWidth(max(1, trailWidth * fade))
                context.setShadow(offset: .zero, blur: 9 * fade, color: color.cgColor)
                context.setStrokeColor(color.cgColor)
                context.move(to: p1); context.addLine(to: p2); context.strokePath()
                context.restoreGState()
            }
        }

        // Optional rainbow ripple at each mouse click.
        if SettingsStore.shared.clickRippleEnabled {
            let rippleDuration = 0.72
            for ripple in ripples {
                let age = now - ripple.time
                guard age >= 0, age < rippleDuration else { continue }
                let progress = CGFloat(age / rippleDuration)
                let center = NSPoint(x: ripple.point.x - screenOrigin.x, y: ripple.point.y - screenOrigin.y)
                let rippleRadius = 9 + progress * 58
                let alpha = (1 - progress) * 0.9
                for segment in 0..<48 {
                    let start = CGFloat(segment) / 48 * 2 * .pi
                    let end = CGFloat(segment + 1) / 48 * 2 * .pi
                    let hue = CGFloat(segment) / 48
                    let color = NSColor(calibratedHue: hue, saturation: 1, brightness: 1, alpha: alpha)
                    let path = NSBezierPath()
                    path.lineWidth = max(1.5, 4 * (1 - progress))
                    path.lineCapStyle = .round
                    path.appendArc(withCenter: center, radius: rippleRadius, startAngle: start * 180 / .pi, endAngle: end * 180 / .pi, clockwise: false)
                    context.saveGState()
                    context.setShadow(offset: .zero, blur: 10 * (1 - progress), color: color.cgColor)
                    color.setStroke(); path.stroke()
                    context.restoreGState()
                }
            }
        }

        // Rainbow cursor ring.
        let segments = 72
        for i in 0..<segments {
            let start = CGFloat(i) / CGFloat(segments) * 2 * .pi
            let end = CGFloat(i + 1) / CGFloat(segments) * 2 * .pi
            let hue = CGFloat(i) / CGFloat(segments)
            let color = NSColor(calibratedHue: hue, saturation: 1, brightness: 1, alpha: 0.98)
            let path = NSBezierPath()
            path.lineWidth = max(2, diameter * 0.055)
            path.lineCapStyle = .round
            path.appendArc(withCenter: local, radius: radius, startAngle: start * 180 / .pi, endAngle: end * 180 / .pi, clockwise: false)
            context.saveGState()
            context.setShadow(offset: .zero, blur: 8, color: color.withAlphaComponent(0.9).cgColor)
            color.setStroke(); path.stroke()
            context.restoreGState()
        }
        let center = NSBezierPath(ovalIn: NSRect(x: local.x - 2, y: local.y - 2, width: 4, height: 4))
        NSColor.white.withAlphaComponent(0.85).setFill(); center.fill()
    }
}
