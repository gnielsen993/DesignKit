import SwiftUI

/// A horizontal rule between rows or sections, drawn as the theme's finish
/// calls for.
///
/// A plain `Divider()` draws the system separator whatever the theme says, and
/// tinting it with an overlay only adds a second line on top. So a rule is its
/// own role: under the standard finish it is the divider with the theme's
/// border over it, as before; under the ruled finish it is the theme's text
/// colour at 10%, so it reads on any ground the user picks.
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
            Rectangle().fill(theme.colors.textPrimary.opacity(SurfaceFinish.ruleOpacity)).frame(height: 1).accessibilityHidden(true)
        }
    }
}
