import Foundation
import Combine

enum KeyboardStatus {
    static let bundleHint = "com.five3apps.SettingsOverlay.keyboard"

    static let isEnabled = CurrentValueSubject<Bool, Never>(false)

    static func refresh() {
        let keyboards = UserDefaults.standard.array(forKey: "AppleKeyboards") as? [String] ?? []
        isEnabled.send(keyboards.contains { $0.contains(bundleHint) })
    }
}
