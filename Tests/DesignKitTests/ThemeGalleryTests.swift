import SwiftUI
import XCTest
@testable import DesignKit

final class ThemeGalleryTests: XCTestCase {
    func testApplyPreservesSystemUntilTheOtherSideIsChosen() {
        XCTAssertEqual(ThemeMode.system.applying(.light, current: .light), .system)
        XCTAssertEqual(ThemeMode.system.applying(.dark, current: .light), .dark)
        XCTAssertEqual(ThemeMode.dark.applying(.light, current: .dark), .light)
    }

    func testSnapKeepsTiesAndRequiresMeaningfulTravelForFlicks() {
        func light(_ share: Double, _ velocity: Double, _ travel: Double, _ startedLight: Bool = false) -> Bool {
            ThemeSnapRule.selectsLight(share: share, velocity: velocity, travel: travel, startedLight: startedLight)
        }
        XCTAssertTrue(light(0.6, 0, 40))
        XCTAssertFalse(light(0.5, 0, 50))
        XCTAssertTrue(light(0.5, 0, -50, true))
        XCTAssertFalse(light(0.1, 900, 5))
        XCTAssertTrue(light(0.2, 900, 20))
        XCTAssertFalse(light(0.8, -900, -20, true))
    }

    func testTuningOneSideLeavesOtherSideAndOriginalAlone() {
        let source = DKThemeChoice(base: .forest)
        let result = PaletteIntensity.tune(source, mode: .light, finish: .ruled, amount: -1)
        let accent = result.resolve(.light, .ruled).colors.accentPrimary.resolve(in: EnvironmentValues())
        XCTAssertEqual(accent.red, accent.blue, accuracy: 0.001)
        XCTAssertEqual(source.resolve(.dark, .ruled).colors.accentPrimary,
                       result.resolve(.dark, .ruled).colors.accentPrimary)
        XCTAssertNil(source.overrides)
        XCTAssertNil(PaletteIntensity.tune(source, mode: .light, finish: .ruled, amount: 0).overrides)
    }

    func testLegacyAndEmptyBackups() throws {
        let json = ##"{"schemaVersion":1,"mode":"system","preset":"navy","overrides":{"colors":{"accentPrimary":"#123456"}}}"##
        let old = try ThemeBackupCodec.decodeJSON(Data(json.utf8))
        XCTAssertNil(old.overrides?.darkColors)
        let night = Theme.resolve(preset: old.preset, scheme: .dark, overrides: old.overrides)
        XCTAssertEqual(night.colors.accentPrimary, old.overrides?.colors?.accentPrimary)
        XCTAssertNil(try ThemeBackupCodec.payload(from: ThemeOverrides()))
    }

    @MainActor
    func testNamedCopyAndIndependentColorsSurviveRelaunch() async throws {
        let key = "ThemeGalleryTests-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: key))
        defer { defaults.removePersistentDomain(forName: key) }
        let storage = UserDefaultsThemeStorage(defaults: defaults)
        let manager = ThemeManager(storage: storage)
        let preset = PresetCatalog.theme(for: .navy)
        manager.preset = .forest
        manager.overrides = ThemeOverrides(colors: .init(accentPrimary: preset.light.accent),
                                           darkColors: .init(accentPrimary: preset.dark.accent))
        let copy = try XCTUnwrap(manager.saveCurrentAsCustom(name: "Sea"))
        let reloaded = ThemeManager(storage: storage)
        XCTAssertEqual(reloaded.activeCustomThemeID, copy.id)
        XCTAssertEqual(reloaded.customThemes.first?.name, "Sea")
        XCTAssertNotEqual(reloaded.theme(using: .light).colors.accentPrimary,
                          reloaded.theme(using: .dark).colors.accentPrimary)
        reloaded.resetOverrides()
        XCTAssertNil(ThemeManager(storage: storage).activeCustomThemeID)
    }
}
