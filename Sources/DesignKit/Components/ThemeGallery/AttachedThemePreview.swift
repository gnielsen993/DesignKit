#if os(iOS)
import SwiftUI

struct ThemePreviewGround: View {
    let theme: Theme
    let colors: ThemeColors
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        LinearGradient(colors: [colors.accentPrimary.opacity(0.24), colors.accentPrimary.opacity(0.06)],
                       startPoint: .top, endPoint: .bottom)
            .background(colors.background)
            .animation(reduceMotion ? nil : .easeInOut(duration: theme.motion.slow), value: colors.background)
    }
}

/// The background alone extends below the home indicator. Keep dismissal on
/// the heading so a diagonal drag on the comparison never closes the picker.
struct AttachedThemePreview<Content: View>: View {
    let theme: Theme
    let colors: ThemeColors
    let close: () -> Void
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @GestureState private var pull: CGFloat = 0

    var body: some View {
        GeometryReader { space in
            let height = min(space.size.height, size.isAccessibilitySize
                ? space.size.height : max(480, space.size.height * 0.67))
            let radius = theme.radii.sheet * 2
            ViewThatFits(in: .vertical) {
                content()
                ScrollView { content().padding(.top, theme.spacing.s) }
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(alignment: .top) {
                Capsule().fill(colors.textPrimary.opacity(0.33))
                    .frame(width: 36, height: 5).padding(.top, theme.spacing.s)
                    .accessibilityHidden(true)
            }
            .background {
                ThemePreviewGround(theme: theme, colors: colors)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: radius, topTrailingRadius: radius))
                    .ignoresSafeArea(edges: .bottom)
            }
            .offset(y: pull)
            .animation(pull == 0 && !reduceMotion ? theme.motion.ease : nil, value: pull)
            .simultaneousGesture(dismissGesture(height: height))
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, close)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
    }

    private func dismissGesture(height: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($pull) { value, state, _ in
                guard value.startLocation.y < 88 else { return }
                state = max(0, value.translation.height)
            }
            .onEnded { value in
                if value.startLocation.y < 88 && value.predictedEndTranslation.height > height * 0.25 {
                    close()
                }
            }
    }
}
#endif
