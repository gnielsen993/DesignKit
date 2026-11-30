import SwiftUI

/// What a filled shape is for, which decides its colour under a `SurfaceFinish`.
public enum SurfaceRole: Sendable {
    /// A card or section holding content.
    case container
    /// The one dominant surface on the screen.
    case focus
    /// A list of rows that belong together, such as a settings section.
    /// Several can sit on one screen, so under the ruled finish a group is
    /// filled with the card colour and never outlined (outlined boxes side by
    /// side were the clunk).
    case group
}

public extension Theme {
    /// The line between items, and around a ruled card: the theme's text
    /// colour at 10% under the ruled finish, the border otherwise.
    var ruleColor: Color {
        finish == .ruled ? colors.textPrimary.opacity(SurfaceFinish.ruleOpacity) : colors.border
    }

    /// The fill for a control (a field, a key, a chip). Under the ruled
    /// finish a control takes the tone it is not sitting on: the card colour
    /// on the ground, the ground inside a card. Otherwise the control colour.
    ///
    /// On a loud ground (Barbie's hot pink) the ground inside a pale card is a
    /// saturated hole, so there the well is a quiet step of the card colour.
    func controlFill(inCard: Bool) -> Color {
        guard finish == .ruled, inCard else { return colors.surfaceControl }
        if SurfaceFinish.isLoud(colors.background) {
            return ColorDerivation.blend(colors.surfaceFocus, with: colors.textPrimary, ratio: 0.06)
        }
        return colors.background
    }
}

public extension View {
    /// Fills the view's background for `role` and draws the edge the theme's
    /// finish calls for. The one place a card's fill and edge are decided, so
    /// a finish changes every card that uses it.
    func dkSurface(
        _ role: SurfaceRole = .container,
        theme: Theme,
        cornerRadius: CGFloat? = nil
    ) -> some View {
        modifier(DKSurfaceModifier(role: role, theme: theme, cornerRadius: cornerRadius ?? theme.radii.card))
    }
}

struct DKSurfaceModifier: ViewModifier {
    let role: SurfaceRole
    let theme: Theme
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        switch (theme.finish, role) {
        case (.standard, .container):
            content
                .background(theme.colors.surface)
                .clipShape(shape)
                .overlay(shape.stroke(theme.colors.border, lineWidth: 1))
        case (.standard, .group):
            content
                .background(theme.colors.surface)
                .clipShape(shape)
                .overlay(shape.stroke(theme.colors.border, lineWidth: 1))
        case (.ruled, .group):
            content
                .background(theme.colors.surfaceFocus)
                .clipShape(shape)
        case (.standard, .focus):
            content
                .background(theme.colors.surfaceFocus)
                .clipShape(shape)
                .overlay(shape.stroke(theme.colors.border, lineWidth: 1))
        case (.ruled, .container):
            // Flat on the ground, separated from what follows by a rule.
            content
                .overlay(alignment: .bottom) { DKRule(theme: theme) }
        case (.ruled, .focus):
            // A unit worth holding together: the card colour, outlined by the
            // same hairline that separates items, so the screen keeps one
            // line language. There is only ever one card on a screen, so the
            // outline never sits beside another box (the clunk it caused
            // before was outlined boxes stacked together).
            content
                .background(theme.colors.surfaceFocus)
                .clipShape(shape)
                .overlay(shape.strokeBorder(theme.ruleColor, lineWidth: 1))
        }
    }
}
