import SwiftUI
import DesignKit

@main struct ThemeLab: App {
    var body: some Scene {
        WindowGroup { Lab() }
    }
}

struct Lab: View {
    static let args = ProcessInfo.processInfo.arguments
    @State private var game = args.contains("game")
    @State private var stackPreset = ThemePreset.forest
    @State private var gamePreset = ThemePreset.classicMuted
    @State private var palette = args.contains("palette")
    @State private var dark = args.contains("dark")

    var body: some View {
        ThemeBrowser(
            catalog: PresetCatalog.all.filter { game || $0.id != ThemePreset.classicMuted.rawValue },
            finish: game ? .standard : .ruled,
            saved: game ? gamePreset : stackPreset,
            palette: $palette,
            dark: $dark
        ) { selection in
            if game { gamePreset = selection } else { stackPreset = selection }
        } preview: { theme in
            if game {
                GeometryReader { space in
                    ScrollView {
                        Puzzle(theme: theme)
                            .padding(theme.spacing.l)
                            .frame(minHeight: space.size.height)
                    }.scrollBounceBehavior(.basedOnSize)
                }
            } else {
                StackSample(theme: theme)
            }
        } options: {
            Picker("Sample", selection: $game) {
                Text("Stack").tag(false)
                Text("GameDrawer").tag(true)
            }
        }
    }
}
