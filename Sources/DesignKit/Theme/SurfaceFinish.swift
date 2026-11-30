import SwiftUI

/// Whether content sits in cards or flat on the background.
///
/// One token used to paint two different things: containers (cards,
/// sections) and controls that need a visible body to be usable (keys,
/// fields, steppers). A flat layout has to treat them differently, so a theme
/// carries three surface roles (`ThemeColors.surface`, `surfaceControl`,
/// `surfaceFocus`) and the finish decides their values.
///
/// **Structure, not colour.** Presets and users choose the background and the
/// card colour; the finish only decides where each is used. The one colour it
/// sets is the 2.2 dark direction: a dark ground that is already a neutral
/// near-black deepens to true black. A user's own background always wins.
///
/// `.standard` is the layout every app had before this existed, and leaves
/// every token as the preset derives it.
public enum SurfaceFinish: String, CaseIterable, Sendable {
    /// Cards: a surface fill with a one-point border.
    case standard
    /// Flat. Content sits on the background with no fill and no border, a rule
    /// in the theme's own text colour separates one item from the next, and
    /// only controls keep a body (the card colour). Nothing is highlighted by
    /// a box: the active item is carried by its content.
    ///
    /// Chosen 2026-11-30 after flat, lifted and edged were built side by side,
    /// and a grey-highlight version after them. Gabe: flat "becomes too
    /// similar through everything"; the rules between items feel "smooth yet
    /// stable"; grey boxes on black "feel like a settings screen" (the
    /// inset-grouped list is the Settings app's own style); the grey
    /// highlight "is very standout with all the accents"; in Muse, Gemini and
    /// Claude "there are no borders, it's pretty flat", which is "seamless
    /// rather than grey/whiteish/black".
    case ruled

    public var displayName: String {
        switch self {
        case .standard: "Cards"
        case .ruled: "Flat, ruled"
        }
    }

    static let black = Color(hex: "#000000")
    /// How strongly the theme's text colour draws a rule.
    static let ruleOpacity = 0.10

    /// A neutral ground darker than this is "near-black" and deepens to black
    /// in dark mode. `#090909` (the classic anchor) passes; Dracula's
    /// `#282A36` does not.
    static func qualifies(background: Color) -> Bool {
        guard let rgb = ColorDerivation.rgbComponents(background) else { return false }
        let maxChannel = max(rgb.r, rgb.g, rgb.b)
        let spread = maxChannel - min(rgb.r, rgb.g, rgb.b)
        return maxChannel <= 0.08 && spread <= 0.02
    }

    /// Applies the finish to resolved colours, in either scheme.
    ///
    /// - Parameter userOverrides: the user's own colour choices. Their
    ///   background is the ground; their card colour becomes the controls'.
    func apply(
        to colors: ThemeColors,
        scheme: ColorScheme,
        userOverrides: ThemeColorOverrides?
    ) -> ThemeColors {
        guard self == .ruled else { return colors }
        let deepens = scheme == .dark
            && userOverrides?.background == nil
            && Self.qualifies(background: colors.background)
        let ground = deepens ? Self.black : colors.background
        return colors.replacingSurfaces(
            background: ground,
            surface: ground,
            surfaceElevated: colors.surfaceElevated,
            surfaceControl: colors.surfaceControl,
            surfaceFocus: ground,
            border: userOverrides?.border ?? Color.clear
        )
    }
}
