#if os(iOS)
import SwiftUI

/// Presentation hooks for apps that supply their own theme list. Applying a
/// selection and confirming destructive changes stay inside the gallery.
@MainActor
public struct ThemeGalleryActions {
    public let current: DKThemeChoice
    public let saved: [DKThemeChoice]
    public let preview: (DKThemeChoice) -> Void
    public let create: () -> Void
    public let rename: (DKThemeChoice) -> Void
    public let delete: (DKThemeChoice) -> Void
}

/// The host supplies an inert scene, access policy, and the upgrade route.
/// Opening a sample only creates local state. Apply is the sole commit point.
public struct DKThemeGallery<Sample: View, Unlock: View, Controls: View>: View {
    @ObservedObject private var manager: ThemeManager
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var detail: DKThemeChoice?
    @State private var editor: DKThemeChoice?
    @State private var rename: CustomTheme?
    @State private var title = ""
    @State private var deletion: CustomTheme?
    private let canApply: (ThemePreset) -> Bool
    private let canCustomize: Bool
    private let preview: (Theme) -> Sample
    private let unlock: (String) -> Unlock
    private let content: (ThemeGalleryActions) -> Controls
    private var defaultLayout = false
    private let fullScreenTitle: String?
    private let families: [ThemeGalleryFamily]
    private let previous: ThemePreset?
    private let artwork: (Theme) -> AnyView?
    private let didApply: () -> Void

    /// Supply a title when presented as a full-screen cover. The gallery then owns
    /// its navigation bar so the compact preview can cover all underlying controls.
    public init(manager: ThemeManager, fullScreenTitle: String? = nil,
                families: [ThemeGalleryFamily]? = nil, previous: ThemePreset? = nil,
                artwork: @escaping (Theme) -> AnyView? = { _ in nil },
                canApply: @escaping (ThemePreset) -> Bool,
                canCustomize: Bool, didApply: @escaping () -> Void,
                @ViewBuilder preview: @escaping (Theme) -> Sample,
                @ViewBuilder unlock: @escaping (String) -> Unlock,
                @ViewBuilder controls: @escaping () -> Controls) {
        self.init(manager: manager, fullScreenTitle: fullScreenTitle, families: families,
                  previous: previous, artwork: artwork, canApply: canApply, canCustomize: canCustomize,
                  didApply: didApply, preview: preview, unlock: unlock, content: { _ in controls() })
        defaultLayout = true
    }

    /// Replace only the browsing surface. Hosts own layout and access affordances.
    public init(manager: ThemeManager, fullScreenTitle: String? = nil,
                families: [ThemeGalleryFamily]? = nil, previous: ThemePreset? = nil,
                artwork: @escaping (Theme) -> AnyView? = { _ in nil },
                canApply: @escaping (ThemePreset) -> Bool,
                canCustomize: Bool, didApply: @escaping () -> Void,
                @ViewBuilder preview: @escaping (Theme) -> Sample,
                @ViewBuilder unlock: @escaping (String) -> Unlock,
                @ViewBuilder content: @escaping (ThemeGalleryActions) -> Controls) {
        self.manager = manager
        self.fullScreenTitle = fullScreenTitle
        self.families = families ?? ThemeGalleryFamily.standard
        self.previous = previous
        self.artwork = artwork
        self.canApply = canApply
        self.canCustomize = canCustomize
        self.didApply = didApply
        self.preview = preview
        self.unlock = unlock
        self.content = content
    }

    private var appearance: ColorScheme { manager.resolvedScheme(using: scheme) }
    private var saved: DKThemeChoice {
        if let custom = manager.customThemes.first(where: { $0.id == manager.activeCustomThemeID }) {
            return DKThemeChoice(custom)
        }
        if manager.hasCustomOverrides {
            return DKThemeChoice(base: manager.preset, overrides: manager.overrides, name: "Custom theme")
        }
        return DKThemeChoice(base: manager.preset)
    }
    private var host: Theme {
        Theme.resolve(preset: manager.preset, scheme: appearance, overrides: nil, finish: manager.surfaceFinish)
    }
    private var s: SpacingTokens { host.spacing }
    private var copies: [DKThemeChoice] {
        var customs = manager.customThemes.map(DKThemeChoice.init)
        if let previous, !families.contains(where: { $0.presets.contains(previous) }) {
            customs.insert(DKThemeChoice(base: previous, name: previous.displayName + " (original)"), at: 0)
        }
        return saved.id == "unsaved" ? [saved] + customs : customs
    }

