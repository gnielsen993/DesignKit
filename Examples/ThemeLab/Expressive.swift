import DesignKit
import SwiftUI

extension LabChoice {
    static let expressiveReview: [Collection] = {
        let gold = PresetCatalog.theme(for: .lemonade)
        let rose = PresetCatalog.theme(for: .barbie)
        let violet = PresetCatalog.theme(for: .lavender)
        let ocean = PresetCatalog.theme(for: .poolside)
        let mint = PresetCatalog.theme(for: .mintChip)
        let coral = PresetCatalog.theme(for: .coral)
        let ink = PresetCatalog.theme(for: .midnight)
        let sun = LabChoice(base: .barbie, name: "Sunfall", pattern: .hills, light: ThemeColorOverrides(
            background: blend(gold.light.background, rose.light.background, 0.42),
            surface: blend(gold.light.surface, rose.light.surface, 0.48),
            textSecondary: blend(rose.light.textPrimary, rose.light.background, 0.20),
            accentPrimary: blend(rose.light.accent, violet.light.textPrimary, 0.35)
        ), dark: ThemeColorOverrides(
            background: blend(rose.dark.background, violet.dark.background, 0.52),
            surface: blend(rose.dark.surface, violet.dark.surface, 0.38),
            textSecondary: rose.dark.textPrimary, accentPrimary: gold.light.background
        ))
        let silk = LabChoice(base: .lavender, name: "Polar Silk", pattern: .aurora, light: ThemeColorOverrides(
            background: blend(violet.dark.accent, mint.light.surface, 0.36),
            surface: blend(violet.light.surface, mint.light.surface, 0.42),
            textSecondary: blend(violet.light.textPrimary, violet.light.background, 0.18),
            accentPrimary: blend(ocean.light.textPrimary, mint.light.accent, 0.55)
        ), dark: ThemeColorOverrides(
            background: blend(ink.dark.background, violet.light.accent, 0.23),
            surface: blend(ink.dark.surface, violet.light.accent, 0.26),
            accentPrimary: mint.dark.accent
        ))
        let pond = LabChoice(base: .arctic, name: "Koi Pond", pattern: .koi, light: ThemeColorOverrides(
            background: blend(ocean.light.surface, mint.light.accent, 0.22),
            surface: mint.light.surface, textSecondary: ocean.light.textPrimary,
            accentPrimary: blend(coral.light.accent, coral.light.textPrimary, 0.55)
        ), dark: ThemeColorOverrides(
            background: blend(ink.dark.background, ocean.dark.background, 0.61),
            surface: blend(ink.dark.surface, ocean.dark.surface, 0.50),
            accentPrimary: coral.dark.accent
        ))
        let scenes = [starOrchard, sun, silk, pond]
        return [
            Collection(title: "Expressive", choices: scenes),
            Collection(title: "Without artwork", choices: scenes.map { item in
                var plain = item
                plain.pattern = .solid
                plain.name = item.displayName + " Plain"
                return plain
            })
        ]
    }()
}

struct ExpressiveGround: View {
    let theme: Theme
    let pattern: LabChoice.Pattern
    @Environment(\.colorScheme) private var mode

    var body: some View {
        let night = mode == .dark
        let gold = PresetCatalog.theme(for: .lemonade).light.background
        let pink = PresetCatalog.theme(for: .barbie).light.background
        let mint = PresetCatalog.theme(for: .mintChip).light.background
        let coral = PresetCatalog.theme(for: .coral).light.accent
        let ivory = PresetCatalog.theme(for: .cream).light.surface
        let plum = PresetCatalog.theme(for: .barbie).dark.background
        Canvas { context, size in
            let w = size.width, h = size.height
            func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x*w, y: y*h) }
            func disk(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> Path {
                let r = radius * min(w,h)
                return Path(ellipseIn: CGRect(x: x*w-r, y: y*h-r, width: 2*r, height: 2*r))
            }
            switch pattern {
            case .hills:
                let sky = Gradient(colors: [pink.opacity(0.28), coral.opacity(0.20), gold.opacity(0.05)])
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(sky, startPoint: .zero, endPoint: p(0,0.8)))
                for r: CGFloat in [0.19, 0.145, 0.105] {
                    context.fill(disk(0.78,0.32,r), with: .color((night ? gold : ivory).opacity(r == 0.105 ? 0.87 : 0.16)))
                }
                for i in 0..<3 {
                    let y = CGFloat(i)*0.085
                    var ridge = Path()
                    ridge.move(to: p(0,0.32+y))
                    ridge.addCurve(to: p(1,0.30+y), control1: p(0.35,0.37+y), control2: p(0.48,0.61-y*0.3))
                    ridge.addLine(to: p(1,1))
                    ridge.addLine(to: p(0,1))
                    ridge.closeSubpath()
                    context.fill(ridge, with: .color(night ? plum.opacity(0.35) : coral.opacity(0.14)))
                }
            case .aurora:
                for i in 0..<3 {
                    let offset = CGFloat(i)*0.105
                    var light = Path()
                    light.move(to: p(0,0.71-offset))
                    light.addCurve(to: p(1,0.28-offset), control1: p(0.69,0.15-offset), control2: p(0.52,0.68-offset))
                    light.addLine(to: p(1,0))
                    light.addLine(to: .zero)
                    light.closeSubpath()
                    let curtain = Gradient(colors: [mint.opacity(0), mint.opacity(night ? 0.19 : 0.50), pink.opacity(0.09)])
                    context.fill(light, with: .linearGradient(curtain, startPoint: p(0.42,0.19-offset), endPoint: p(0.66,0.58-offset)))
                }
            case .koi:
                for r: CGFloat in [0.13,0.16,0.23] {
                    context.stroke(disk(0.77,0.33,r), with: .color(theme.colors.accentPrimary.opacity(0.19)), lineWidth: w*0.003)
                }
                context.translateBy(x: w*0.77, y: h*0.33)
                let scale = min(w,h)*0.0011
                context.scaleBy(x: scale, y: scale)
                Self.fish(in: context, body: ivory, spot: coral, eye: plum)
                context.rotate(by: .degrees(180))
                context.scaleBy(x: 0.84,y: 0.84)
                Self.fish(in: context, body: coral, spot: ivory, eye: plum)
            default: break
            }
        }
    }

    private static func fish(in context: GraphicsContext, body: Color, spot: Color, eye: Color) {
        func p(_ x: CGFloat,_ y: CGFloat) -> CGPoint { CGPoint(x: x,y: y) }
        var flank = Path()
        flank.move(to: p(-20,-70))
        flank.addCurve(to: p(-48,60), control1: p(-94,-72), control2: p(-92,19))
        flank.addCurve(to: p(-20,-70), control1: p(-83,-24), control2: p(27,-36))
        var tail = Path()
        tail.move(to: p(-53,51))
        tail.addQuadCurve(to: p(-4,80), control: p(-48,75))
        tail.addLine(to: p(-29,66))
        tail.addLine(to: p(-17,49))
        tail.closeSubpath()
        context.fill(tail, with: .color(body.opacity(0.82)))
        context.fill(flank, with: .color(body))
        var scales = context
        scales.clip(to: flank)
        for rect in [CGRect(x:-44,y:-70,width:29,height:31), CGRect(x:-83,y:-30,width:28,height:32)] {
            scales.fill(Path(ellipseIn: rect), with: .color(spot))
        }
        context.fill(Path(ellipseIn: CGRect(x:-22,y:-56,width:5,height:5)), with: .color(eye))
    }
}
