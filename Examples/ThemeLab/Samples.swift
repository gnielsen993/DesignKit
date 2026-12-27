import SwiftUI
import DesignKit

/// Read-only samples for the lab. Production hosts can supply their own views.
struct Workout: View {
    let theme: Theme
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }
    private var title: Font { .custom("Iowan Old Style", size: 20, relativeTo: .title3) }

    var body: some View {
        VStack(alignment: .leading, spacing: s.m) {
            HStack {
                VStack(alignment: .leading, spacing: s.xs) {
                    Text("Push").font(title)
                    Text("25:06   1/5 ›").font(.caption).foregroundStyle(c.textSecondary)
                }
                Spacer()
                Group { Text("Focus"); Text("Finish") }.foregroundStyle(c.accentPrimary)
            }
            VStack(spacing: 0) {
                HStack(spacing: s.m) {
                    Text("1  Incline Dumbbell Press")
                        .lineLimit(1)
                        .padding(.vertical, s.s)
                        .overlay(alignment: .bottom) { Rectangle().fill(c.accentPrimary).frame(height: 2) }
                        .layoutPriority(1)
                    Text("2  Overhead Press").foregroundStyle(c.textSecondary)
                        .lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "ellipsis")
                    Image(systemName: "plus").foregroundStyle(c.accentPrimary)
                }.font(.subheadline)
                DKRule(theme: theme)
            }
            HStack {
                Text("Weight × Reps  ⌄").padding(s.s).background(c.surfaceControl, in: Capsule())
                Spacer()
                Label("Warmup", systemImage: "flame").padding(s.s).background(c.surfaceControl, in: Capsule())
            }.font(.caption.weight(.medium))
            VStack(alignment: .leading, spacing: s.m) {
                HStack {
                    Text("Incline Dumbbell Press").font(title)
                    Spacer()
                    Text("Set 3 of 3").font(.caption).foregroundStyle(c.textSecondary)
                }
                Text("Last set  70 lbs × 8     First set goal  65 lbs × 10")
                    .font(.caption.weight(.medium)).foregroundStyle(c.textSecondary)
                HStack(spacing: s.s) {
                    field("70")
                    Text("lbs\nper hand").font(.caption2).fixedSize()
                    Text("×")
                    field("8")
                    Image(systemName: "checkmark").font(.title2.weight(.medium))
                        .foregroundStyle(c.background)
                        .frame(width: 48, height: 48).background(c.accentPrimary, in: Circle())
                }
                Label("Swipe the weight or reps to adjust.", systemImage: "hand.draw")
                    .font(.caption).foregroundStyle(c.accentPrimary)
                HStack {
                    Text("Why this target?  ⌃").fontWeight(.semibold)
                    Spacer()
                    Label("Convert", systemImage: "scalemass").foregroundStyle(c.accentPrimary)
                }.font(.caption)
                Text("You opened with 10 reps. A later set fell below 10. Aim for 10 on each set before adding weight.")
                    .font(.caption).foregroundStyle(c.textSecondary).fixedSize(horizontal: false, vertical: true)
            }.padding(s.l).dkSurface(.focus, theme: theme)
            HStack {
                Image(systemName: "chart.xyaxis.line").foregroundStyle(c.accentPrimary)
                Text("Previous session")
                Spacer()
                Image(systemName: "chevron.down").font(.caption)
            }.padding(.vertical, s.s)
            DKRule(theme: theme)
            HStack {
                Text("Logged sets").font(.headline)
                Spacer()
                Text("2 sets").foregroundStyle(c.textSecondary)
                Image(systemName: "chevron.down").font(.caption)
            }
        }.foregroundStyle(c.textPrimary)
    }

    private func field(_ value: String) -> some View {
        Text(value).font(.system(.largeTitle, design: .monospaced).weight(.medium))
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(c.surfaceControl, in: RoundedRectangle(cornerRadius: theme.radii.chip))
            .overlay(RoundedRectangle(cornerRadius: theme.radii.chip).strokeBorder(c.accentPrimary))
    }
}

struct Puzzle: View {
    let theme: Theme
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }
    private let mines: Set<Int> = [2, 7, 13, 21, 27, 35, 47, 50, 68, 73]
    private let flags: Set<Int> = [13, 27, 47]
    private let covered: Set<Int> = [0, 1, 3, 6, 8, 9, 16, 17, 18, 26, 36, 44, 45, 53, 54, 62, 63, 64, 70, 71, 72, 74, 75, 76, 77, 78, 79, 80]

    var body: some View {
        VStack(spacing: s.m) {
            HStack {
                Image(systemName: "chevron.left")
                Text("Minesweeper").font(.headline)
                Spacer()
                Image(systemName: "arrow.counterclockwise")
                Image(systemName: "ellipsis").padding(.leading, s.m)
            }
            HStack {
                Label("7", systemImage: "flag.fill")
                Spacer()
                Text("Easy").fontWeight(.medium)
                Spacer()
                Label("02:18", systemImage: "timer")
            }.font(.subheadline)
            Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                ForEach(0..<9) { row in
                    GridRow {
                        ForEach(0..<9) { col in cell(row * 9 + col) }
                    }
                }
            }.frame(maxWidth: 340)
            HStack(spacing: s.m) {
                Label("Reveal", systemImage: "hand.tap")
                    .padding(s.m).foregroundStyle(c.background).background(c.accentPrimary, in: Capsule())
                Label("Flag", systemImage: "flag.fill").padding(.trailing, s.m)
            }.font(.subheadline.bold()).padding(s.xs).background(c.surface, in: Capsule())
        }.foregroundStyle(c.textPrimary)
    }

    private func cell(_ index: Int) -> some View {
        let n = mines.filter { abs($0 / 9 - index / 9) <= 1 && abs($0 % 9 - index % 9) <= 1 }.count
        return Color.clear.aspectRatio(1, contentMode: .fit).overlay {
            if covered.contains(index) || mines.contains(index) {
                let shape = RoundedRectangle(cornerRadius: s.xs)
                shape.fill(c.surface).overlay(shape.fill(c.textPrimary.opacity(0.32)))
                    .overlay(alignment: .top) {
                        shape.fill(c.surface).overlay(shape.fill(c.textPrimary.opacity(0.20)))
                            .padding(.bottom, s.xs / 1.5)
                    }
                    .padding(s.xs / 4)
                if flags.contains(index) { Image(systemName: "flag.fill").foregroundStyle(c.danger) }
            } else if n > 0 {
                Text("\(n)").font(.title3.bold()).foregroundStyle(theme.gameNumber(n))
            }
        }
    }
}
