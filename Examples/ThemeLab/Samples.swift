import SwiftUI
import DesignKit

struct Workout: View {
    let theme: Theme
    let small: Bool
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }

    var body: some View {
        VStack(alignment: .leading, spacing: small ? s.s : s.l) {
            HStack {
                Text("Push day").font(small ? .caption.bold() : .title.bold()).fontDesign(.serif)
                Spacer(minLength: 0)
                Image(systemName: "dumbbell.fill").font(small ? .caption : .title3)
                    .foregroundStyle(c.accentPrimary)
            }
            Group {
                HStack(spacing: small ? s.xs : s.s) {
                    ForEach(0..<5) { i in
                        Capsule().fill(i < 3 ? c.accentPrimary : c.textPrimary.opacity(0.15)).frame(height: 5)
                    }
                }
            }
            VStack(alignment: .leading, spacing: small ? s.xs : s.m) {
                Text("Bench press").font(small ? .caption2.bold() : .headline)
                ForEach(1...(small ? 1 : 3), id: \.self) { i in
                    HStack(spacing: s.xs) {
                        if !small {
                            Text("Set \(i)").font(.subheadline).foregroundStyle(c.textSecondary)
                            Spacer()
                        }
                        Text(small ? "135 × 8" : (i == 1 ? "135 lb × 8" : "145 lb × 6")).font(small ? .caption2 : .body.weight(.medium))
                        Spacer(minLength: 0)
                        Image(systemName: i < 3 ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(i < 3 ? c.accentPrimary : c.textSecondary)
                            .font(small ? .caption2 : .title3)
                    }
                    if !small && i < 3 { DKRule(theme: theme) }
                }
            }
            .padding(small ? s.s : s.l)
            .background(c.surfaceFocus, in: RoundedRectangle(cornerRadius: theme.radii.chip))
            if small {
                HStack(spacing: s.xs) {
                    ForEach(0..<7) { i in
                        Circle().fill([0,2,4].contains(i) ? c.accentPrimary : c.textPrimary.opacity(0.15))
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            } else {
                HStack {
                    Text("This week").font(.headline)
                    Spacer()
                    Text("3 of 3").font(.subheadline.bold()).foregroundStyle(c.textPrimary)
                }
                HStack {
                    ForEach(0..<7) { i in
                        VStack(spacing: s.s) {
                            Text(["M","T","W","T","F","S","S"][i]).font(.caption)
                            Image(systemName: [0,2,4].contains(i) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle([0,2,4].contains(i) ? c.accentPrimary : c.textPrimary.opacity(0.15))
                        }.frame(maxWidth: .infinity)
                    }
                }
            }
        }.padding(small ? s.s : 0).foregroundStyle(c.textPrimary)
    }
}

struct Puzzle: View {
    let theme: Theme
    let small: Bool
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }
    private let board = [
        [1, 0, 2, 2, 0, 1],
        [1, 2, 0, 2, 1, 1],
        [0, 1, 1, 1, 1, 1],
        [0, 1, 1, 1, 1, 0],
        [1, 2, 0, 1, 1, 1],
        [0, 2, 1, 1, 0, 0]
    ]

    var body: some View {
        VStack(spacing: small ? s.s : s.l) {
            HStack {
                Text("Minesweeper").font(small ? .caption.bold() : .title2.bold()).minimumScaleFactor(0.7)
                if !small {
                    Spacer()
                    Label("4", systemImage: "flag.fill").foregroundStyle(c.accentPrimary)
                }
            }
            Grid(horizontalSpacing: s.xs, verticalSpacing: s.xs) {
                ForEach(0..<6) { row in
                    GridRow {
                        ForEach(0..<6) { col in
                            let n = board[row][col]
                            RoundedRectangle(cornerRadius: small ? s.xs : s.s)
                                .fill(n == 0 ? c.accentPrimary.opacity(0.25) : c.surface)
                                .aspectRatio(1, contentMode: .fit)
                                .overlay {
                                    if n != 0 {
                                        Text("\(n)").font(small ? .caption2 : .headline)
                                            .foregroundStyle(theme.gameNumber(n))
                                    } else if (row == 0 && col == 1) || (row == 3 && col == 5) {
                                        Image(systemName: "flag.fill").font(small ? .caption2 : .body)
                                            .foregroundStyle(c.accentPrimary)
                                    }
                                }
                        }
                    }
                }
            }.frame(maxWidth: small ? 92 : 268)
            if !small {
                HStack {
                    Label("Flag", systemImage: "flag").foregroundStyle(c.accentPrimary)
                    Spacer()
                    Text("02:18")
                }.font(.headline)
            }
        }.padding(small ? s.s : 0).foregroundStyle(c.textPrimary)
    }
}
