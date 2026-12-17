import AppKit

final class SettingsWindowController: NSWindowController {
    private let onChange: () -> Void
    private let diameterValue = NSTextField(labelWithString: "")
    private let durationValue = NSTextField(labelWithString: "")
    private let strengthValue = NSTextField(labelWithString: "")
    private let trailWidthValue = NSTextField(labelWithString: "")
    private let launchCheckbox = NSButton(checkboxWithTitle: "登录时自动启动 NeonCursor", target: nil, action: nil)
    private let rippleCheckbox = NSButton(checkboxWithTitle: "启用点击彩色扩散效果", target: nil, action: nil)

    init(onChange: @escaping () -> Void) {
        self.onChange = onChange
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 430, height: 465), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "NeonCursor 设置"
        window.center()
        super.init(window: window)
        buildUI()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildUI() {
        guard let content = window?.contentView else { return }
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 15
        stack.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 24)
        ])

        let title = NSTextField(labelWithString: "光效设置")
        title.font = .boldSystemFont(ofSize: 18)
        stack.addArrangedSubview(title)

        let diameter = makeSliderRow(title: "光圈大小", min: 20, max: 110, value: SettingsStore.shared.diameter, label: diameterValue) { value in
            SettingsStore.shared.diameter = value
            self.diameterValue.stringValue = "\(Int(value)) px"
            self.onChange()
        }
        stack.addArrangedSubview(diameter)
        diameterValue.stringValue = "\(Int(SettingsStore.shared.diameter)) px"

        let duration = makeSliderRow(title: "拖尾长度", min: 0.1, max: 2.0, value: CGFloat(SettingsStore.shared.trailDuration), label: durationValue) { value in
            SettingsStore.shared.trailDuration = Double(value)
            self.durationValue.stringValue = String(format: "%.1f 秒", Double(value))
            self.onChange()
        }
        stack.addArrangedSubview(duration)
        durationValue.stringValue = String(format: "%.1f 秒", SettingsStore.shared.trailDuration)

        let strength = makeSliderRow(title: "拖尾浓度", min: 0.1, max: 1.0, value: SettingsStore.shared.trailStrength, label: strengthValue) { value in
            SettingsStore.shared.trailStrength = value
            self.strengthValue.stringValue = "\(Int(value * 100))%"
            self.onChange()
        }
        stack.addArrangedSubview(strength)
        strengthValue.stringValue = "\(Int(SettingsStore.shared.trailStrength * 100))%"

        let trailWidth = makeSliderRow(title: "拖尾宽度", min: 1, max: 30, value: SettingsStore.shared.trailWidth, label: trailWidthValue) { value in
            SettingsStore.shared.trailWidth = value
            self.trailWidthValue.stringValue = "\(Int(value)) px"
            self.onChange()
        }
        stack.addArrangedSubview(trailWidth)
        trailWidthValue.stringValue = "\(Int(SettingsStore.shared.trailWidth)) px"

        rippleCheckbox.target = self
        rippleCheckbox.action = #selector(toggleRipple(_:))
        rippleCheckbox.state = SettingsStore.shared.clickRippleEnabled ? .on : .off
        stack.addArrangedSubview(rippleCheckbox)

        launchCheckbox.target = self
        launchCheckbox.action = #selector(toggleLaunch(_:))
        launchCheckbox.state = SettingsStore.shared.launchAtLogin ? .on : .off
        stack.addArrangedSubview(launchCheckbox)

        let note = NSTextField(wrappingLabelWithString: "提示：开机自启需要 macOS 13 或更高版本，并可能需要在系统设置的“通用 > 登录项”中允许。")
        note.font = .systemFont(ofSize: 11)
        note.textColor = .secondaryLabelColor
        stack.addArrangedSubview(note)
    }

    private func makeSliderRow(title: String, min: CGFloat, max: CGFloat, value: CGFloat, label: NSTextField, changed: @escaping (CGFloat) -> Void) -> NSView {
        let container = NSStackView()
        container.orientation = .vertical
        container.alignment = .leading
        container.spacing = 5
        let header = NSStackView()
        header.orientation = .horizontal
        header.distribution = .equalSpacing
        let name = NSTextField(labelWithString: title)
        header.addArrangedSubview(name)
        header.addArrangedSubview(label)
        let slider = NSSlider(value: Double(value), minValue: Double(min), maxValue: Double(max), target: nil, action: nil)
        slider.isContinuous = true
        slider.widthAnchor.constraint(equalToConstant: 370).isActive = true
        let target = SliderTarget(changed)
        slider.target = target
        slider.action = #selector(SliderTarget.change(_:))
        objc_setAssociatedObject(slider, "targetObject", target, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        container.addArrangedSubview(header)
        container.addArrangedSubview(slider)
        return container
    }

    @objc private func toggleRipple(_ sender: NSButton) {
        SettingsStore.shared.clickRippleEnabled = sender.state == .on
        onChange()
    }

    @objc private func toggleLaunch(_ sender: NSButton) {
        SettingsStore.shared.launchAtLogin = sender.state == .on
        if SettingsStore.shared.launchAtLogin != (sender.state == .on) {
            sender.state = SettingsStore.shared.launchAtLogin ? .on : .off
        }
        onChange()
    }
}

private final class SliderTarget: NSObject {
    private let changed: (CGFloat) -> Void
    init(_ changed: @escaping (CGFloat) -> Void) { self.changed = changed }
    @objc func change(_ sender: NSSlider) { changed(CGFloat(sender.doubleValue)) }
}
