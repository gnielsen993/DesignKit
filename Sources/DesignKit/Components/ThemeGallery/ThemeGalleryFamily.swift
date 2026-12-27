/// A host's ordered collection. Family membership never changes stored IDs.
public struct ThemeGalleryFamily: Identifiable, Sendable {
    public let id: String
    public let presets: [ThemePreset]

    public init(_ title: String, _ presets: [ThemePreset]) {
        self.id = title
        self.presets = presets
    }

    static var standard: [Self] {
        PresetCatalog.all.groupedByCategory().map { category, entries in
            Self(category.displayName, entries.compactMap { ThemePreset(rawValue: $0.id) })
        }
    }
}
