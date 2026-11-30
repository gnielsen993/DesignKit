import SwiftUI

/// What a filled shape is for, which decides its colour under a `SurfaceFinish`.
public enum SurfaceRole: Sendable {
    /// A card or section holding content.
    case container
    /// The one dominant surface on the screen.
    case focus
}

public extension Theme {
    /// The fill for a control (a field, a key, a chip). Under the ruled
    /// finish a control takes the tone it is not sitting on: the card colour
    /// on the ground, the ground inside a card. Otherwise the control colour.
    func controlFill(inCard: Bool) -> Color {
        finish == .ruled && inCard ? colors.background : colors.surfaceControl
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
            // A unit worth holding together: the card colour, no outline.
            content
                .background(theme.colors.surfaceFocus)
                .clipShape(shape)
        }
    }
}
