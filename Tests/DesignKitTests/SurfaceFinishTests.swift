import XCTest
import SwiftUI
@testable import DesignKit

/// The surface finish (`SurfaceFinish`). The no-op matters most: the standard
/// finish, light mode and every preset with its own ground must render as
/// before, in this app and in the sibling apps.
final class SurfaceFinishTests: XCTestCase {

    private func hex(_ color: Color) -> String {
        guard let c = ColorDerivation.rgbComponents(color) else { return "?" }
        return String(format: "#%02X%02X%02X", Int((c.r * 255).rounded()), Int((c.g * 255).rounded()), Int((c.b * 255).rounded()))
    }

    private func alpha(_ color: Color) -> Double {
        ColorDerivation.rgbComponents(color)?.a ?? -1
    }

    // MARK: - The no-op

    func testStandardChangesNoPresetInEitherScheme() {
        for preset in ThemePreset.allCases {
            for scheme in [ColorScheme.light, .dark] {
                let before = ThemeResolver.resolve(preset: preset, scheme: scheme)
                let after = ThemeResolver.resolve(preset: preset, scheme: scheme, finish: .standard)
                XCTAssertEqual(hex(after.colors.background), hex(before.colors.background), "\(preset) \(scheme)")
                XCTAssertEqual(hex(after.colors.surface), hex(before.colors.surface), "\(preset) \(scheme)")
                XCTAssertEqual(hex(after.colors.surfaceControl), hex(before.colors.surface), "\(preset) \(scheme)")
                XCTAssertEqual(hex(after.colors.surfaceFocus), hex(before.colors.surface), "\(preset) \(scheme)")
            }
        }
    }

    func testLightModeIsUntouchedByEveryFinish() {
        for finish in SurfaceFinish.allCases {
            let light = ThemeResolver.resolve(preset: .forest, scheme: .light, finish: finish)
            let standard = ThemeResolver.resolve(preset: .forest, scheme: .light)
            XCTAssertEqual(hex(light.colors.background), hex(standard.colors.background), "\(finish)")
            XCTAssertEqual(hex(light.colors.surface), hex(standard.colors.surface), "\(finish)")
        }
    }

    func testAPresetWithItsOwnGroundKeepsIt() {
        let dracula = ThemeResolver.resolve(preset: .dracula, scheme: .dark)
        let ruled = ThemeResolver.resolve(preset: .dracula, scheme: .dark, finish: .ruled)
        XCTAssertEqual(hex(ruled.colors.background), hex(dracula.colors.background))
        XCTAssertEqual(hex(ruled.colors.surface), hex(dracula.colors.surface))
    }

    // MARK: - Ruled

    func testRuledPutsForestOnTrueBlackWithNoBoxes() {
        let theme = ThemeResolver.resolve(preset: .forest, scheme: .dark, finish: .ruled)
        XCTAssertEqual(hex(theme.colors.background), "#000000")
        XCTAssertEqual(hex(theme.colors.surface), "#000000")
        XCTAssertEqual(alpha(theme.colors.border), 0, accuracy: 0.001, "a card that strokes the border loses its rim")
        XCTAssertEqual(theme.finish, .ruled)
    }

    func testRuledKeepsControlsAndTheActiveItemVisibleAndNeutral() {
        let theme = ThemeResolver.resolve(preset: .forest, scheme: .dark, finish: .ruled)
        XCTAssertEqual(hex(theme.colors.surfaceControl), "#171717")
        XCTAssertEqual(hex(theme.colors.surfaceFocus), "#1C1C1E", "grey, never the accent")
    }

    // MARK: - The user's choices win

    func testAUserSurfaceSurvivesTheFinish() {
        let navy = Color(hex: "#0B1220")
        let overrides = ThemeOverrides(colors: ThemeColorOverrides(surface: navy))
        let theme = ThemeResolver.resolve(preset: .forest, scheme: .dark, overrides: overrides, finish: .ruled)
        XCTAssertEqual(hex(theme.colors.surface), "#0B1220")
        XCTAssertEqual(hex(theme.colors.surfaceControl), "#0B1220")
        XCTAssertEqual(hex(theme.colors.background), "#000000")
    }

    func testAUserBackgroundThatIsNotNearBlackTurnsTheFinishOff() {
        let slate = Color(hex: "#1E293B")
        let overrides = ThemeOverrides(colors: ThemeColorOverrides(background: slate))
        let theme = ThemeResolver.resolve(preset: .forest, scheme: .dark, overrides: overrides, finish: .ruled)
        XCTAssertEqual(hex(theme.colors.background), "#1E293B")
        XCTAssertNotEqual(hex(theme.colors.surface), "#000000")
    }
}
