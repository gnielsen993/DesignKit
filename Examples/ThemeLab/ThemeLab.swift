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
    @State private var stackPreset = LabChoice(base: .forest)
    @State private var gamePreset = LabChoice(base: .classicMuted)
    @State private var stackCustom: [LabChoice] = []
    @State private var gameCustom: [LabChoice] = []
    @State private var palette = args.contains("palette")
    @State private var stackMode: ColorScheme? = args.contains("dark") ? .dark : nil
    @State private var gameMode: ColorScheme? = args.contains("dark") ? .dark : nil

    var body: some View {
        ThemeBrowser(
            catalog: PresetCatalog.all.filter { game || $0.id != ThemePreset.classicMuted.rawValue },
            finish: game ? .standard : .ruled,
            saved: game ? gamePreset : stackPreset,
            custom: game ? $gameCustom : $stackCustom,
            palette: $palette,
            preference: game ? $gameMode : $stackMode
        ) { selection in
            if game { gamePreset = selection } else { stackPreset = selection }
        } preview: { theme in
            if game {
                Puzzle(theme: theme).padding(theme.spacing.l)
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
