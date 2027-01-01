import SwiftUI

/// Custom app theme beyond system default dark/light.
@Observable
final class ThemeManager {

    var colorSchemePreference: ColorSchemePreference {
        didSet { save() }
    }
    var accentColorChoice: AccentColorChoice {
        didSet { save() }
    }

    enum ColorSchemePreference: String, CaseIterable, Codable {
        case system = "System"
        case light = "Light"
        case dark = "Dark"

        var colorScheme: ColorScheme? {
            switch self {
            case .system: nil
            case .light: .light
            case .dark: .dark
            }
        }
    }

    enum AccentColorChoice: String, CaseIterable, Codable {
        case blue = "Blue"
        case green = "Green"
        case orange = "Orange"
        case purple = "Purple"
        case red = "Red"
        case teal = "Teal"
        case indigo = "Indigo"

        var color: Color {
            switch self {
            case .blue: .blue
            case .green: .green
            case .orange: .orange
            case .purple: .purple
            case .red: .red
            case .teal: .teal
            case .indigo: .indigo
            }
        }
    }

    init() {
        let schemeRaw = UserDefaults.standard.string(forKey: "themeColorScheme") ?? "System"
        let accentRaw = UserDefaults.standard.string(forKey: "themeAccentColor") ?? "Blue"
        self.colorSchemePreference = ColorSchemePreference(rawValue: schemeRaw) ?? .system
        self.accentColorChoice = AccentColorChoice(rawValue: accentRaw) ?? .blue
    }

    private func save() {
        UserDefaults.standard.set(colorSchemePreference.rawValue, forKey: "themeColorScheme")
        UserDefaults.standard.set(accentColorChoice.rawValue, forKey: "themeAccentColor")
    }
}
