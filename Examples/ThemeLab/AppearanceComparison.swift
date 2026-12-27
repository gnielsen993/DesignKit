import SwiftUI
import DesignKit

/// The mask and handle travel together. The bound selection is always an endpoint.
struct AppearanceComparison<Sample: View>: View {
    let item: LabChoice
    let finish: SurfaceFinish
    @Binding var mode: ColorScheme
    @ViewBuilder let preview: (Theme) -> Sample
    @GestureState private var drag: CGFloat?
    @Environment(\.layoutDirection) private var direction
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var start: CGFloat { mode == .light ? 1 : 0 }
    private var opposite: ColorScheme { mode == .light ? .dark : .light }
    private let reach: CGFloat = 30

    var body: some View {
        let day = item.resolve(.light, finish)
        let night = item.resolve(.dark, finish)
        let paper = Theme.resolve(preset: .forest, scheme: .light).colors
        let s = day.spacing
        GeometryReader { space in
            let scale = max(0, min((space.size.width - 2 * reach) / 360, space.size.height / 480, 0.76))
            let width = 360 * scale
            let height = 480 * scale
            let x = width * (drag ?? start)
            let shape = RoundedRectangle(cornerRadius: day.radii.sheet * scale, style: .continuous)
            ZStack(alignment: .leading) {
                scene(night, .dark, scale)
                scene(day, .light, scale)
                    .mask(alignment: .leading) { Rectangle().frame(width: x) }
            }
            .clipShape(shape)
            .overlay(shape.strokeBorder(paper.textPrimary.opacity(0.14)))
            .shadow(color: paper.textPrimary.opacity(0.14), radius: s.l, y: s.xs)
            .overlay {
                Rectangle().fill(paper.background).frame(width: 2)
                    .shadow(color: paper.textPrimary.opacity(0.35), radius: 1)
                    .opacity(drag == nil ? 0 : 1)
                    .position(x: x, y: height / 2)
                AppearanceGrip(share: drag ?? start, pressed: drag != nil, motion: day.motion, gap: s.xs)
                    .position(x: x, y: height / 2)
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: day.motion.slow), value: mode)
            .animation(drag == nil && !reduceMotion ? .easeInOut(duration: day.motion.slow) : nil,
                       value: drag == nil)
            .padding(.horizontal, reach)
            .contentShape(Rectangle())
            .gesture(gesture(width: width, height: height))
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

    private func gesture(width: CGFloat, height: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($drag) { value, state, _ in
                guard width > 0, abs(value.translation.width) > abs(value.translation.height) else { return }
                state = min(1, max(0, start + value.translation.width / width))
            }
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                guard width > 0 else { return }
                if hypot(dx, dy) < 8 {
                    if abs(value.startLocation.x - reach - width * start) <= reach,
                       abs(value.startLocation.y - height / 2) <= reach {
                        mode = opposite
                    }
                } else if abs(dx) > abs(dy) {
                    mode = SnapRule.selectsLight(share: start + dx / width, velocity: value.velocity.width,
                                                 travel: dx, startedLight: mode == .light) ? .light : .dark
                }
            }
    }

    private func scene(_ theme: Theme, _ mode: ColorScheme, _ scale: CGFloat) -> some View {
        preview(theme)
            .foregroundStyle(theme.colors.textPrimary)
            .tint(theme.colors.accentPrimary)
            .dynamicTypeSize(.large)
            .frame(width: 360, height: 480)
            .background { LabGround(theme: theme, pattern: item.pattern) }
            .environment(\.colorScheme, mode)
            .environment(\.layoutDirection, direction)
            .scaleEffect(scale)
            .frame(width: 360 * scale, height: 480 * scale)
            .allowsHitTesting(false)
    }
}

private struct AppearanceGrip: View {
    let share: CGFloat
    let pressed: Bool
    let motion: MotionTokens
    let gap: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let paper = Theme.resolve(preset: .forest, scheme: .light).colors
        let light = share >= 0.5
        let moon = ProcessInfo.processInfo.arguments.contains("destination") ? light : !light
        HStack(spacing: gap) {
            if light { arrow("chevron.left") }
            Image(systemName: moon ? "moon.fill" : "sun.max.fill")
                .font(.title3.weight(.semibold))
                .frame(width: 23)
                .contentTransition(reduceMotion ? .identity : .symbolEffect(.replace))
            if !light { arrow("chevron.right") }
        }
        .foregroundStyle(light ? paper.background : paper.textPrimary)
        .frame(width: 56, height: 40)
        .background(light ? paper.textPrimary : paper.background, in: Capsule())
        .overlay(Capsule().strokeBorder(paper.background.opacity(0.45)))
        .shadow(color: paper.textPrimary.opacity(0.25), radius: gap, y: 2)
        .animation(reduceMotion ? nil : .easeInOut(duration: motion.normal), value: light)
        .scaleEffect(pressed && !reduceMotion ? 1.08 : 1)
        .animation(reduceMotion ? nil : .smooth(duration: motion.fast), value: pressed)
    }

    private func arrow(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.caption.weight(.bold))
            .opacity(pressed ? 0.45 : 0.8)
            .transition(.opacity)
    }
}
