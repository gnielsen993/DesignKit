import DesignKit

extension LabChoice {
    // Compare neighbors without deciding which existing choices to retire.
    // Order by color role within each family, keeping both appearances in the same order.
    static func spectrum(includeClassic: Bool) -> [Collection] {
        let trials = collections.flatMap(\.choices) + [evergreen, dune]
        let studies = Dictionary(uniqueKeysWithValues: trials.map { ($0.id, $0) })
        let classics: [ThemePreset] = (includeClassic ? [.classicMuted] : []) + [.forest, .navy, .maroon, .walnut, .stone]
        let groups: [(String, [String])] = [
            ("Greens", ["Meadow Light", "matcha", "frostlime", "sage", "forestNight",
                        "Frost Fern", "Pine Flannel", "Salt Marsh", "mintChip", "Evergreen"]),
            ("Quiet", ["paper", "charcoal", "serika", "cream", "sand", "nord"]),
            ("Gold and violet", ["lavender", "voltage", "Lemonade trial", "lemonade",
                                 "Honeycomb", "Gilt Ribbon", "gruvbox"]),
            ("Blush", ["bubblegum", "sakura", "roseGold", "coral", "Apricot Haze",
                       "barbie", "roseDawn", "Alpenglow"]),
            ("Orchids", ["Lilac Rain", "Bellflower", "ghostOrchid", "Orchid Smoke",
                         "Damson Ink", "vaporwave", "Pearl Veil"]),
            ("Blues", ["arctic", "Snowmelt", "Ice Lantern", "Harbor Rain", "midnight", "Iris Hour", "dracula"]),
            ("Water", ["Glacial Run", "poolside", "Star Orchard"]),
            ("Clay and wine", ["ember", "Dune", "Canyon Clay", "Holly Stitch", "oxblood"]),
            ("Classic", classics.map(\.id))
        ]
        let allIDs = groups.flatMap(\.1)
        let catalogIDs = PresetCatalog.all.map(\.id).filter { includeClassic || $0 != ThemePreset.classicMuted.id }
        assert(Set(allIDs) == Set(catalogIDs + trials.map(\.id)) && Set(allIDs).count == allIDs.count)
        return groups.map { title, ids in
            Collection(title: title, choices: ids.compactMap { id in
                studies[id] ?? ThemePreset(rawValue: id).map { LabChoice(base: $0) }
            })
        }
    }
}
