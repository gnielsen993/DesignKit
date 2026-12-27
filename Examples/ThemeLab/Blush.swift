import DesignKit
import SwiftUI

extension LabChoice {
    static let blushReview: [Collection] = {
        let sakura = PresetCatalog.theme(for: .sakura)
        let coral = PresetCatalog.theme(for: .coral)
        let barbie = PresetCatalog.theme(for: .barbie)
        let dawn = PresetCatalog.theme(for: .roseDawn)
        let berry = PresetCatalog.theme(for: .maroon)
        let lilac = PresetCatalog.theme(for: .lavender)
        let peach = PresetCatalog.theme(for: .lemonade)

        // Keep Rose Gold's copper tones intact. Sakura moves toward a cooler pink.
        let petals = LabChoice(base: .sakura, name: "Sakura Mist", light: ThemeColorOverrides(
            background: blend(sakura.light.background, barbie.light.background, 0.21),
            surface: sakura.light.background,
            textSecondary: blend(sakura.light.textPrimary, sakura.light.background, 0.23),
            accentPrimary: blend(sakura.light.accent, barbie.light.accent, 0.34)
        ), dark: ThemeColorOverrides(
            background: blend(sakura.dark.background, lilac.light.accent, 0.15),
            surface: blend(sakura.dark.surface, lilac.light.accent, 0.19)
        ))

        let reef = LabChoice(base: .coral, name: "Coral Reef", light: ThemeColorOverrides(
            background: blend(coral.light.background, coral.light.accent, 0.19),
            textSecondary: blend(coral.light.textPrimary, coral.light.background, 0.22),
            accentPrimary: blend(coral.light.accent, berry.light.accent, 0.52)
        ), dark: ThemeColorOverrides(
            background: blend(coral.dark.background, berry.light.accent, 0.18),
            surface: blend(coral.dark.surface, berry.light.accent, 0.22),
            accentPrimary: blend(coral.dark.accent, coral.light.accent, 0.48)
        ))

        // Carry the apricot from the day ground into the night chart and check.
        var apricot = apricotHaze
        apricot.name = "Apricot Silk"
        apricot.light.textSecondary = blend(barbie.light.textPrimary, coral.light.accent, 0.22)
        apricot.dark = ThemeColorOverrides(
            background: blend(coral.dark.background, coral.light.accent, 0.20),
            surface: blend(coral.dark.surface, coral.light.accent, 0.25),
            textPrimary: blend(coral.dark.textPrimary, peach.dark.textPrimary, 0.35),
            accentPrimary: blend(coral.dark.accent, peach.light.background, 0.40)
        )

        var alpine = alpenglow
        alpine.name = "Alpine Rose"
        alpine.light.textSecondary = blend(lilac.light.textPrimary, dawn.light.background, 0.21)
        let twilight = LabChoice(base: .roseDawn, name: "Rose Dawn Ink", light: ThemeColorOverrides(
            textSecondary: blend(dawn.light.textPrimary, dawn.light.background, 0.12)
        ))
        return [
            Collection(title: "Blush", choices: [
                LabChoice(base: .roseGold), petals, alpine,
                bright(.barbie), reef, apricot
            ]),
            Collection(title: "Alternatives", choices: [LabChoice(base: .bubblegum), twilight]),
            Collection(title: "Originals", choices: [
                LabChoice(base: .sakura), alpenglow, LabChoice(base: .roseDawn),
                LabChoice(base: .coral), apricotHaze
            ])
        ]
    }()
}
