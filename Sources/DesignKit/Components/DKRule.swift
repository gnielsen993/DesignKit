import SwiftUI

/// A horizontal rule between rows or sections, drawn as the theme's finish
/// calls for.
///
/// A plain `Divider()` draws the system separator whatever the theme says, and
/// tinting it with an overlay only adds a second line on top. So a rule is its
/// own role: under the standard finish it is the divider with the theme's
/// border over it, as before; on black with no lines (flat, lifted) it keeps
/// its height and draws nothing; under the edged finish it is the faint border.
public struct DKRule: View {
    private let theme: Theme

    public init(theme: Theme) {
        self.theme = theme
    }

    public var body: some View {
        switch theme.finish {
        case .standard:
            Divider().overlay(theme.colors.border)
        case .flat, .lifted:
            Color.clear.frame(height: 1).accessibilityHidden(true)
        case .edged:
            Rectangle().fill(theme.colors.border).frame(height: 1).accessibilityHidden(true)
        }
    }
}
