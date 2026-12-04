import UIKit

enum AppTheme: String {
    // MARK: Cases

    case light
    case dark

    // MARK: Appearance

    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .light: return .light
        case .dark: return .dark
        }
    }

    var opposite: AppTheme {
        self == .light ? .dark : .light
    }

    var title: String {
        switch self {
        case .light: return "Светлая тема"
        case .dark: return "Тёмная тема"
        }
    }

    var symbolName: String {
        switch self {
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }
}

enum AppThemePreferences {
    // MARK: Storage

    private static let storageKey = "selectedAppTheme"

    // MARK: Theme Access

    static var savedTheme: AppTheme? {
        guard let rawValue = UserDefaults.standard.string(forKey: storageKey) else { return nil }
        return AppTheme(rawValue: rawValue)
    }

    static func currentTheme(for interfaceStyle: UIUserInterfaceStyle) -> AppTheme {
        savedTheme ?? (interfaceStyle == .dark ? .dark : .light)
    }

    static func save(_ theme: AppTheme) {
        UserDefaults.standard.set(theme.rawValue, forKey: storageKey)
    }

    static func applySavedTheme(to window: UIWindow) {
        window.overrideUserInterfaceStyle = savedTheme?.interfaceStyle ?? .unspecified
    }
}
