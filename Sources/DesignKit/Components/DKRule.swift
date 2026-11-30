import SwiftUI

/// A horizontal rule between rows or sections, drawn as the theme's finish
/// calls for.
///
/// A plain `Divider()` draws the system separator whatever the theme says, and
/// tinting it with an overlay only adds a second line on top. So a rule is its
/// own role: under the standard finish it is the divider with the theme's
/// border over it, as before; under the ruled finish it is the faint rule
/// that separates one item from the next.
public struct DKRule: View {
    private let theme: Theme

    public init(theme: Theme) {
        self.theme = theme
    }

    public var body: some View {
        switch theme.finish {
        case .standard:
            Divider().overlay(theme.colors.border)
        case .ruled:
            Rectangle().fill(SurfaceFinish.ruleOnBlack).frame(height: 1).accessibilityHidden(true)
        }
    }
}
