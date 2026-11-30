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
    /// True black. Content sits flat on the ground, a full-width hairline
    /// separates one item from the next, and a neutral grey fill marks only
    /// the active item (`surfaceFocus`). Controls keep a body.
    ///
    /// Chosen 2026-11-30 over three directions built side by side. Gabe:
    /// flat "becomes too similar through everything"; the rules between items
    /// feel "smooth yet stable"; the accent-tinted lift "just doesn't work" in
    /// places; grey boxes of different shapes on black "feel like a settings
    /// screen" (the inset-grouped list is literally the Settings app's
    /// style). The reference is Claude, Gemini, Muse: options flat on black,
    /// the active one highlighted in grey.
    case ruled

    public var displayName: String {
        switch self {
        case .standard: "Standard"
        case .ruled: "Black, ruled"
        }
    }

    // MARK: - Values

    static let black = Color(hex: "#000000")
    /// Fill for keys, fields and steppers on black, so a key still reads as a
    /// key with no border.
    static let controlOnBlack = Color(hex: "#171717")
    /// Overlays that float above content: banners, sheets, menus.
    static let elevatedOnBlack = Color(hex: "#121212")
    /// The active item's highlight: neutral, a step above a control, never
    /// tinted (a tinted lift read wrong on some screens).
    static let activeOnBlack = Color(hex: "#1C1C1E")
    /// The rule between items. Drawn only by `DKRule` and a container's
    /// bottom edge; `border` itself goes clear, so a card that strokes it
    /// loses its rim instead of keeping a box.
    static let ruleOnBlack = Color.white.opacity(0.10)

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
        guard self == .ruled, scheme == .dark, Self.qualifies(background: colors.background) else {
            return colors
        }
        let user = userOverrides
        return colors.replacingSurfaces(
            background: user?.background ?? Self.black,
            surface: user?.surface ?? Self.black,
            surfaceElevated: user?.surfaceElevated ?? Self.elevatedOnBlack,
            surfaceControl: user?.surface ?? Self.controlOnBlack,
            surfaceFocus: user?.surface ?? Self.activeOnBlack,
            border: user?.border ?? Color.clear
        )
    }
}
