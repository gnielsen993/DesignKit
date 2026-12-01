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

    func testRuledInLightKeepsThePresetGroundAndDropsTheCards() {
        let standard = ThemeResolver.resolve(preset: .forest, scheme: .light)
        let ruled = ThemeResolver.resolve(preset: .forest, scheme: .light, finish: .ruled)
        XCTAssertEqual(hex(ruled.colors.background), hex(standard.colors.background))
        XCTAssertEqual(hex(ruled.colors.surface), hex(standard.colors.background), "no card fill")
        XCTAssertEqual(hex(ruled.colors.surfaceControl), hex(standard.colors.surface), "the card colour moves to controls")
        XCTAssertEqual(hex(ruled.colors.surfaceFocus), hex(standard.colors.surface), "a card keeps the preset's card colour")
    }

    func testAPresetWithItsOwnGroundKeepsItsColourButGoesFlat() {
        let dracula = ThemeResolver.resolve(preset: .dracula, scheme: .dark)
        let ruled = ThemeResolver.resolve(preset: .dracula, scheme: .dark, finish: .ruled)
        XCTAssertEqual(hex(ruled.colors.background), hex(dracula.colors.background))
        XCTAssertEqual(hex(ruled.colors.surface), hex(dracula.colors.background), "flat on its own ground")
        XCTAssertEqual(hex(ruled.colors.surfaceControl), hex(dracula.colors.surface))
    }

    // MARK: - Ruled

    func testRuledPutsForestDarkOnTrueBlackWithNoBoxes() {
        let theme = ThemeResolver.resolve(preset: .forest, scheme: .dark, finish: .ruled)
        XCTAssertEqual(hex(theme.colors.background), "#000000")
        XCTAssertEqual(hex(theme.colors.surface), "#000000")
        XCTAssertEqual(hex(theme.colors.surfaceFocus), "#131313", "the preset's own card colour, not a chosen grey")
        XCTAssertNotEqual(hex(theme.controlFill(inCard: true)), "#000000", "a field inside the card is never a black hole")
        XCTAssertNotEqual(hex(theme.controlFill(inCard: true)), "#131313", "and it still reads as a field")
        XCTAssertEqual(hex(theme.controlFill(inCard: false)), "#131313", "a chip on the ground takes the card tone")
        XCTAssertEqual(alpha(theme.colors.border), 0, accuracy: 0.001, "a card that strokes the border loses its rim")
        XCTAssertEqual(theme.finish, .ruled)
    }

    func testRuledGivesControlsThePresetCardColour() {
        let standard = ThemeResolver.resolve(preset: .forest, scheme: .dark)
        let ruled = ThemeResolver.resolve(preset: .forest, scheme: .dark, finish: .ruled)
        XCTAssertEqual(hex(ruled.colors.surfaceControl), hex(standard.colors.surface))
    }

    func testAWellIsAStepOfTheCardNotTheGround() {
        let barbie = ThemeResolver.resolve(preset: .barbie, scheme: .light, finish: .ruled)
        XCTAssertTrue(SurfaceFinish.isLoud(barbie.colors.background), "Barbie's ground is its loud pink")
        XCTAssertNotEqual(hex(barbie.controlFill(inCard: true)), hex(barbie.colors.background))
        let forest = ThemeResolver.resolve(preset: .forest, scheme: .dark, finish: .ruled)
        XCTAssertFalse(SurfaceFinish.isLoud(forest.colors.background))
        XCTAssertNotEqual(hex(forest.controlFill(inCard: true)), hex(forest.colors.background))
    }

    // MARK: - The user's choices win

    func testAUserCardColourBecomesTheControlColour() {
        let navy = Color(hex: "#0B1220")
        let overrides = ThemeOverrides(colors: ThemeColorOverrides(surface: navy))
        let theme = ThemeResolver.resolve(preset: .forest, scheme: .dark, overrides: overrides, finish: .ruled)
        XCTAssertEqual(hex(theme.colors.surfaceControl), "#0B1220")
        XCTAssertEqual(hex(theme.colors.surfaceFocus), "#0B1220", "the user's card colour is the card")
        XCTAssertEqual(hex(theme.colors.background), "#000000")
    }

    func testAUserBackgroundIsTheGroundEvenWhenNearBlackWouldDeepen() {
        let slate = Color(hex: "#1E293B")
        let overrides = ThemeOverrides(colors: ThemeColorOverrides(background: slate))
        let theme = ThemeResolver.resolve(preset: .forest, scheme: .dark, overrides: overrides, finish: .ruled)
        XCTAssertEqual(hex(theme.colors.background), "#1E293B")
        XCTAssertEqual(hex(theme.colors.surface), "#1E293B")
    }
}
