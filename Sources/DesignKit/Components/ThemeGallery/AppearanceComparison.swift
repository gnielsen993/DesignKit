#if os(iOS)
import SwiftUI

/// The mask and handle travel together. The bound selection is always an endpoint.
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
    private let reach: CGFloat = 30

    var body: some View {
        let day = item.resolve(.light, finish)
        let night = item.resolve(.dark, finish)
        GeometryReader { space in
            let scale = max(0, min((space.size.width - 2 * reach) / 360, space.size.height / 480, 0.76))
            let width = 360 * scale
            let height = 480 * scale
            if let fixed = item.fixedScheme {
                scene(fixed == .dark ? night : day, fixed, scale)
                    .clipShape(RoundedRectangle(cornerRadius: day.radii.sheet * scale))
                    .frame(width: space.size.width, height: space.size.height)
            } else {
                ComparisonReveal(
                    share: drag ?? start, pressed: drag != nil,
                    width: width, height: height, scale: scale, theme: day,
                    dark: scene(night, .dark, scale), light: scene(day, .light, scale)
                )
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
                    mode = ThemeSnapRule.selectsLight(share: start + dx / width, velocity: value.velocity.width,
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
            .background { theme.colors.background }
            .environment(\.colorScheme, mode)
            .environment(\.layoutDirection, direction)
            .scaleEffect(scale)
            .frame(width: 360 * scale, height: 480 * scale)
            .allowsHitTesting(false)
    }
}

/// Interpolate once. Independent mask and position animations can inherit
/// different release velocities, letting the grip outrun the reveal.
private struct ComparisonReveal<Dark: View, Light: View>: View, Animatable {
    nonisolated var share: CGFloat
    let pressed: Bool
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
        .overlay {
            AppearanceGrip(share: share, pressed: pressed, motion: theme.motion, gap: theme.spacing.xs)
                .position(x: x, y: height / 2)
        }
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
        Canvas { context, size in
            // Carry the preview wipe through the grip so the symbol always has contrast.
            face(context, size, fill: paper.textPrimary, ink: paper.background)
            context.clip(to: Path(CGRect(x: 0, y: 0, width: size.width * share, height: size.height)))
            face(context, size, fill: paper.background, ink: paper.textPrimary)
        }
        .frame(width: 56, height: 40)
        .clipShape(Capsule())
        .overlay(Capsule().strokeBorder(paper.background.opacity(0.5)))
        .overlay(Capsule().inset(by: 1).strokeBorder(paper.textPrimary.opacity(0.18)))
        .shadow(color: paper.textPrimary.opacity(0.25), radius: gap, y: 2)
        .scaleEffect(pressed && !reduceMotion ? 1.08 : 1)
        .animation(reduceMotion ? nil : .smooth(duration: motion.fast), value: pressed)
    }

    private func face(_ original: GraphicsContext, _ size: CGSize, fill: Color, ink: Color) {
        var context = original
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(fill))
        let side = 1 - 2 * share
        let phase = share
        context.translateBy(x: size.width / 2, y: size.height / 2)

        // Retract the chevron before it crosses the disc, then extend it on the other side.
        let extent = min(1, abs(side) * 1.7)
        var arrow = context
        arrow.translateBy(x: 15 * side, y: 0)
        arrow.scaleBy(x: side < 0 ? -extent : extent, y: extent)
        var path = Path()
        path.move(to: CGPoint(x: -2, y: -4))
        path.addLine(to: CGPoint(x: 2, y: 0))
        path.addLine(to: CGPoint(x: -2, y: 4))
        arrow.stroke(path, with: .color(ink.opacity(0.8 * extent)),
                     style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))

        // Slide the shadow off a single disc as its rays grow.
        context.translateBy(x: -7 * side, y: 0)
        let radius = 9 - 3.6 * phase
        let disc = CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2)
        context.fill(Path(ellipseIn: disc), with: .color(ink))
        let offset = 4 + 7 * phase
        context.fill(Path(ellipseIn: disc.offsetBy(dx: offset, dy: -offset)), with: .color(fill))
        let rays = max(0, (phase - 0.35) / 0.65)
        if rays > 0 {
            var ray = Path()
            ray.move(to: CGPoint(x: radius + 2.6, y: 0))
            ray.addLine(to: CGPoint(x: radius + 2.6 + 2 * rays, y: 0))
            for _ in 0..<8 {
                context.stroke(ray, with: .color(ink), style: StrokeStyle(lineWidth: 2 * rays, lineCap: .round))
                context.rotate(by: .degrees(45))
            }
        }
    }
}
#endif
