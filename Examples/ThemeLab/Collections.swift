import DesignKit
import SwiftUI

extension LabChoice {
    struct Collection {
        let title: String
        let choices: [LabChoice]
    }

    static func shortlist(includeClassic: Bool) -> [Collection] {
        let classics: [ThemePreset] = (includeClassic ? [.classicMuted] : []) + [.forest, .navy, .maroon, .walnut, .stone]
        return [
            Collection(title: "Soft", choices: [snowmelt, LabChoice(base: .sakura), LabChoice(base: .matcha)]),
            Collection(title: "Bright", choices: [lemonade, bright(.poolside), bright(.barbie)]),
            Collection(title: "Dusk", choices: [irisHour, orchidSmoke, starOrchard]),
            Collection(title: "Holiday", choices: [evergreen, giltRibbon]),
            Collection(title: "Classic", choices: classics.map { LabChoice(base: $0) })
        ]
    }

    static func bright(_ preset: ThemePreset) -> LabChoice {
        let day = PresetCatalog.theme(for: preset).light
        let secondary = blend(day.textPrimary, day.background, 0.14)
        return LabChoice(base: preset, light: ThemeColorOverrides(textSecondary: secondary))
    }

    // Use the narrow cranberry marks from Stack's evergreen study for the chart and check.
    static var evergreen: LabChoice {
        var choice = pine
        choice.name = "Evergreen"
        let berry = PresetCatalog.theme(for: .maroon)
        choice.light.accentPrimary = berry.light.accent
        choice.dark.accentPrimary = blend(berry.dark.accent, berry.light.accent, 0.34)
        choice.light.textPrimary = PresetCatalog.theme(for: .midnight).dark.background
        return choice
    }

    // Borrow Frostlime’s light ground while keeping Sage’s muted character at night.
    private static var coolSage: LabChoice {
        let frost = PresetCatalog.theme(for: .frostlime).light
        let sage = PresetCatalog.theme(for: .sage).light
        let light = ThemeColorOverrides(background: frost.background, surface: frost.surface,
                                        accentPrimary: blend(sage.accent, frost.accent, 0.45))
        return LabChoice(base: .sage, name: "Cool Sage", light: light)
    }

    static let dune: LabChoice = {
        let sand = PresetCatalog.theme(for: .sand)
        let berry = PresetCatalog.theme(for: .maroon)

        return LabChoice(base: .sand, name: "Dune", light: ThemeColorOverrides(
            background: blend(sand.light.background, sand.light.accent, 0.16),
            textSecondary: blend(sand.light.textPrimary, sand.light.background, 0.21),
            accentPrimary: blend(sand.light.accent, berry.light.accent, 0.32)
        ), dark: ThemeColorOverrides(
            background: blend(sand.dark.background, sand.light.accent, 0.16),
            surface: blend(sand.dark.surface, sand.light.accent, 0.22),
            accentPrimary: blend(sand.dark.accent, berry.dark.accent, 0.34)
        ))
    }()

    static let quietReview: [Collection] = {
        let paper = PresetCatalog.theme(for: .paper)
        let charcoal = PresetCatalog.theme(for: .charcoal)
        let serika = PresetCatalog.theme(for: .serika)
        let nord = PresetCatalog.theme(for: .nord)
        // An explicit soft graphite ground keeps the ruled finish from collapsing it to black.
        let graphite = LabChoice(base: .charcoal, name: "Graphite", light: ThemeColorOverrides(
            background: blend(charcoal.light.background, nord.light.accent, 0.13),
            surface: charcoal.light.background
        ), dark: ThemeColorOverrides(
            background: blend(charcoal.dark.background, nord.dark.background, 0.58),
            surface: blend(charcoal.dark.surface, nord.dark.surface, 0.64),
            textPrimary: charcoal.dark.accent,
            accentPrimary: blend(charcoal.dark.accent, nord.dark.accent, 0.24)
        ))
        let gold = LabChoice(base: .serika, name: "Serika Gold", light: ThemeColorOverrides(
            textSecondary: blend(serika.light.textPrimary, serika.light.background, 0.24),
            accentPrimary: blend(serika.light.accent, paper.light.textPrimary, 0.40)
        ), dark: ThemeColorOverrides(
            textSecondary: blend(serika.dark.textPrimary, serika.dark.background, 0.22)
        ))
        return [
            Collection(title: "Quiet", choices: [LabChoice(base: .paper), graphite, nordInk,
                                                 LabChoice(base: .cream), gold]),
            Collection(title: "Originals", choices: [.charcoal, .nord, .serika, .sand].map { LabChoice(base: $0) })
        ]
    }()

