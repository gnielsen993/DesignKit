import SwiftUI

extension PresetCatalog {
    // Additional palettes are resolvable by stored ID in every process, including
    // widgets. Only hosts that request them include them in their galleries.
    static let additional: [ThemePreset: PresetTheme] = {
        func colors(_ ground: String, _ card: String, _ accent: String, _ ink: String, _ secondary: String) -> PresetAnchors {
            PresetAnchors(background: Color(hex: ground), surface: Color(hex: card),
                          accent: Color(hex: accent), textPrimary: Color(hex: ink),
                          textSecondary: Color(hex: secondary))
        }
        var result: [ThemePreset: PresetTheme] = [:]
        func add(_ preset: ThemePreset, _ name: String, _ category: PresetCategory,
                 light: PresetAnchors, dark: PresetAnchors) {
            result[preset] = PresetTheme(id: preset.rawValue, displayName: name, category: category,
                                         light: light, dark: dark)
        }
        add(.graphite, "Graphite", .soft,
            light: colors("#E0E5EC", "#F3F4F6", "#3F3F46", "#18181B", "#585A5E"),
            dark: colors("#21252D", "#2E333E", "#CEDBE1", "#E4E4E7", "#AEAEB3"))
        add(.nordInk, "Nord", .soft,
            light: colors("#ECEFF4", "#E5E9F0", "#5E81AC", "#2E3440", "#5A5F69"),
            dark: colors("#2E3440", "#3B4252", "#88C0D0", "#ECEFF4", "#B7BBC2"))
        add(.serikaGold, "Serika", .soft,
            light: colors("#E1E1E3", "#F4F4F6", "#8E7513", "#323437", "#5C5E60"),
            dark: colors("#323437", "#3A3D40", "#E2B714", "#D1D0C5", "#AEAEA6"))
        add(.meadowLight, "Meadow Light", .soft,
            light: colors("#C4E374", "#EFF8D5", "#065F46", "#422006", "#624111"),
            dark: colors("#2A3312", "#3C471E", "#6EE7B7", "#FFF4B3", "#C3BE86"))
        add(.coolSage, "Sage", .soft,
            light: colors("#EFFBF4", "#F7FEFA", "#2F7E5C", "#1F2A22", "#626D65"),
            dark: colors("#131814", "#1C221D", "#8FB08B", "#E7EBE3", "#ACB0A9"))
        add(.mintChipBright, "Mint Chip", .soft,
            light: colors("#6EE7B7", "#D1FAE5", "#065F46", "#042F1A", "#134930"),
            dark: colors("#0A3D2D", "#125540", "#6EE7B7", "#D1FAE5", "#99C5B1"))
        add(.frostFern, "Frost Fern", .soft,
            light: colors("#CEE5DC", "#E8F5EF", "#0B5C50", "#092521", "#48635D"),
            dark: colors("#061811", "#173328", "#2DC5AB", "#E0FAED", "#A3BBB0"))
        add(.saltMarshBlue, "Salt Marsh", .soft,
            light: colors("#8EB8B0", "#D2E4E2", "#1E3A8A", "#060A14", "#314246"),
            dark: colors("#072824", "#1A3534", "#62B9FA", "#DFFAFD", "#A3BFC0"))
        add(.lemonDrop, "Lemon Drop", .bright,
            light: colors("#FDE047", "#FFF7CC", "#7E22CE", "#422006", "#7E5D1B"),
            dark: colors("#28200E", "#523F07", "#B79BF5", "#FEE978", "#C2B15A"))
        add(.lilacRain, "Lilac Rain", .bright,
            light: colors("#DDCFFA", "#F0E9FD", "#6A45B8", "#2E1B4B", "#665583"),
            dark: colors("#251A3F", "#312B49", "#C4B5FD", "#EDE9FE", "#B5AFC8"))
        add(.honeycomb, "Honeycomb", .bright,
            light: colors("#F9E588", "#FAEEC0", "#83400B", "#201B19", "#665C3C"),
            dark: colors("#623803", "#79480A", "#FDE047", "#FFF4B3", "#F3DA98"))
        add(.gruvboxInk, "Gruvbox", .bright,
            light: colors("#FBF1C7", "#F2E5BC", "#D65D0E", "#3C3836", "#625D53"),
            dark: colors("#282828", "#32302F", "#FE8019", "#EBDBB2", "#B4A98B"))
        add(.sakuraMist, "Sakura Mist", .sweet,
            light: colors("#FDD9E9", "#FFF5F7", "#BA426A", "#4A1023", "#744554"),
            dark: colors("#2D1B37", "#3A2349", "#F9A8B8", "#FFE6EC", "#C4ADB9"))
        add(.barbieBright, "Barbie", .sweet,
            light: colors("#F472B6", "#FBCFE8", "#831843", "#3D0E28", "#571C3C"),
            dark: colors("#4A0C2A", "#5E1638", "#F9A8D4", "#FDD5E8", "#CB9DB3"))
        add(.coralReef, "Coral Reef", .sweet,
            light: colors("#FEDAD3", "#FFF8F5", "#DA414E", "#4A1A12", "#724A42"),
            dark: colors("#381014", "#47151B", "#FA8776", "#FFE2DA", "#C7A7A3"))
        add(.apricotSilk, "Apricot Silk", .sweet,
            light: colors("#F89E8A", "#FCDDDE", "#831843", "#3D0E28", "#662435"),
            dark: colors("#47231C", "#5A2D26", "#FCB66F", "#FFE8CC", "#CBB19B"))
        add(.damsonInk, "Damson Ink", .loud,
            light: colors("#C490A7", "#E8D1DD", "#64133C", "#340C2D", "#4A1340"),
            dark: colors("#320E26", "#37223D", "#F9A8D4", "#F7E1F6", "#C0A6BC"))
        add(.neonDusk, "Neon Dusk", .loud,
            light: colors("#CFB9F9", "#EBE0FE", "#A72B66", "#2A0945", "#4F3266"),
            dark: colors("#2E1B5B", "#3E2578", "#F472B6", "#E0F2FE", "#AEB6D0"))
        add(.steelHarbor, "Steel Harbor", .moody,
            light: colors("#91AEC0", "#D0DDE6", "#0D3856", "#0C2234", "#0B283A"),
            dark: colors("#223045", "#30435F", "#D1EEF5", "#E2E8F0", "#CADDE7"))
        add(.irisHour, "Iris Hour", .moody,
            light: colors("#9FC9FB", "#DEEBF6", "#7E22CE", "#060A14", "#37475E"),
            dark: colors("#182351", "#20316E", "#C4B5FD", "#CFFAFE", "#9CBECD"))
        add(.poolsideBright, "Poolside", .bright,
            light: colors("#67E8F9", "#CFFAFE", "#0C4A6E", "#083344", "#154C5D"),
            dark: colors("#083344", "#0F4759", "#67E8F9", "#CFFAFE", "#97C2CA"))
        add(.coralLagoon, "Coral Lagoon", .bright,
            light: colors("#6BE7D1", "#D0FAEE", "#B74745", "#042F1A", "#134B3B"),
            dark: colors("#0A3A33", "#114F4A", "#FCA798", "#D1FAE5", "#99C4B3"))
        add(.dune, "Dune", .moody,
            light: colors("#E4CDBA", "#F6EEDF", "#B6443D", "#2F231A", "#574B41"),
            dark: colors("#37241A", "#492F22", "#E97E6C", "#EDE3D2", "#BAAD9E"))
        add(.redCurrant, "Red Currant", .moody,
            light: colors("#E4A6B4", "#F3D8DD", "#89122E", "#20141D", "#4D373A"),
            dark: colors("#360B14", "#361C1E", "#FB7185", "#F7ECED", "#C1ADB0"))
        add(.evergreen, "Evergreen", .moody,
            light: colors("#9EC0B1", "#D4E2D9", "#BE123C", "#060A14", "#374446"),
            dark: colors("#0C261D", "#20382B", "#E6516C", "#DEF2E4", "#A3B9AC"))
        add(.giltRibbon, "Gilt Ribbon", .moody,
            light: colors("#F6EABE", "#F8F0D4", "#83400B", "#201B19", "#655D4E"),
            dark: colors("#2E2818", "#433B20", "#F7B01C", "#F6F1E5", "#BEB9AC"))
        add(.starOrchard, "Star Orchard", .bright,
            light: colors("#BCECFA", "#ECF7FF", "#09373B", "#2A0945", "#59527F"),
            dark: colors("#09373B", "#0F4759", "#FDE047", "#E0F2FE", "#A4BEC7"))
        add(.koiPond, "Koi Pond", .bright,
            light: colors("#A3D8D6", "#D1FAE5", "#994236", "#082F3A", "#083344"),
            dark: colors("#072331", "#0E2E3F", "#FB9A8A", "#CFFAFE", "#97BEC5"))
        return result
    }()
}
