import SwiftUI

/// A draft does not mutate the manager until the host accepts it.
public struct DKThemeChoice: Identifiable {
    public let base: ThemePreset
    var name: String?
    public internal(set) var customID: UUID?
    var overrides: ThemeOverrides?
    public var id: String { customID?.uuidString ?? (overrides == nil ? base.id : "unsaved") }
    public var displayName: String { name ?? base.displayName }
    var fixedScheme: ColorScheme? { overrides?.fixedScheme }

    /// Capture the resolved anchors, including any the user left untouched.
    /// A missing anchor must never be supplied by the opposite appearance.
    func fixedCopy(for mode: ColorScheme, finish: SurfaceFinish) -> DKThemeChoice {
        var result = self
        var snapshot = overrides ?? ThemeOverrides()
        let resolved = resolve(mode, finish).colors
        var colors = mode == .dark ? dark : light
        colors.background = resolved.background
        colors.surface = resolved.surfaceFocus
        colors.textPrimary = resolved.textPrimary
        colors.textSecondary = resolved.textSecondary
        colors.accentPrimary = resolved.accentPrimary
        snapshot.colors = colors
        snapshot.darkColors = nil
        snapshot.fixedScheme = mode
        result.overrides = snapshot
        return result
    }

    var light: ThemeColorOverrides { overrides?.colors ?? ThemeColorOverrides() }
    var dark: ThemeColorOverrides { overrides?.darkColors ?? light }

    public init(_ preset: ThemePreset) {
        self.init(base: preset)
    }

    init(base: ThemePreset, overrides: ThemeOverrides? = nil, name: String? = nil, id: UUID? = nil) {
        self.base = base
        self.overrides = overrides
        self.name = name
        customID = id
    }

    init(_ custom: CustomTheme) {
        self.init(base: ThemePreset(rawValue: custom.basePresetID) ?? .forest,
                  overrides: custom.overrides, name: custom.name, id: custom.id)
    }

    public func resolve(_ mode: ColorScheme, _ finish: SurfaceFinish) -> Theme {
        Theme.resolve(preset: base, scheme: mode, overrides: overrides, finish: finish)
    }

    mutating func replace(_ colors: ThemeColorOverrides, for mode: ColorScheme) {
        var updated = overrides ?? ThemeOverrides()
        updated.darkColors = mode == .dark ? colors : dark
        updated.colors = mode == .light ? colors : light
        overrides = updated
    }
}

extension ThemeMode {
    func applying(_ selection: ColorScheme, current: ColorScheme) -> ThemeMode {
        guard selection != current else { return self }
        return selection == .dark ? .dark : .light
    }
}
