import SwiftUI
import XCTest
@testable import DesignKit

final class FixedThemeTests: XCTestCase {
    private func copy(_ mode: ColorScheme) -> DKThemeChoice {
        var draft = DKThemeChoice(.navy)
        let ink = Color(.sRGB, white: 1, opacity: 1)
        let ground = Color(.sRGB, white: 0, opacity: 1)
        draft.replace(.init(background: ground, surface: ground, textPrimary: ink), for: mode)
        var fixed = draft.fixedCopy(for: mode, finish: .ruled)
        fixed.customID = UUID()
        fixed.name = "Ink"
        return fixed
    }

    func testBlackAndWhiteSurviveBackupAndOppositeScheme() throws {
        for mode in [ColorScheme.light, .dark] {
            let choice = copy(mode)
            let data = try ThemeBackupCodec.encodeJSON(.init(mode: .system, preset: .navy, overrides: choice.overrides))
            let restored = try ThemeBackupCodec.decodeJSON(data)
            XCTAssertEqual(restored.overrides?.fixedScheme, mode)
            XCTAssertNil(restored.overrides?.darkColors)
            for scheme in [ColorScheme.light, .dark] {
                let colors = Theme.resolve(preset: restored.preset, scheme: scheme,
                                           overrides: restored.overrides, finish: .ruled).colors
                XCTAssertEqual(colors.background.resolve(in: EnvironmentValues()).red, 0, accuracy: 0.001)
                XCTAssertEqual(colors.textPrimary.resolve(in: EnvironmentValues()).red, 1, accuracy: 0.001)
                XCTAssertEqual(colors.surfaceFocus.resolve(in: EnvironmentValues()).red, 0, accuracy: 0.001)
            }
        }
    }

    func testUnmodifiedCopyUsesOnlyTheChosenPalette() {
        let original = DKThemeChoice(.navy)
        let fixed = original.fixedCopy(for: .dark, finish: .ruled)
        let night = original.resolve(.dark, .ruled).colors
        let day = fixed.resolve(.light, .ruled).colors
        XCTAssertEqual(day.background, night.background)
        XCTAssertEqual(day.textPrimary, night.textPrimary)
        XCTAssertEqual(day.accentPrimary, night.accentPrimary)
        XCTAssertEqual(day.surfaceFocus, night.surfaceFocus)
        XCTAssertNil(original.overrides)
    }

    @MainActor
    func testEditRelaunchAndDeleteWithIdenticalCopies() async throws {
        let key = "FixedTheme-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: key))
        defer { defaults.removePersistentDomain(forName: key) }
        let storage = UserDefaultsThemeStorage(defaults: defaults)
        let manager = ThemeManager(storage: storage)
        manager.mode = .light
        var first = copy(.dark)
        let second = copy(.dark)
        manager.saveAndApply(first)
        manager.saveAndApply(second)
        first.name = "Edited"
        manager.saveAndApply(first)
        let fresh = ThemeManager(storage: storage)
        XCTAssertEqual(fresh.customThemes.map(\.name), ["Edited", "Ink"])
        XCTAssertEqual(fresh.activeCustomThemeID, first.customID)
        XCTAssertEqual(fresh.resolvedScheme(using: .light), .dark)
        fresh.deleteCustomTheme(id: try XCTUnwrap(second.customID))
        XCTAssertEqual(fresh.activeCustomThemeID, first.customID)
        XCTAssertTrue(fresh.hasCustomOverrides)
        fresh.deleteCustomTheme(id: try XCTUnwrap(first.customID))
        XCTAssertFalse(fresh.hasCustomOverrides)
        XCTAssertNil(fresh.activeCustomThemeID)
        let reopened = ThemeManager(storage: storage)
        XCTAssertTrue(reopened.customThemes.isEmpty)
        XCTAssertNil(reopened.overrides)
        XCTAssertEqual(reopened.preset, .navy)
        XCTAssertEqual(reopened.resolvedScheme(using: .dark), .light)
    }
}
