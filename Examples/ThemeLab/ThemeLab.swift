import SwiftUI
import DesignKit

@main struct ThemeLab: App {
    var body: some Scene {
        WindowGroup { Lab() }
    }
}

struct Lab: View {
    static let args = ProcessInfo.processInfo.arguments
    @State private var gallery = !args.contains("live")
    @State private var game = args.contains("game")
    @State private var saved = ThemePreset.forest
    @State private var draft = ThemePreset.allCases.first { args.contains($0.rawValue) } ?? .forest
    @State private var dark = args.contains("dark")
    @State private var detail: ThemePreset?

    // The host supplies its catalog. Classic is a game-only slot here.
    private var choices: [ThemePreset] {
        let first: [ThemePreset] = [.forest, .sakura, .poolside, .lemonade, .lavender, .coral,
                                    .mintChip, .dracula, .barbie, .serika, .roseGold, .nord]
        return first + PresetCatalog.all.compactMap { ThemePreset(rawValue: $0.id) }
            .filter { !first.contains($0) && (game || $0 != .classicMuted) }
    }

    var body: some View {
        ThemeBrowser(gallery: $gallery, presets: choices, finish: game ? .standard : .ruled, saved: saved, draft: $draft, dark: $dark, detail: $detail) { selection in
            draft = selection
            saved = selection
            detail = nil
        } preview: { theme, small in
            if game { Puzzle(theme: theme, small: small) }
            else { Workout(theme: theme, small: small) }
        } options: {
            Picker("Sample", selection: $game) {
                Text("Stack").tag(false)
                Text("GameDrawer").tag(true)
            }
        }
        .onChange(of: game) {
            if !choices.contains(saved) { saved = .forest }
            if !choices.contains(draft) { draft = saved }
        }
        .task {
            if Self.args.contains("detail") { detail = draft }
        }
    }
}
