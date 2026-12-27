import SwiftUI
import DesignKit

/// A single illustrated Progress snapshot, never a live training record.
struct StackSample: View {
    let theme: Theme
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }

    var body: some View {
        VStack(alignment: .leading, spacing: s.l) {
            HStack {
                Text("Progress").font(.custom("Iowan Old Style", size: 30))
                Spacer()
                Image(systemName: "person.crop.circle.fill").font(.title2)
            }
            DKRule(theme: theme)
            Text("STRENGTH · LAST 8 WEEKS").font(.caption.bold()).tracking(1)
            Text("+14%").font(.custom("Iowan Old Style", size: 68))
            Canvas { context, size in
                let values = [0.06, 0.06, 0.12, 0.15, 0.23, 0.24, 0.27, 0.33, 0.34, 0.49, 0.50, 0.55, 0.57, 0.61, 0.92, 0.96]
                var line = Path()
                for (i, value) in values.enumerated() {
                    let point = CGPoint(x: CGFloat(i) / CGFloat(values.count - 1) * size.width,
                                        y: size.height * (1 - value))
                    if i == 0 { line.move(to: point) } else { line.addLine(to: point) }
                }
                let color = c.accentPrimary
                context.stroke(line, with: .color(color), lineWidth: 3)
                line.addLine(to: CGPoint(x: size.width, y: size.height))
                line.addLine(to: CGPoint(x: 0, y: size.height))
                context.fill(line, with: .linearGradient(Gradient(colors: [color.opacity(0.28), color.opacity(0)]),
                                                         startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
            }.frame(height: 120)
            HStack(spacing: s.m) {
                Image(systemName: "checkmark.seal.fill").font(.largeTitle).foregroundStyle(c.accentPrimary)
                VStack(alignment: .leading, spacing: s.xs) {
                    Text("Weekly goal reached").font(.headline)
                    Text("4 of 4 workouts").font(.subheadline).foregroundStyle(c.textSecondary)
                }
                Spacer()
            }.padding(s.l).dkSurface(.focus, theme: theme)
        }.padding(s.xl)
    }
}
