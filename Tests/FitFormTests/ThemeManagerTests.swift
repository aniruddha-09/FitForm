import Testing
@testable import FitForm

@Suite("Theme Manager")
struct ThemeManagerTests {

    @Test("Default theme is system with blue accent")
    func defaults() {
        let manager = ThemeManager()
        #expect(manager.colorSchemePreference == .system)
        #expect(manager.accentColorChoice == .blue)
    }

    @Test("System color scheme returns nil")
    func systemReturnsNil() {
        let pref = ThemeManager.ColorSchemePreference.system
        #expect(pref.colorScheme == nil)
    }

    @Test("All accent colors have distinct raw values")
    func uniqueAccentColors() {
        let rawValues = ThemeManager.AccentColorChoice.allCases.map(\.rawValue)
        #expect(Set(rawValues).count == rawValues.count)
    }

    @Test("Color scheme preferences all have names")
    func schemeNames() {
        for pref in ThemeManager.ColorSchemePreference.allCases {
            #expect(!pref.rawValue.isEmpty)
        }
    }
}
