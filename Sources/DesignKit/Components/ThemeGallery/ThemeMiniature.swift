#if os(iOS)
import SwiftUI

struct ThemeMiniature: View {
    let theme: Theme
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }

    var body: some View {
        VStack(alignment: .leading, spacing: s.s) {
            Capsule().fill(c.textPrimary.opacity(0.77)).frame(width: 38, height: 5)
            VStack(spacing: s.s) {
                HStack(spacing: s.xs) {
                    Circle().fill(c.accentPrimary).frame(width: 12, height: 12)
                    Capsule().fill(c.textPrimary.opacity(0.32)).frame(height: 4)
                }
                Capsule().fill(c.textPrimary.opacity(0.15)).frame(height: 4)
            }
            .padding(s.s)
            .background(c.surfaceFocus, in: RoundedRectangle(cornerRadius: theme.radii.chip))
            HStack {
                Capsule().fill(c.textPrimary.opacity(0.23)).frame(width: 26, height: 4)
                Spacer()
                Capsule().fill(c.accentPrimary).frame(width: 32, height: 10)
            }
        }.padding(s.m)
    }
}
#endif
