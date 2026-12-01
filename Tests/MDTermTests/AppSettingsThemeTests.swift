import XCTest
@testable import MDTerm

@MainActor
final class AppSettingsThemeTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "AppSettingsThemeTests-\(UUID().uuidString)")!
    }

    func testDefaultThemeIsEmerald() {
        let s = AppSettings(defaults: makeDefaults())
        XCTAssertEqual(s.themeID, .emerald)
    }

    func testSettingThemeUpdatesCurrentPaletteAndPersists() {
        let d = makeDefaults()
        let s = AppSettings(defaults: d)
        s.themeID = .dracula
        XCTAssertEqual(MDTermTheme.current, MDTermThemeID.dracula.palette)
        XCTAssertEqual(d.string(forKey: "mdterm.settings.themeID"), "dracula")

        // Reloading from defaults restores the correct theme and updates current.
        let s2 = AppSettings(defaults: d)
        XCTAssertEqual(s2.themeID, .dracula)
        XCTAssertEqual(MDTermTheme.current, MDTermThemeID.dracula.palette)
    }

    func testInvalidStoredThemeFallsBackToEmerald() {
        let d = makeDefaults()
        d.set("not-a-theme", forKey: "mdterm.settings.themeID")
        let s = AppSettings(defaults: d)
        XCTAssertEqual(s.themeID, .emerald)
    }
}
