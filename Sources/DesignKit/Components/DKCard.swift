import SwiftUI

public struct DKCard<Content: View>: View {
    private let theme: Theme
    private let content: Content

    public init(theme: Theme, @ViewBuilder content: () -> Content) {
        self.theme = theme
        self.content = content()
    }

    /// Under the ruled finish a card is flat on the ground, so it insets
    /// vertically only: a horizontal inset with no fill behind it just pushes
    /// the text in from the screen's margin, and flat content should line up
    /// with the titles above it (Stack, 2026-11-30). A standard card keeps its
    /// inset on all sides, because there the fill is visible.
    public var body: some View {
        content
            .padding(.vertical, theme.spacing.l)
            .padding(.horizontal, theme.finish == .ruled ? 0 : theme.spacing.l)
            .dkSurface(.container, theme: theme)
    }
}
