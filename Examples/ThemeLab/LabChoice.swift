import SwiftUI
import DesignKit

/// Experimental choices stay outside the shipping catalog and backup format.
struct LabChoice: Identifiable {
    let base: ThemePreset
    var name: String?
    var customID: UUID?
    var pattern = Pattern.solid
    var light = ThemeColorOverrides()
    var dark = ThemeColorOverrides()

    var id: String { customID?.uuidString ?? name ?? base.id }
    var displayName: String { name ?? base.displayName }

    func resolve(_ mode: ColorScheme, _ finish: SurfaceFinish) -> Theme {
        Theme.resolve(preset: base, scheme: mode,
                      overrides: ThemeOverrides(colors: mode == .dark ? dark : light), finish: finish)
    }

    enum Pattern: String, CaseIterable {
        case solid = "Solid", contour = "Contour", sky = "Stars", silk = "Silk"
        case hills = "Hills", aurora = "Aurora", koi = "Koi"
        case plaid = "Plaid", knit = "Knit", ribbon = "Ribbon"
    }

    static let apricotHaze = study("Apricot Haze", .barbie, .lemonade, .barbie)
    static let meadowLight = study("Meadow Light", .lemonade, .mintChip, .mintChip)

    static let studies: [LabChoice] = [
        apricotHaze,
        meadowLight,
        study("Glacial Run", .mintChip, .poolside, .poolside, .contour),
        study("Pearl Veil", .lavender, .sakura, .barbie, .silk)
    ]

    static func study(_ name: String, _ base: ThemePreset, _ tint: ThemePreset,
                              _ ink: ThemePreset, _ pattern: Pattern = .solid) -> LabChoice {
        func colors(_ mode: ColorScheme) -> ThemeColorOverrides {
            let a = PresetCatalog.theme(for: base).anchors(for: mode)
            let b = PresetCatalog.theme(for: tint).anchors(for: mode)
            let accent = PresetCatalog.theme(for: ink).anchors(for: mode).accent
            return ThemeColorOverrides(background: blend(a.background, b.background, 0.4),
                                       surface: blend(a.surface, b.surface, 0.35),
                                       textPrimary: a.textPrimary, accentPrimary: accent)
        }
        return LabChoice(base: base, name: name, pattern: pattern, light: colors(.light), dark: colors(.dark))
    }

    static func blend(_ a: Color, _ b: Color, _ fraction: CGFloat) -> Color {
        func channels(_ color: Color) -> [CGFloat] {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
            UIColor(color).getRed(&r, green: &g, blue: &b, alpha: nil)
            return [r, g, b]
        }
        let rgb = zip(channels(a), channels(b)).map { $0 * (1 - fraction) + $1 * fraction }
        return Color(red: rgb[0], green: rgb[1], blue: rgb[2])
    }
}

struct LabGround: View {
    let theme: Theme
    let pattern: LabChoice.Pattern
    @Environment(\.colorScheme) private var mode
    @Environment(\.accessibilityReduceTransparency) private var reduce
    private var c: ThemeColors { theme.colors }

    var body: some View {
        ZStack {
            c.background
            if !reduce {
                switch pattern {
                case .plaid, .knit, .ribbon:
                    WinterCloth(theme: theme, pattern: pattern)
                case .hills, .aurora, .koi:
                    ExpressiveGround(theme: theme, pattern: pattern)
                case .solid: EmptyView()
                case .contour:
                    Canvas { context, size in
                        for i in 0..<27 {
                            let x = size.width * (0.18 + CGFloat(i) * 0.055)
                            var path = Path()
                            path.move(to: CGPoint(x: x, y: 0))
                            path.addCurve(to: CGPoint(x: x - size.width * 0.52, y: size.height),
                                          control1: CGPoint(x: x + size.width * 0.65, y: size.height * 0.45),
                                          control2: CGPoint(x: x - size.width, y: size.height * 0.44))
                            context.stroke(path, with: .color(c.accentPrimary.opacity(i % 5 == 0 ? 0.31 : 0.16)),
                                           lineWidth: size.width * 0.004)
                        }
                    }
                    .mask(LinearGradient(colors: [c.background.opacity(0.15), c.background],
                                         startPoint: .leading, endPoint: .trailing))
                case .sky:
                    LinearGradient(colors: [c.accentPrimary.opacity(0.22), c.background, c.surface],
                                   startPoint: .topTrailing, endPoint: .bottomLeading)
                    Canvas { context, size in
                        for i in 1...84 {
                            let x = size.width * CGFloat((i * 67) % 97) / 97
                            let y = size.height * CGFloat((i * i * 7) % 173) / 173
                            // Reserve the brightest stars for the open sky beside the figure.
                            let nearEdge = x > size.width * 0.64 && y < size.height * 0.43
                            let clearSky = nearEdge || x < size.width * 0.035
                            let r = size.width * (nearEdge && i % 3 == 0 ? 0.017 : 0.003)
                            var star = Path()
                            star.move(to: CGPoint(x: x, y: y - r))
                            for (dx, dy) in [(0.2,-0.2),(0.8,0),(0.2,0.2),(0,1),(-0.2,0.2),(-0.8,0),(-0.2,-0.2)] {
                                star.addLine(to: CGPoint(x: x + dx * r, y: y + dy * r))
                            }
                            context.fill(star, with: .color(c.accentPrimary.opacity(clearSky ? 0.58 : 0.18)))
                        }
                    }
                case .silk:
                    let aqua = PresetCatalog.theme(for: .poolside).anchors(for: .light).background
                    let pink = PresetCatalog.theme(for: .barbie).anchors(for: .light).background
                    LinearGradient(colors: [aqua, c.surface, pink, c.background, aqua, c.surface, pink],
                                   startPoint: .topLeading, endPoint: .bottomTrailing).opacity(mode == .dark ? 0.22 : 0.55)
                    Ellipse().stroke(c.surface.opacity(0.55), lineWidth: theme.spacing.s)
                        .scaleEffect(x: 1.6, y: 0.72).rotationEffect(.degrees(-35))
                        .blur(radius: theme.spacing.xs)
                }
            }
        }.clipped().accessibilityHidden(true)
    }
}
