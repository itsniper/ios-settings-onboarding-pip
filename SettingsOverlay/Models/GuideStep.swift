import Foundation

enum GuideStep: Int, CaseIterable, Identifiable {
    case keyboards
    case fullAccess
    case allowPopup
    case goBack

    var id: Int { rawValue }

    var icon: String {
        switch self {
        case .keyboards: "keyboard"
        case .fullAccess: "switch.2"
        case .allowPopup: "checkmark.square.fill"
        case .goBack: "chevron.backward"
        }
    }

    var emphasized: String {
        switch self {
        case .keyboards: "Keyboards"
        case .fullAccess: "Allow Full Access"
        case .allowPopup: "Allow"
        case .goBack: "Go back"
        }
    }

    var prefix: String {
        switch self {
        case .keyboards: "Click "
        case .fullAccess: "Turn on "
        case .allowPopup: "Tap "
        case .goBack: ""
        }
    }

    var suffix: String {
        switch self {
        case .keyboards: ""
        case .fullAccess: ""
        case .allowPopup: " on Popup"
        case .goBack: " to the Flow app"
        }
    }
}
