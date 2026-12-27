import SwiftUI
import XCTest
@testable import DesignKit

final class AdditionalPaletteTests: XCTestCase {
    func testOptInDoesNotExpandDefaultGallery() {
        let defaults = PresetCatalog.all.map(\.id)
        XCTAssertEqual(defaults.count, PresetCatalog.core.count + 29)
        let grouped = ThemeGalleryFamily.standard.flatMap(\.presets).map(\.id)
        XCTAssertEqual(grouped, PresetCatalog.all.groupedByCategory().flatMap { $0.1.map(\.id) })
        XCTAssertEqual(grouped.sorted(), defaults.sorted())
        XCTAssertEqual(PresetCatalog.additional.count, 28)
        XCTAssertTrue(Set(defaults).isDisjoint(with: PresetCatalog.additional.keys.map(\.id)))
    }

    func testSupplementalPresetsResolveAndRoundTripWithoutRegistration() throws {
        for preset in PresetCatalog.additional.keys {
            let entry = PresetCatalog.theme(for: preset)
            XCTAssertEqual(entry.id, preset.rawValue)
            let data = try ThemeBackupCodec.encodeJSON(.init(mode: .system, preset: preset, overrides: nil))
            XCTAssertEqual(try ThemeBackupCodec.decodeJSON(data).preset, preset)
            for mode in [ColorScheme.light, .dark] {
                let theme = Theme.resolve(preset: preset, scheme: mode, overrides: nil, finish: .ruled)
                XCTAssertEqual(theme.preset, preset)
                XCTAssertEqual(theme.colors.accentPrimary, entry.anchors(for: mode).accent)
                XCTAssertEqual(theme.colors.textSecondary, entry.anchors(for: mode).textSecondary)
            }
        }
    }
}
