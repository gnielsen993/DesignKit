import DesignKit
import SwiftUI

extension LabChoice {
    struct Collection {
        let title: String
        let choices: [LabChoice]
    }

    static let collections = [
        Collection(title: "Winter", choices: [
            tonal("Frost Fern", .frostlime, .mintChip, .forest, strength: 0.14),
            tonal("Ice Lantern", .nord, .poolside, .navy, strength: 0.21),
            tonal("Alpenglow", .roseDawn, .barbie, .maroon, strength: 0.20)
        ]),
        Collection(title: "Holiday", choices: [
            tonal("Pine Flannel", .forestNight, .mintChip, .mintChip, strength: 0.32, pattern: .plaid),
            tonal("Holly Stitch", .oxblood, .maroon, .maroon, strength: 0.32, pattern: .knit),
            tonal("Gilt Ribbon", .cream, .lemonade, .walnut, strength: 0.18, pattern: .ribbon)
        ]),
        Collection(title: "Color studies", choices: [
            tonal("Salt Marsh", .arctic, .mintChip, .forest, strength: 0.42),
            tonal("Damson Ink", .ghostOrchid, .barbie, .barbie, strength: 0.44),
            tonal("Bellflower", .lavender, .vaporwave, .lavender, strength: 0.34),
            tonal("Canyon Clay", .sand, .coral, .walnut, strength: 0.34),
            tonal("Harbor Rain", .midnight, .poolside, .poolside, strength: 0.40),
            tonal("Orchid Smoke", .vaporwave, .barbie, .ghostOrchid, strength: 0.20)
        ]),
        Collection(title: "Current", choices: [.arctic, .lemonade, .lavender].map {
            LabChoice(base: $0, name: $0.displayName)
        }),
        Collection(title: "Refined", choices: [
            tonal("Snowmelt", .arctic, .poolside, .poolside, strength: 0.25),
            tonal("Honeycomb", .cream, .lemonade, .walnut, strength: 0.55),
            tonal("Lilac Rain", .lavender, .lavender, .lavender, strength: 0.22)
        ]),
        Collection(title: "First collection", choices: studies)
    ]

    /// Give the ground, card, ink and accent a common pigment in both appearances.
    private static func tonal(_ name: String, _ base: ThemePreset, _ pigment: ThemePreset,
                              _ ink: ThemePreset, strength: CGFloat, pattern: Pattern = .solid) -> LabChoice {
        func anchors(_ preset: ThemePreset, _ mode: ColorScheme) -> PresetAnchors {
            PresetCatalog.theme(for: preset).anchors(for: mode)
        }
        func colors(_ mode: ColorScheme) -> ThemeColorOverrides {
            let light = mode == .light
            let paper = anchors(base, mode)
            let dye = anchors(pigment, mode)
            let pen = anchors(ink, mode)
            let pigmentDay = anchors(pigment, .light)
            let color = pigment == .lemonade ? pigmentDay.background : pigmentDay.accent
            let nightStrength = pigment == .lemonade ? 0.07 : strength * 0.65
            let saturation = light ? strength : nightStrength
            let ground = blend(paper.background, color, saturation)
            let card = blend(paper.surface, light ? ground : dye.accent, light ? 0.36 : 0.12)
            return ThemeColorOverrides(background: ground, surface: card,
                                       textPrimary: blend(paper.textPrimary, pen.textPrimary, 0.38),
                                       accentPrimary: blend(pen.accent, light ? paper.textPrimary : dye.accent, light ? 0.36 : 0.28))
        }
        return LabChoice(base: base, name: name, pattern: pattern, light: colors(.light), dark: colors(.dark))
    }
}
