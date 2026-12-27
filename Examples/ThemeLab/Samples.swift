import SwiftUI
import DesignKit

/// Read-only samples for the lab. Production hosts can supply their own views.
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
