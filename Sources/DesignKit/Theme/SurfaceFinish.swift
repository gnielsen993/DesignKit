import SwiftUI

/// How surfaces sit on the background in dark mode.
///
/// One token used to paint two different things: containers (cards,
/// sections) and controls that need a visible fill to be usable (keys,
/// fields, steppers). A black finish has to treat them differently, so a
/// theme now carries three surface roles (`ThemeColors.surface`,
/// `surfaceControl`, `surfaceFocus`) and the finish decides their values.
///
/// **Scope.** Dark mode only, and only for presets whose dark background is
/// already a neutral near-black (the classic family). A preset with its own
/// ground (Dracula's slate, a loud theme's colour) keeps it: forcing black
/// there would erase the preset. A user's own background or surface override
/// always wins over the finish.
///
/// `.standard` is the finish every app had before this existed, and leaves
/// every token as the preset derives it.
public enum SurfaceFinish: String, CaseIterable, Sendable {
    /// Near-black background, charcoal cards with a one-point border.
    case standard
    /// Everything on true black. Hierarchy comes from type and spacing; only
    /// controls keep a fill.
    case flat
    /// True black, with one lifted surface per screen tinted toward the
    /// accent, so the lift reads as the theme's colour rather than grey.
    case lifted
    /// True black, cards outlined by an edge that catches light at the top and
    /// fades toward the bottom.
    case edged

    public var displayName: String {
        switch self {
        case .standard: "Standard"
        case .flat: "Flat black"
        case .lifted: "Black, one lifted surface"
        case .edged: "Black, lit edges"
        }
    }

    // MARK: - Values

    static let black = Color(hex: "#000000")
    /// Fill for keys, fields and steppers on black. Lighter than the old
    /// charcoal surface so a key still reads as a key with no border.
    static let controlOnBlack = Color(hex: "#171717")
    /// Overlays that float above content: banners, sheets, menus.
    static let elevatedOnBlack = Color(hex: "#121212")
    /// How much of the accent tints the lifted surface.
    static let focusTint = 0.14

    /// A neutral ground darker than this is "near-black" and takes the finish.
    /// `#090909` (the classic anchor) passes; Dracula's `#282A36` does not.
    static func qualifies(background: Color) -> Bool {
        guard let rgb = ColorDerivation.rgbComponents(background) else { return false }
        let maxChannel = max(rgb.r, rgb.g, rgb.b)
        let spread = maxChannel - min(rgb.r, rgb.g, rgb.b)
        return maxChannel <= 0.08 && spread <= 0.02
    }

    /// Applies the finish to resolved colours.
    ///
    /// - Parameter userOverrides: the user's own colour choices. Any surface
    ///   token they set is kept as they set it.
    func apply(
        to colors: ThemeColors,
        scheme: ColorScheme,
        userOverrides: ThemeColorOverrides?
    ) -> ThemeColors {
        guard self != .standard, scheme == .dark, Self.qualifies(background: colors.background) else {
            return colors
        }
        let user = userOverrides
        let background = user?.background ?? Self.black
        let surface = user?.surface ?? Self.black
        let focus: Color
        switch self {
        case .lifted:
            focus = user?.surface ?? ColorDerivation.blend(Self.black, with: colors.accentPrimary, ratio: Self.focusTint)
        case .standard, .flat, .edged:
            focus = surface
        }
        let border: Color = user?.border ?? (self == .edged ? Color.white.opacity(0.10) : Color.clear)
        return colors.replacingSurfaces(
            background: background,
            surface: surface,
            surfaceElevated: user?.surfaceElevated ?? Self.elevatedOnBlack,
            surfaceControl: user?.surface ?? Self.controlOnBlack,
            surfaceFocus: focus,
            border: border
        )
    }
}