    // Keep the original Salt Marsh alongside the marine blue treatment for comparison.
    static let greenReview: [Collection] = {
        var meadow = meadowLight
        let lemon = PresetCatalog.theme(for: .lemonade).light
        meadow.light.textSecondary = blend(lemon.textPrimary, lemon.background, 0.17)
        return [
            Collection(title: "Everyday greens", choices: [
                meadow, LabChoice(base: .matcha), coolSage,
                bright(.mintChip), fern, saltMarshBlue
            ]),
            Collection(title: "Holiday", choices: [evergreen]),
            Collection(title: "Alternatives", choices: [
                LabChoice(base: .frostlime), LabChoice(base: .forestNight), pine, marsh
            ])
        ]
    }()

    private static let lilacRain = tonal("Lilac Rain", .lavender, .lavender, .lavender, strength: 0.22)
    // Keep the pale yellow day palette. The tonal recipe uses the same night
    // strength for all yellow studies, which made this identical to Gilt Ribbon.
    private static let honeycomb: LabChoice = {
        var choice = tonal("Honeycomb", .cream, .lemonade, .walnut, strength: 0.55)
        let yellow = PresetCatalog.theme(for: .lemonade)
        let amber = PresetCatalog.theme(for: .walnut).light.accent
        choice.dark = ThemeColorOverrides(
            background: blend(yellow.dark.background, amber, 0.30),
            surface: blend(yellow.dark.surface, amber, 0.40),
            textPrimary: yellow.dark.textPrimary,
            textSecondary: blend(yellow.dark.textPrimary, amber, 0.16),
            accentPrimary: yellow.light.background
        )
        return choice
    }()

    // Leave Voltage and the light Lemonade palette intact. Compare the dark treatments.
    static let goldReview: [Collection] = {
        let lemon = PresetCatalog.theme(for: .lemonade)
        let lilac = PresetCatalog.theme(for: .lavender).dark
        let ink = PresetCatalog.theme(for: .cream).dark
        let orange = PresetCatalog.theme(for: .gruvbox).light
        let zest = LabChoice(base: .lemonade, name: "Lemon Zest", dark: ThemeColorOverrides(
            textPrimary: lemon.light.background, accentPrimary: lilac.accent
        ))
        let drop = LabChoice(base: .lemonade, name: "Lemon Drop", dark: ThemeColorOverrides(
            background: blend(ink.background, lemon.dark.background, 0.30),
            surface: blend(lemon.dark.background, lemon.light.background, 0.10),
            textPrimary: blend(lemon.light.background, lemon.dark.textPrimary, 0.45),
            accentPrimary: blend(lilac.accent, lemon.light.accent, 0.18)
        ))
        let gruvbox = LabChoice(base: .gruvbox, name: "Gruvbox Ink", light: ThemeColorOverrides(
            textSecondary: blend(orange.textPrimary, orange.background, 0.20)
        ))
        return [
            Collection(title: "Gold and violet", choices: [
                LabChoice(base: .voltage), drop, lilacRain, honeycomb, giltRibbon, gruvbox
            ]),
            Collection(title: "Lemonade alternatives", choices: [zest, LabChoice(base: .lemonade), lemonade]),
            Collection(title: "Neighbors", choices: [LabChoice(base: .lavender), LabChoice(base: .gruvbox)])
        ]
    }()

    static let collections = [
        Collection(title: "Palette pairs", choices: [
            snowmelt, lemonade, irisHour, starOrchard,
            lilacRain, honeycomb
        ]),
        Collection(title: "Winter", choices: [
            fern,
            iceLantern,
            alpenglow
        ]),
        Collection(title: "Holiday", choices: [
            pine,
            hollyStitch,
            giltRibbon
        ]),
        Collection(title: "Color studies", choices: [
            marsh,
            damson,
            bellflower,
            canyonClay,
            harborRain,
            orchidSmoke
        ]),
        Collection(title: "First collection", choices: studies)
    ]

    private static let giltRibbon = tonal("Gilt Ribbon", .cream, .lemonade, .walnut, strength: 0.18)

    private static let canyonClay = tonal("Canyon Clay", .sand, .coral, .walnut, strength: 0.34)
    private static let hollyStitch = tonal("Holly Stitch", .oxblood, .maroon, .maroon, strength: 0.32)
    private static let iceLantern = tonal("Ice Lantern", .nord, .poolside, .navy, strength: 0.21)
    private static let harborRain = tonal("Harbor Rain", .midnight, .poolside, .poolside, strength: 0.40)
    private static let damson = tonal("Damson Ink", .ghostOrchid, .barbie, .barbie, strength: 0.44)
    private static let bellflower = tonal("Bellflower", .lavender, .vaporwave, .lavender, strength: 0.34)
    private static let orchidSmoke = tonal("Orchid Smoke", .vaporwave, .barbie, .ghostOrchid, strength: 0.20)

