import SwiftUI
import DesignKit

struct PreviewSheet<Sample: View>: View {
    let finish: SurfaceFinish
    let saved: ThemePreset
    let item: ThemePreset
    let dark: Bool
    let apply: (ThemePreset) -> Void
    @ViewBuilder let preview: (Theme) -> Sample
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.dismiss) private var dismiss

    private var mode: ColorScheme { dark ? .dark : .light }
    private var theme: Theme { Theme.resolve(preset: item, scheme: mode, overrides: nil, finish: finish) }
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }

    var body: some View {
        VStack(spacing: s.l) {
            Text(item.displayName)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, s.xxl)
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay(alignment: .leading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.subheadline.bold())
                            .frame(width: 44, height: 44)
                    }.accessibilityLabel("Close preview")
                }
            GeometryReader { space in
                let scale = min(space.size.width / 360, space.size.height / 480, 0.76)
                let shape = RoundedRectangle(cornerRadius: theme.radii.sheet, style: .continuous)
                preview(theme)
                    .dynamicTypeSize(.large)
                    .environment(\.colorScheme, mode)
                    .frame(width: 360, height: 480)
                    .background(c.background)
                    .clipShape(shape)
                    .overlay(shape.strokeBorder(c.textPrimary.opacity(0.12)))
                    .shadow(color: c.accentPrimary.opacity(0.22), radius: s.xl, y: s.s)
                    .scaleEffect(scale)
                    .frame(width: space.size.width, height: space.size.height)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            Button {
                if saved == item { dismiss() } else { apply(item) }
            } label: {
                Text(saved == item ? "Done" : "Apply theme")
                    .font(.headline)
                    .padding(s.l).frame(maxWidth: .infinity)
                    .foregroundStyle(c.background)
                    .background(c.textPrimary, in: Capsule())
            }
        }
        .padding(.horizontal, s.l)
        .padding(.top, s.xl)
        .padding(.bottom, s.s)
        .foregroundStyle(c.textPrimary)
        .tint(c.textPrimary)
        .presentationBackground {
            LinearGradient(colors: [c.accentPrimary.opacity(0.24), c.accentPrimary.opacity(0.06)],
                           startPoint: .top, endPoint: .bottom)
                .background(c.background)
        }
        .presentationDetents([size.isAccessibilitySize ? .large : .fraction(0.62)])
    }
}
