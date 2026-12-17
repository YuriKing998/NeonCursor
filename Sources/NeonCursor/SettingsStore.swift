import Foundation
import ServiceManagement

final class SettingsStore {
    static let shared = SettingsStore()
    private let defaults = UserDefaults.standard
    private init() {}

    var enabled: Bool { get { defaults.object(forKey: "effectEnabled") as? Bool ?? true } set { defaults.set(newValue, forKey: "effectEnabled") } }
    var diameter: CGFloat { get { CGFloat(defaults.object(forKey: "ringDiameter") as? Double ?? 54) } set { defaults.set(Double(newValue), forKey: "ringDiameter") } }
    var trailDuration: Double { get { defaults.object(forKey: "trailDuration") as? Double ?? 0.75 } set { defaults.set(newValue, forKey: "trailDuration") } }
    var trailStrength: CGFloat { get { CGFloat(defaults.object(forKey: "trailStrength") as? Double ?? 0.72) } set { defaults.set(Double(newValue), forKey: "trailStrength") } }
    var trailWidth: CGFloat { get { CGFloat(defaults.object(forKey: "trailWidth") as? Double ?? 8.0) } set { defaults.set(Double(newValue), forKey: "trailWidth") } }
    var clickRippleEnabled: Bool { get { defaults.object(forKey: "clickRippleEnabled") as? Bool ?? true } set { defaults.set(newValue, forKey: "clickRippleEnabled") } }

    var launchAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do {
                if newValue { try SMAppService.mainApp.register() }
                else { try SMAppService.mainApp.unregister() }
            } catch {
                NSLog("NeonCursor login item error: %@", error.localizedDescription)
            }
        }
    }
}