    static let alpenglow = tonal("Alpenglow", .roseDawn, .barbie, .maroon, strength: 0.20)
    private static let fern = tonal("Frost Fern", .frostlime, .mintChip, .forest, strength: 0.14)
    private static let marsh = tonal("Salt Marsh", .arctic, .mintChip, .forest, strength: 0.42)
    private static let pine = tonal("Pine Flannel", .forestNight, .mintChip, .mintChip, strength: 0.32)

    // Keep the catalog unchanged. The Bright group still shows the original Lemonade.
    private static var lemonade: LabChoice {
        let lemon = PresetCatalog.theme(for: .lemonade).anchors(for: .light)
        let plum = PresetCatalog.theme(for: .vaporwave).anchors(for: .dark)
        return LabChoice(base: .lemonade, name: "Lemonade trial",
                         dark: ThemeColorOverrides(background: blend(plum.background, lemon.accent, 0.32),
                                                   surface: blend(plum.surface, lemon.accent, 0.45),
                                                   accentPrimary: lemon.background))
    }

    private static var snowmelt: LabChoice {
        var ice = tonal("Snowmelt", .arctic, .poolside, .poolside, strength: 0.25)
        let arctic = PresetCatalog.theme(for: .arctic)
        let pool = PresetCatalog.theme(for: .poolside)
        ice.light.textPrimary = arctic.dark.background
        ice.light.accentPrimary = blend(arctic.light.accent, pool.light.accent, 0.36)
        ice.dark.accentPrimary = arctic.dark.accent
        return ice
    }

    private static var irisHour: LabChoice {
        var iris = study("Iris Hour", .poolside, .barbie, .lemonade)
        iris.light.background = blend(PresetCatalog.theme(for: .poolside).light.background,
                                      PresetCatalog.theme(for: .lavender).dark.accent, 0.60)
        iris.light.textPrimary = PresetCatalog.theme(for: .midnight).dark.background
        let violet = PresetCatalog.theme(for: .lavender).dark
        let blue = PresetCatalog.theme(for: .navy).light
        iris.dark.background = blend(violet.background, blue.accent, 0.24)
        iris.dark.surface = blend(violet.surface, blue.accent, 0.33)
        iris.dark.accentPrimary = violet.accent
        return iris
    }

    private static var starOrchard: LabChoice {
        var stars = study("Star Orchard", .vaporwave, .poolside, .walnut, .sky)
        let ocean = PresetCatalog.theme(for: .poolside).dark
        let gold = PresetCatalog.theme(for: .lemonade).light.background
        stars.light.accentPrimary = blend(PresetCatalog.theme(for: .walnut).light.accent,
                                         ocean.background, 0.36)
        stars.dark.background = blend(ocean.background, PresetCatalog.theme(for: .mintChip).dark.background, 0.38)
        stars.dark.surface = ocean.surface
        stars.dark.accentPrimary = gold
        return stars
    }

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

extension LabChoice {
    static let orchidReview: [Collection] = {
        let violet = PresetCatalog.theme(for: .vaporwave)
        let lavender = PresetCatalog.theme(for: .lavender)
        let pink = PresetCatalog.theme(for: .bubblegum)
        let plum = PresetCatalog.theme(for: .ghostOrchid)

        // Keep Vaporwave’s night pink on a cooler ground in both appearances.
        let neon = LabChoice(base: .vaporwave, name: "Neon Dusk", light: ThemeColorOverrides(
            background: blend(violet.light.background, lavender.light.accent, 0.36),
            surface: blend(violet.light.surface, lavender.light.accent, 0.14),
            textSecondary: blend(violet.light.textPrimary, violet.light.background, 0.18),
            accentPrimary: blend(pink.light.accent, pink.light.textPrimary, 0.44)
        ), dark: ThemeColorOverrides(
            background: blend(violet.dark.background, lavender.light.accent, 0.24),
            surface: blend(violet.dark.surface, lavender.light.accent, 0.32)
        ))
        var wine = damson
        wine.light.textSecondary = blend(plum.light.textPrimary, pink.light.accent, 0.15)
        var bell = bellflower
        bell.light.textSecondary = blend(lavender.light.textPrimary, violet.light.background, 0.19)
        let pearl = study("Pearl Veil", .lavender, .sakura, .barbie)
        return [
            Collection(title: "Orchids", choices: [LabChoice(base: .ghostOrchid), orchidSmoke, wine, neon]),
            Collection(title: "Already in Gold and violet", choices: [lilacRain]),
            Collection(title: "Alternatives", choices: [bell, pearl, LabChoice(base: .vaporwave)])
        ]
    }()
}

extension LabChoice {
    private static var nordInk: LabChoice {
        let nord = PresetCatalog.theme(for: .nord)
        return LabChoice(base: .nord, name: "Nord Ink", light: ThemeColorOverrides(
            textSecondary: blend(nord.light.textPrimary, nord.light.background, 0.23)
        ))
    }

