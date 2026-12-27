import DesignKit

extension LabChoice {
    // Family reviews put the proposed set first and keep comparisons below.
    static func candidates(includeClassicMuted: Bool) -> [Collection] {
        let classics: [ThemePreset] = (includeClassicMuted ? [.classicMuted] : [])
            + [.forest, .navy, .maroon, .walnut, .stone]
        let families = [quietReview, greenReview, goldReview, blushReview,
                        orchidReview, blueReview, waterReview, clayReview]
        let holiday = Collection(title: "Holiday", choices: [evergreen, giltRibbon])
        let sections = [Collection(title: "Classic", choices: classics.map { LabChoice(base: $0) })]
            + families.map { review in
                let group = review[0]
                return Collection(title: group.title, choices: group.choices.filter { $0.id != giltRibbon.id })
            } + [holiday]
        let ids = sections.flatMap(\.choices).map(\.id)
        assert(Set(ids).count == ids.count)
        return sections
    }
}
