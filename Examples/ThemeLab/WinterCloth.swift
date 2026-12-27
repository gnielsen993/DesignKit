import DesignKit
import SwiftUI

/// Draw at the size of the tile or scene. Keep pattern contrast low under the chart.
struct WinterCloth: View {
    let theme: Theme
    let pattern: LabChoice.Pattern
    @Environment(\.colorScheme) private var mode

    var body: some View {
        let c = theme.colors
        let red = PresetCatalog.theme(for: .maroon).anchors(for: mode).accent
        let pine = PresetCatalog.theme(for: .mintChip).anchors(for: mode).accent
        let gold = PresetCatalog.theme(for: .lemonade).anchors(for: .light).background
        Canvas { context, size in
            let unit = size.width / 3.7
            func thread(_ a: CGPoint, _ b: CGPoint, _ ink: Color, _ width: CGFloat) {
                var line = Path()
                line.move(to: a)
                line.addLine(to: b)
                context.stroke(line, with: .color(ink), lineWidth: width)
            }
            switch pattern {
            case .plaid:
                for i in 0...7 {
                    let pos = CGFloat(i) * unit
                    func band(_ offset: CGFloat, _ width: CGFloat, _ color: Color) {
                        let t = pos + offset * unit
                        thread(CGPoint(x: t, y: 0), CGPoint(x: t, y: size.height), color, unit * width)
                        thread(CGPoint(x: 0, y: t), CGPoint(x: size.width, y: t), color, unit * width)
                    }
                    band(0.33, 0.32, pine.opacity(0.20))
                    band(0.33, 0.15, c.background.opacity(0.44))
                    band(0.76, 0.067, red.opacity(0.46))
                    band(0.86, 0.018, red.opacity(0.46))
                    band(0.33, 0.023, gold.opacity(0.65))
                }
            case .knit:
                let pitch = size.width / 36
                for row in 0...48 {
                    let y = CGFloat(row) * pitch
                    for col in 0...36 {
                        let x = CGFloat(col) * pitch
                        let diamond = abs(col % 8 - 4) + abs(row % 12 - 6)
                        let bright = diamond == 3 || diamond == 0 || row % 12 == 0
                        let yarn = bright ? c.textPrimary.opacity(0.38) : red.opacity(0.15)
                        for direction in [-1.0, 1.0] {
                            thread(CGPoint(x: x + direction * pitch * 0.32, y: y),
                                   CGPoint(x: x, y: y + pitch * 0.66), yarn, pitch * 0.18)
                        }
                    }
                }
            case .ribbon:
                for i in -3...6 {
                    let x = CGFloat(i) * 1.6 * unit
                    for (offset, weight) in [(0.0, 0.32), (0.26, 0.035), (-0.26, 0.035)] {
                        let start = x + offset * unit
                        thread(CGPoint(x: start, y: 0), CGPoint(x: start + size.height, y: size.height),
                               c.accentPrimary.opacity(weight > 0.1 ? 0.12 : 0.32), unit * weight)
                    }
                }
            default: break
            }
        }
        .mask {
            GeometryReader { space in
                RadialGradient(colors: [c.background.opacity(0.12), c.background.opacity(0.32), c.background],
                               center: UnitPoint(x: 0.4, y: 0.44), startRadius: 0,
                               endRadius: space.size.width * 0.64)
            }
        }
    }
}
