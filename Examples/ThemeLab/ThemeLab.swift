import SwiftUI
import DesignKit

@main struct ThemeLab: App {
    var body: some Scene {
        WindowGroup { Lab() }
    }
}

struct Lab: View {
    static let args = ProcessInfo.processInfo.arguments
    enum Gallery: String, CaseIterable {
        case expressive = "Expressive"
        case candidates = "All candidates"
        case clay = "Clay and wine"
        case water = "Water review"
        case blues = "Blues review"
        case orchids = "Orchids review"
        case blush = "Blush review"
        case gold = "Gold and violet"
        case quiet = "Quiet review"
        case greens = "Green review"
        case spectrum = "Spectrum"
        case full = "Full catalog"
        case shortlist = "Shortlist"
    }

    private static var initialGallery: Gallery {
        if args.contains("expressive") { return .expressive }
        if args.contains("candidates") { return .candidates }
        if args.contains("clay") { return .clay }
        if args.contains("water") { return .water }
        if args.contains("blues") { return .blues }
        if args.contains("orchids") { return .orchids }
        if args.contains("blush") { return .blush }
        if args.contains("gold") { return .gold }
        if args.contains("quiet") { return .quiet }
        if args.contains("greens") { return .greens }
        if args.contains("all") { return .full }
        return args.contains("shortlist") ? .shortlist : .spectrum
    }

    private static var initialPreset: ThemePreset {
        switch initialGallery {
        case .clay: .ember
        case .water: .poolside
        case .blues: .arctic
        case .orchids: .ghostOrchid
        case .blush: .roseGold
        case .gold: .voltage
        case .quiet: .paper
        case .greens: .matcha
        default: .forest
        }
    }

    @State private var gallery = initialGallery
    @State private var game = args.contains("game")
    private static var initialChoice: LabChoice {
        switch initialGallery {
        case .expressive: LabChoice.starOrchard
        case .water: LabChoice.bright(.poolside)
        default: LabChoice(base: initialPreset)
        }
    }
    @State private var stackPreset = initialChoice
    @State private var gamePreset = LabChoice(base: .classicMuted)
    @State private var stackCustom: [LabChoice] = []
    @State private var gameCustom: [LabChoice] = []
    @State private var palette = args.contains("palette")
    @State private var stackMode: ColorScheme? = args.contains("dark") ? .dark : ([.greens, .quiet, .blush, .orchids, .blues, .water, .clay, .candidates, .expressive].contains(initialGallery) ? .light : nil)
    @State private var gameMode: ColorScheme? = args.contains("dark") ? .dark : nil

    private var sections: [LabChoice.Collection] {
        if gallery == .expressive { return LabChoice.expressiveReview }
        if gallery == .candidates { return LabChoice.candidates(includeClassicMuted: game) }
        if gallery == .clay { return LabChoice.clayReview }
        if gallery == .water { return LabChoice.waterReview }
        if gallery == .blues { return LabChoice.blueReview }
        if gallery == .orchids { return LabChoice.orchidReview }
        if gallery == .blush { return LabChoice.blushReview }
        if gallery == .gold { return LabChoice.goldReview }
        if gallery == .quiet { return LabChoice.quietReview }
        if gallery == .greens { return LabChoice.greenReview }
        if gallery == .shortlist { return LabChoice.shortlist(includeClassic: game) }
        if gallery == .spectrum { return LabChoice.spectrum(includeClassic: game) }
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
            Picker("Gallery", selection: $gallery) {
                ForEach(Gallery.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            Picker("Sample", selection: $game) {
                Text("Stack").tag(false)
                Text("GameDrawer").tag(true)
            }
        }
    }
}