    static let blueReview: [Collection] = {
        let nord = PresetCatalog.theme(for: .nord)
        let midnight = PresetCatalog.theme(for: .midnight)
        let pool = PresetCatalog.theme(for: .poolside)
        // Preserve the stormy day blue and separate the night marks from Snowmelt’s cyan.
        var harbor = harborRain
        harbor.name = "Steel Harbor"
        harbor.light.textSecondary = blend(midnight.light.textPrimary, pool.dark.background, 0.60)
        harbor.dark = ThemeColorOverrides(
            background: blend(midnight.dark.background, nord.light.accent, 0.32),
            surface: blend(midnight.dark.surface, nord.light.accent, 0.43),
            textSecondary: blend(midnight.dark.textPrimary, nord.dark.accent, 0.27),
            accentPrimary: blend(nord.dark.textPrimary, pool.dark.accent, 0.20)
        )
        var ice = iceLantern
        ice.light.textSecondary = blend(nord.light.textPrimary, nord.light.background, 0.12)
        ice.dark.textSecondary = blend(nord.dark.textPrimary, nord.dark.background, 0.12)
        return [
            Collection(title: "Blues", choices: [
                LabChoice(base: .arctic), snowmelt, harbor,
                LabChoice(base: .midnight), irisHour, LabChoice(base: .dracula)
            ]),
            Collection(title: "Neighbors", choices: [nordInk, lilacRain, starOrchard]),
            Collection(title: "Alternatives", choices: [ice, harborRain])
        ]
    }()
}

extension LabChoice {
    private static var saltMarshBlue: LabChoice {
        var coast = marsh
        coast.name = "Salt Marsh Blue"
        let navy = PresetCatalog.theme(for: .navy)
        let midnight = PresetCatalog.theme(for: .midnight)
        coast.light.textPrimary = midnight.dark.background
        coast.light.accentPrimary = midnight.light.accent
        coast.dark.accentPrimary = blend(navy.dark.accent, PresetCatalog.theme(for: .arctic).dark.accent, 0.30)
        return coast
    }

    static let waterReview: [Collection] = {
        let coral = PresetCatalog.theme(for: .coral)
        let pool = PresetCatalog.theme(for: .poolside)
        let mint = PresetCatalog.theme(for: .mintChip)
        var lagoon = study("Coral Lagoon", .mintChip, .poolside, .coral)
        lagoon.light.textSecondary = blend(mint.light.textPrimary, pool.light.background, 0.15)
        lagoon.light.accentPrimary = blend(coral.light.accent, PresetCatalog.theme(for: .oxblood).light.accent, 0.52)
        lagoon.dark.background = blend(pool.dark.background, mint.dark.background, 0.75)
        lagoon.dark.surface = blend(pool.dark.surface, mint.dark.surface, 0.60)
        lagoon.dark.accentPrimary = blend(coral.dark.accent, coral.dark.textPrimary, 0.18)

        var tide = starOrchard
        tide.pattern = .solid
        tide.name = "Golden Tide"
        var glacier = study("Glacial Run", .mintChip, .poolside, .poolside, .contour)
        glacier.light.textSecondary = lagoon.light.textSecondary
        return [
            Collection(title: "Water", choices: [bright(.poolside), lagoon, tide]),
            Collection(title: "Neighbors", choices: [bright(.mintChip), saltMarshBlue, snowmelt]),
            Collection(title: "Alternatives", choices: [glacier, starOrchard])
        ]
    }()
}

extension LabChoice {
    static let clayReview: [Collection] = {
        let sand = PresetCatalog.theme(for: .sand).light
        let wine = PresetCatalog.theme(for: .oxblood).light
        var clay = canyonClay
        clay.light.textSecondary = blend(sand.textPrimary, sand.background, 0.17)
        var currant = hollyStitch
        currant.name = "Red Currant"
        currant.light.textSecondary = blend(wine.textPrimary, wine.background, 0.17)
        return [
            Collection(title: "Clay and wine", choices: [
                LabChoice(base: .ember), dune, clay, currant, LabChoice(base: .oxblood)
            ]),
            Collection(title: "Neighbors", choices: [
                LabChoice(base: .roseGold), LabChoice(base: .walnut), LabChoice(base: .maroon)
            ]),
            Collection(title: "Holiday", choices: [giltRibbon, evergreen])
        ]
    }()
}
