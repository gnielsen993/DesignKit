#if os(iOS)
import SwiftUI

/// Dragging reveals the other palette. The bound selection is always an endpoint.
struct AppearanceComparison<Sample: View>: View {
    let item: DKThemeChoice
    let finish: SurfaceFinish
    @Binding var mode: ColorScheme
    @ViewBuilder let preview: (Theme) -> Sample
    @GestureState private var drag: CGFloat?
    @Environment(\.layoutDirection) private var direction
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var start: CGFloat { mode == .light ? 1 : 0 }
    private var opposite: ColorScheme { mode == .light ? .dark : .light }

    var body: some View {
        let day = item.resolve(.light, finish)
        let night = item.resolve(.dark, finish)
        GeometryReader { space in
            let scale = max(0, min(space.size.width / 360, space.size.height / 480, 0.76))
            let width = 360 * scale
            let height = 480 * scale
            if let fixed = item.fixedScheme {
                scene(fixed == .dark ? night : day, fixed, scale)
                    .clipShape(RoundedRectangle(cornerRadius: day.radii.sheet * scale))
                    .frame(width: space.size.width, height: space.size.height)
            } else {
                ComparisonReveal(
                    share: drag ?? start,
                    width: width, height: height, scale: scale, theme: day,
                    dark: scene(night, .dark, scale), light: scene(day, .light, scale)
                )
                .animation(reduceMotion ? nil : .easeInOut(duration: day.motion.slow), value: mode)
                .animation(drag == nil && !reduceMotion ? .easeInOut(duration: day.motion.slow) : nil,
                           value: drag == nil)
                .contentShape(Rectangle())
                .gesture(gesture(width: width))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Theme appearance")
                .accessibilityValue(mode == .light ? "Light" : "Dark")
                .accessibilityHint("Double tap to switch, or adjust to choose an appearance.")
                .accessibilityAction { mode = opposite }
                .accessibilityAdjustableAction { adjustment in
                    switch adjustment {
                    case .increment: mode = .light
                    case .decrement: mode = .dark
                    @unknown default: break
                    }
                }
                .sensoryFeedback(.selection, trigger: mode)
                .environment(\.layoutDirection, .leftToRight)
                .frame(width: space.size.width, height: space.size.height)
            }
        }
    }

    private func gesture(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 8)
            .updating($drag) { value, state, _ in
                guard width > 0, abs(value.translation.width) > abs(value.translation.height) else { return }
                state = min(1, max(0, start + value.translation.width / width))
            }
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                guard width > 0, abs(dx) > abs(dy) else { return }
                mode = ThemeSnapRule.selectsLight(
                    share: start + dx / width, velocity: value.velocity.width,
                    travel: dx, startedLight: mode == .light
                ) ? .light : .dark
            }
    }

    private func scene(_ theme: Theme, _ mode: ColorScheme, _ scale: CGFloat) -> some View {
        preview(theme)
            .foregroundStyle(theme.colors.textPrimary)
            .tint(theme.colors.accentPrimary)
            .dynamicTypeSize(.large)
            .frame(width: 360, height: 480)
            .background { theme.colors.background }
            .environment(\.colorScheme, mode)
            .environment(\.layoutDirection, direction)
            .scaleEffect(scale)
            .frame(width: 360 * scale, height: 480 * scale)
            .allowsHitTesting(false)
    }
}

/// Keep the divider aligned with the mask throughout the snap.
private struct ComparisonReveal<Dark: View, Light: View>: View, Animatable {
    nonisolated var share: CGFloat
    let width: CGFloat
    let height: CGFloat
    let scale: CGFloat
    let theme: Theme
    let dark: Dark
    let light: Light

    nonisolated var animatableData: CGFloat {
        get { share }
        set { share = newValue }
    }

    var body: some View {
        let paper = Theme.resolve(preset: .forest, scheme: .light).colors
        let shape = RoundedRectangle(cornerRadius: theme.radii.sheet * scale, style: .continuous)
        let x = width * share
        ZStack(alignment: .leading) {
            dark
            light.mask(alignment: .leading) { Rectangle().frame(width: x) }
            Rectangle().fill(paper.background).frame(width: 2, height: height)
                .shadow(color: paper.textPrimary.opacity(0.35), radius: 1)
                .opacity(min(1, max(0, min(x, width - x))))
                .position(x: x, y: height / 2)
        }
        .frame(width: width, height: height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(paper.textPrimary.opacity(0.14)))
        .shadow(color: paper.textPrimary.opacity(0.14), radius: theme.spacing.l, y: theme.spacing.xs)
    }
}
#endif
