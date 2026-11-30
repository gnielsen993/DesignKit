import SwiftUI

/// What a filled shape is for, which decides its colour under a `SurfaceFinish`.
public enum SurfaceRole: Sendable {
    /// A card or section holding content.
    case container
    /// The one dominant surface on the screen.
    case focus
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

    private var fill: Color {
        switch role {
        case .container: theme.colors.surface
        case .focus: theme.colors.surfaceFocus
        }
    }

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(fill)
            .clipShape(shape)
            .overlay(edge(shape))
    }

    @ViewBuilder
    private func edge(_ shape: RoundedRectangle) -> some View {
        if theme.finish == .edged {
            // Light catching the top edge, gone by the bottom: the card is
            // drawn by its rim, not by a rule around it.
            shape.strokeBorder(
                LinearGradient(
                    colors: [
                        Color.white.opacity(role == .focus ? 0.32 : 0.20),
                        Color.white.opacity(0.03)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: 1
            )
        } else {
            shape.stroke(theme.colors.border, lineWidth: 1)
        }
    }
}
