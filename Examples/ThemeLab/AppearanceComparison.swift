import SwiftUI
import DesignKit

/// Both samples keep the same layout. Only the mask and grip travel.
struct AppearanceComparison<Sample: View>: View {
    let item: LabChoice
    let finish: SurfaceFinish
    @ViewBuilder let preview: (Theme) -> Sample
    @State private var lightShare: CGFloat = 0.5
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        let day = item.resolve(.light, finish)
        let night = item.resolve(.dark, finish)
        let paper = Theme.resolve(preset: .forest, scheme: .light).colors
        let s = day.spacing
        GeometryReader { space in
            let reach: CGFloat = 22
            let scale = max(0, min((space.size.width - 2 * reach) / 360, space.size.height / 480, 0.76))
            let width = 360 * scale
            let height = 480 * scale
            let x = width * lightShare
            let shape = RoundedRectangle(cornerRadius: day.radii.sheet * scale, style: .continuous)
            ZStack {
                scene(night, .dark, scale)
                scene(day, .light, scale)
                    .mask {
                        Path { path in
                            path.addRect(CGRect(x: 0, y: 0, width: x, height: height))
                        }.fill(style: FillStyle(antialiased: false))
                    }
            }
            .clipShape(shape)
            .overlay(shape.strokeBorder(paper.textPrimary.opacity(0.14)))
            .shadow(color: paper.textPrimary.opacity(0.14), radius: s.l, y: s.xs)
            .overlay {
                if lightShare > 0 && lightShare < 1 {
                    Rectangle().fill(paper.background).frame(width: 2)
                        .shadow(color: paper.textPrimary.opacity(0.35), radius: 1)
                        .position(x: x, y: height / 2)
                }
                Image(systemName: "chevron.left.chevron.right")
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundStyle(paper.textPrimary)
                    .frame(width: 32, height: 32)
                    .background(paper.background, in: Circle())
                    .overlay(Circle().strokeBorder(paper.textPrimary.opacity(0.14)))
                    .shadow(color: paper.textPrimary.opacity(0.22), radius: s.xs, y: 1)
                    .position(x: x, y: height * 0.51)
            }
            .padding(.horizontal, reach)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                guard width > 0 else { return }
                lightShare = min(1, max(0, (value.location.x - reach) / width))
            })
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Compare light and dark")
            .accessibilityValue("\(percent) percent light, \(100 - percent) percent dark")
            .accessibilityHint("Adjust to reveal either appearance. Your display setting stays the same.")
            .accessibilityAdjustableAction { adjustment in
                switch adjustment {
                case .increment: lightShare = min(1, lightShare + 0.25)
                case .decrement: lightShare = max(0, lightShare - 0.25)
                @unknown default: break
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            .frame(width: space.size.width, height: space.size.height)
        }
    }

    private var percent: Int { Int((lightShare * 100).rounded()) }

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
