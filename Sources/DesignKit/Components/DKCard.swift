import SwiftUI

public struct DKCard<Content: View>: View {
    private let theme: Theme
    private let content: Content

    public init(theme: Theme, @ViewBuilder content: () -> Content) {
        self.theme = theme
        self.content = content()
    }

    public var body: some View {
        content
            .padding(theme.spacing.l)
            .dkSurface(.container, theme: theme)
    }
}
