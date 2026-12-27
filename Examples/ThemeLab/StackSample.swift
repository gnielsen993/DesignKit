import SwiftUI
import DesignKit

/// Navigation stays inside the sample. Nothing opens a real workout.
struct StackSample: View {
    enum Page: String, CaseIterable {
        case home = "Home", train = "Train", progress = "Progress"
        var symbol: String {
            switch self {
            case .home: "house.fill"
            case .train: "figure.strengthtraining.traditional"
            case .progress: "chart.xyaxis.line"
            }
        }
    }

    let theme: Theme
    @State private var page = Page.train
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }
    private var serif: Font { .custom("Iowan Old Style", size: 20, relativeTo: .title3) }

    var body: some View {
        VStack(spacing: s.xs) {
            ScrollView {
                Group {
                    switch page {
                    case .train: Workout(theme: theme)
                    case .home: home
                    case .progress: progress
                    }
                }
                .padding(.horizontal, s.l)
                .padding(.vertical, s.s)
                .allowsHitTesting(false)
            }
            .scrollBounceBehavior(.basedOnSize)
            .id(page)
            HStack(spacing: 0) {
                ForEach(Page.allCases, id: \.self) { item in
                    let selected = item == page
                    Button { page = item } label: {
                        VStack(spacing: s.xs) {
                            Image(systemName: item.symbol).font(.headline)
                            Text(item.rawValue).font(.caption2.weight(.medium))
                        }
                        .foregroundStyle(selected ? c.accentPrimary : c.textPrimary)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(c.textPrimary.opacity(selected ? 0.08 : 0), in: Capsule())
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.rawValue)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(s.xs)
            .background(.regularMaterial, in: Capsule())
            .overlay(Capsule().strokeBorder(c.textPrimary.opacity(0.1)))
            .padding(.horizontal, s.xxl)
            .padding(.bottom, s.s)
        }.foregroundStyle(c.textPrimary)
    }

    private func heading(_ name: String) -> some View {
        HStack {
            Text(name).font(.custom("Iowan Old Style", size: 26, relativeTo: .title))
            Spacer()
            Image(systemName: "person.crop.circle.fill").font(.title2)
        }
    }

    private var home: some View {
        VStack(alignment: .leading, spacing: s.l) {
            heading("Stack")
            HStack {
                ForEach(0..<7) { i in
                    let trained = [1, 3, 5, 6].contains(i)
                    VStack(spacing: s.s) {
                        Text(["W","T","F","S","S","M","T"][i]).font(.caption)
                        Image(systemName: trained ? "checkmark.circle.fill" : "circle.fill")
                            .font(.title2).scaleEffect(trained ? 1 : 0.2)
                            .foregroundStyle(trained ? c.accentPrimary : c.textSecondary)
                    }.frame(maxWidth: .infinity)
                }
            }
            VStack(spacing: s.xl) {
                HStack {
                    Image(systemName: "checkmark.seal.fill").font(.title).foregroundStyle(c.accentPrimary)
                    VStack(alignment: .leading, spacing: s.xs) {
                        Text("Weekly goal reached").font(.caption.bold())
                        Text("4 of 4 workouts this week").font(serif)
                        Text("Push · 4,945 lbs moved").font(.caption).foregroundStyle(c.textSecondary)
                    }
                    Spacer()
                }
                Text("Start another").font(.headline).foregroundStyle(c.accentPrimary)
            }.padding(s.l).dkSurface(.focus, theme: theme)
            HStack {
                Image(systemName: "figure.strengthtraining.traditional").foregroundStyle(c.accentPrimary)
                VStack(alignment: .leading) {
                    Text("Test your squat 1RM").font(.headline)
                    Text("Not tested yet").font(.caption).foregroundStyle(c.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
            }
            DKRule(theme: theme)
            Text("Coverage").font(serif)
            ForEach(["Back", "Shoulders", "Chest"], id: \.self) { name in
                HStack {
                    Text(name)
                    Spacer()
                    Text(name == "Back" ? "3/12" : name == "Chest" ? "16/10" : "9/10")
                        .foregroundStyle(name == "Chest" ? c.success : c.warning)
                }.font(.subheadline)
            }
        }
    }

    private var progress: some View {
        VStack(alignment: .leading, spacing: s.m) {
            heading("Progress")
            HStack(spacing: s.l) {
                Text("Overview").padding(.vertical, s.s)
                    .overlay(alignment: .bottom) { Rectangle().fill(c.accentPrimary).frame(height: 2) }
                Group { Text("Strength"); Text("Body"); Text("Journal") }.foregroundStyle(c.textSecondary)
            }.font(.subheadline)
            Text("STRENGTH · LAST 8 WEEKS").font(.caption2.bold()).tracking(1)
            HStack(alignment: .bottom) {
                Text("+14%").font(.custom("Iowan Old Style", size: 56, relativeTo: .largeTitle))
                Text("Average of 19 lifts, by estimated 1RM").font(.caption).foregroundStyle(c.textSecondary)
            }
            Canvas { context, size in
                let values = [0.06, 0.06, 0.12, 0.15, 0.23, 0.24, 0.27, 0.33, 0.34, 0.49, 0.50, 0.55, 0.57, 0.61, 0.92, 0.96]
                var line = Path()
                for (i, value) in values.enumerated() {
                    let point = CGPoint(x: CGFloat(i) / CGFloat(values.count - 1) * size.width,
                                        y: size.height * (1 - value))
                    if i == 0 { line.move(to: point) } else { line.addLine(to: point) }
                }
                let color = c.accentPrimary
                context.stroke(line, with: .color(color), lineWidth: 2)
                line.addLine(to: CGPoint(x: size.width, y: size.height))
                line.addLine(to: CGPoint(x: 0, y: size.height))
                context.fill(line, with: .linearGradient(Gradient(colors: [color.opacity(0.28), color.opacity(0)]),
                                                         startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
            }.frame(height: 96)
            Text("You’re getting stronger. Up 14% in 8 weeks, led by core.").font(serif)
            Text("This week’s check-in · 3 things ›").foregroundStyle(c.accentPrimary)
            DKRule(theme: theme)
            Text("32 workouts     32 days trained").font(.subheadline)
        }
    }
}
