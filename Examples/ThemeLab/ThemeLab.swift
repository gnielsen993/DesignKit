import SwiftUI
import DesignKit

@main struct ThemeLab: App {
    var body: some Scene {
        WindowGroup { Lab() }
    }
}

struct Lab: View {
    static let args = ProcessInfo.processInfo.arguments
    @State private var fullCatalog = args.contains("all")
    @State private var game = args.contains("game")
    @State private var stackPreset = LabChoice(base: .forest)
    @State private var gamePreset = LabChoice(base: .classicMuted)
    @State private var stackCustom: [LabChoice] = []
    @State private var gameCustom: [LabChoice] = []
    @State private var palette = args.contains("palette")
    @State private var stackMode: ColorScheme? = args.contains("dark") ? .dark : nil
    @State private var gameMode: ColorScheme? = args.contains("dark") ? .dark : nil

    private var sections: [LabChoice.Collection] {
        guard fullCatalog else { return LabChoice.shortlist(includeClassic: game) }
        let presets = PresetCatalog.all.filter { game || $0.id != ThemePreset.classicMuted.rawValue }
        return LabChoice.collections + presets.groupedByCategory().map { category, entries in
            LabChoice.Collection(title: category.displayName, choices: entries.compactMap { entry in
                ThemePreset(rawValue: entry.id).map { LabChoice(base: $0) }
            })
        }
    }

    var body: some View {
        ThemeBrowser(
            sections: sections,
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
            Toggle("Full catalog", isOn: $fullCatalog)
            Picker("Sample", selection: $game) {
                Text("Stack").tag(false)
                Text("GameDrawer").tag(true)
            }
        }
    }
}