    private func allowed(_ item: DKThemeChoice) -> Bool {
        item.overrides == nil ? canApply(item.base) : canCustomize
    }

    public var body: some View {
        if let fullScreenTitle {
            NavigationStack {
                gallery
                    .navigationTitle(fullScreenTitle)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button { dismiss() } label: {
                                Image(systemName: "chevron.backward")
                            }.accessibilityLabel("Back")
                        }
                    }
            }
            .allowsHitTesting(detail == nil)
            .accessibilityHidden(detail != nil)
            .overlay {
                if let detail {
                    PresetCatalog.theme(for: .forest).dark.background.opacity(0.2)
                        .ignoresSafeArea()
                        .onTapGesture(perform: close)
                        .accessibilityHidden(true)
                        .transition(.opacity)
                    sample(detail)
                        .id(detail.id)
                        .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                }
            }
        } else {
            gallery.sheet(item: $detail) { item in
                sample(item).presentationDragIndicator(.visible)
            }
        }
    }

    private func sample(_ item: DKThemeChoice) -> some View {
        ThemeSampleSheet(finish: manager.surfaceFinish, saved: saved, item: item,
            initial: appearance, followsSystem: manager.mode == .system,
            unlocked: allowed(item), canCustomize: canCustomize, unlock: unlock,
            attached: fullScreenTitle != nil, close: close,
            apply: { choice, mode in
                apply(choice, mode)
                close()
            }, preview: preview)
    }

    private func close() { present(nil) }

    private func present(_ item: DKThemeChoice?) {
        if fullScreenTitle != nil && !reduceMotion {
            withAnimation(host.motion.ease) { detail = item }
        } else {
            detail = item
        }
    }

    private var actions: ThemeGalleryActions {
        ThemeGalleryActions(current: saved, saved: copies, preview: { present($0) },
                            create: { if canCustomize { editor = saved } },
                            rename: { choice in
                                guard let copy = custom(choice) else { return }
                                title = copy.name
                                rename = copy
                            }, delete: { deletion = custom($0) })
    }

    private func custom(_ choice: DKThemeChoice) -> CustomTheme? {
        manager.customThemes.first { $0.id == choice.customID }
    }

    private var standardGallery: some View {
        ScrollViewReader { scroll in
            VStack(spacing: s.s) {
                content(actions)
                HStack(spacing: s.s) {
                    Menu {
                        if !copies.isEmpty { Button("Saved") { scroll.scrollTo("Saved", anchor: .top) } }
                        ForEach(families) { family in
                            Button(family.id) { scroll.scrollTo(family.id, anchor: .top) }
                        }
                    } label: {
                        Label("Categories", systemImage: "line.3.horizontal.decrease")
                            .frame(minHeight: 44)
                    }
                    Spacer(minLength: 0)
                    Button { scroll.scrollTo(saved.id, anchor: .center) } label: {
                        Label(saved.displayName, systemImage: "checkmark.circle.fill")
                            .lineLimit(1).frame(minHeight: 44)
                    }
                    .accessibilityLabel("Find current theme, " + saved.displayName)
                }
                .font(.subheadline.weight(.medium))
                DKRule(theme: host)
                ScrollView {
                    VStack(alignment: .leading, spacing: s.xl) {
                        if !copies.isEmpty { group("Saved", copies).id("Saved") }
                        ForEach(families) { family in
                            group(family.id, family.presets.map { DKThemeChoice(base: $0) }).id(family.id)
                        }
                    }
                    .padding(.horizontal, s.xs)
                    .padding(.bottom, s.xl)
                }
                .scrollIndicators(.hidden)
            }
            .padding(.horizontal, s.l)
            .foregroundStyle(host.colors.textPrimary)
            .tint(host.colors.textPrimary)
            .background(host.colors.background.ignoresSafeArea())
        }
    }

    private var gallery: some View {
        Group {
            if defaultLayout {
                standardGallery
            } else {
                content(actions)
            }
        }
            .sheet(item: $editor) { source in
                ThemeCopyEditor(source: source, mode: appearance, finish: manager.surfaceFinish,
                    save: { choice in
                        apply(choice, appearance)
                        editor = nil
                    }, preview: preview)
            }
            .toolbar {
                if defaultLayout {
                    customToolbar
                }
            }
            .alert("Rename theme", isPresented: showing($rename), presenting: rename) { item in
                TextField("Theme name", text: $title)
                Button("Save") { manager.renameCustomTheme(id: item.id, to: String(title.prefix(32))) }
                Button("Cancel", role: .cancel) {}
            }
            .alert("Delete saved theme?", isPresented: showing($deletion), presenting: deletion) { item in
                Button("Delete", role: .destructive) { manager.deleteCustomTheme(id: item.id) }
                Button("Cancel", role: .cancel) {}
            } message: { item in Text("Removes “" + item.name + "” from Saved. Your current colors stay in place.") }
    }

    private var customToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            if canCustomize {
                Button("Custom") { actions.create() }
                    .accessibilityHint("Create a copy of the current theme")
            } else {
                unlock("Custom").fixedSize()
            }
        }
    }

    private func showing(_ value: Binding<CustomTheme?>) -> Binding<Bool> {
        Binding(get: { value.wrappedValue != nil }, set: { if !$0 { value.wrappedValue = nil } })
    }

    private func apply(_ choice: DKThemeChoice, _ mode: ColorScheme) {
        guard allowed(choice) else { return }
        let target = manager.mode.applying(mode, current: appearance)
        if target != manager.mode { manager.mode = target }
        if let id = choice.customID, let overrides = choice.overrides {
            if let existing = manager.customThemes.first(where: { $0.id == id }) {
                manager.applyCustomTheme(existing)
            } else {
                let copy = CustomTheme(id: id, name: choice.displayName,
                                       basePresetID: choice.base.rawValue, overrides: overrides)
                manager.customThemes.append(copy)
                manager.applyCustomTheme(copy)
            }
        } else if choice.overrides == nil {
            manager.preset = choice.base
            manager.resetOverrides()
        }
        didApply()
    }

    private func group(_ title: String, _ choices: [DKThemeChoice]) -> some View {
        VStack(alignment: .leading, spacing: s.m) {
            Text(title).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: size.isAccessibilitySize ? 150 : 102),
                                         spacing: s.m, alignment: .top)], spacing: s.l) {
                ForEach(choices) { choice in tile(choice).id(choice.id) }
            }
        }.padding(.top, s.m)
    }

    private func tile(_ item: DKThemeChoice) -> some View {
        let theme = item.resolve(appearance, manager.surfaceFinish)
        let shape = RoundedRectangle(cornerRadius: host.radii.card)
        return Button { present(item) } label: {
            VStack(spacing: s.s) {
                ThemeMiniature(theme: theme)
                    .frame(height: 99)
                    .background { artwork(theme)?.environment(\.colorScheme, appearance) }
                    .background(theme.colors.background)
                    .clipShape(shape)
                    .overlay(shape.strokeBorder(host.colors.textPrimary.opacity(0.12)))
                    .overlay {
                        if saved.id == item.id {
                            shape.inset(by: -3).stroke(host.colors.accentPrimary, lineWidth: 2)
                        }
                    }
                HStack(spacing: s.xs) {
                    if !allowed(item) { Image(systemName: "lock.fill").font(.caption2) }
                    Text(item.displayName).lineLimit(2).minimumScaleFactor(0.85)
                }.font(.subheadline.weight(.medium))
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.displayName + " theme" + (allowed(item) ? "" : ", locked"))
        .accessibilityHint("Preview light and dark appearances")
        .accessibilityAddTraits(saved.id == item.id ? .isSelected : [])
        .contextMenu {
            if item.customID != nil {
                Button("Rename") { actions.rename(item) }
                Button("Delete", role: .destructive) { actions.delete(item) }
            }
        }
    }
}
#endif
