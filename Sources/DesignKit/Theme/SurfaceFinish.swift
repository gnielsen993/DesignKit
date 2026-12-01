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
    /// Two tones: the ground and the card, never an outline. Content that
    /// belongs together as one unit (`SurfaceRole.focus`: the live set, the
    /// next workout) is a card filled with the theme's own card colour;
    /// everything else sits flat on the ground with a rule beneath it, in the
    /// theme's text colour. A control takes whichever tone it is not sitting
    /// on (`Theme.controlFill(inCard:)`).
    ///
    /// Decided 2026-11-30 after five versions on the simulator. Gabe: cards
    /// with a border are three tones ("dark grey -> light grey border ->
    /// black"), a borderless card is two and reads better; a carded screen of
    /// grey boxes "feels like a settings screen"; fully flat "is bad,
    /// especially given the train card"; a fixed grey "clashes a lot with the
    /// color", and "a pink/barbie may not have grey". So the card colour is the
    /// preset's or the user's, never one chosen here.
    case ruled

    public var displayName: String {
        switch self {
        case .standard: "Cards"
        case .ruled: "Borderless cards, ruled"
        }
    }

    static let black = Color(hex: "#000000")
    /// How strongly the theme's text colour draws a rule.
    static let ruleOpacity = 0.10
    /// How far a well inside a card steps from the card toward the text
    /// colour (`Theme.controlFill(inCard:)`).
    static let wellStep = 0.08

    /// A neutral ground darker than this is "near-black" and deepens to black
    /// in dark mode. `#090909` (the classic anchor) passes; Dracula's
    /// `#282A36` does not.
    static func qualifies(background: Color) -> Bool {
        guard let rgb = ColorDerivation.rgbComponents(background) else { return false }
        let maxChannel = max(rgb.r, rgb.g, rgb.b)
        let spread = maxChannel - min(rgb.r, rgb.g, rgb.b)
        return maxChannel <= 0.08 && spread <= 0.02
    }

    /// A saturated ground (the bright family uses its loud colour as the
    /// background). Wells inside a card avoid it.
    static func isLoud(_ ground: Color) -> Bool {
        guard let rgb = ColorDerivation.rgbComponents(ground) else { return false }
        return max(rgb.r, rgb.g, rgb.b) - min(rgb.r, rgb.g, rgb.b) > 0.25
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
            surfaceFocus: colors.surface,
            border: userOverrides?.border ?? Color.clear
        )
    }
}
