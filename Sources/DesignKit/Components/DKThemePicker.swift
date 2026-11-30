import SwiftUI

/// The theme picker shared by every app: saved themes, the preset families,
/// then the custom colours, on one scrolling page.
///
/// **Redesigned 2026-11-30 for the ruled language** (`SurfaceFinish.ruled`).
/// The first version hid half of itself behind a `Presets | Custom`
/// segmented control, drew each preset as a bordered chip with a drop shadow,
/// and marked the selection with a thick border and a glow. Under the new
/// language a segmented control inside a box reads as a nested picker, and
/// shadows and outlined chips side by side are the clunk being removed.
///
/// - Each preset is a small preview of an app screen in that theme: its
///   ground, one card in its card colour outlined by its own hairline, two
///   lines in its text colour, and an accent pill. Three across, with the name
///   underneath on the host's ground so every name reads the same.
/// - The selection is an accent ring and a check. No shadows.
/// - Custom colours are a group of one-line rows, below the presets, never a
///   second tab.
///
/// The initializer is unchanged so every consumer compiles as before;
/// `maxGridHeight` still bounds only the preset grid for hosts that do not
/// scroll.
public struct DKThemePicker: View {
    @ObservedObject private var themeManager: ThemeManager
    private let theme: Theme
    private let scheme: ColorScheme
    private let catalog: [PresetTheme]
    private let maxGridHeight: CGFloat?
    private let grouped: Bool

    @State private var savePromptShown = false
    @State private var saveNameDraft = ""
    @State private var renameTarget: CustomTheme? = nil
    @State private var renameDraft = ""

    public init(
        themeManager: ThemeManager,
        theme: Theme,
        scheme: ColorScheme,
        catalog: [PresetTheme] = PresetCatalog.all,
        maxGridHeight: CGFloat? = 260,
        grouped: Bool = true
    ) {
        self.themeManager = themeManager
        self.theme = theme
        self.scheme = scheme
        self.catalog = catalog
        self.maxGridHeight = maxGridHeight
        self.grouped = grouped
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xl) {
            presets
            customSection
        }
        .alert("Save this theme", isPresented: $savePromptShown) {
            TextField("Theme name", text: $saveNameDraft)
            Button("Save") {
                themeManager.saveCurrentAsCustom(name: saveNameDraft)
                saveNameDraft = ""
            }
            .disabled(saveNameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Button("Cancel", role: .cancel) { saveNameDraft = "" }
        } message: {
            Text("Give your custom theme a name so you can come back to it.")
        }
        .alert("Rename theme", isPresented: Binding(
            get: { renameTarget != nil },
            set: { if !$0 { renameTarget = nil } }
        )) {
            TextField("Theme name", text: $renameDraft)
            Button("Save") {
                if let target = renameTarget {
                    themeManager.renameCustomTheme(id: target.id, to: renameDraft)
                }
                renameTarget = nil
                renameDraft = ""
            }
            .disabled(renameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Button("Cancel", role: .cancel) {
                renameTarget = nil
                renameDraft = ""
            }
        }
    }

    // MARK: - Presets

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: theme.spacing.m, alignment: .top), count: 3)
    }

    /// `maxGridHeight == nil` means the host is scrolling, so the picker adds
    /// no scroll view of its own (a nested one on the same axis competed for
    /// the gesture).
    @ViewBuilder
    private var presets: some View {
        if let maxGridHeight {
            ScrollView { presetSections }
                .frame(maxHeight: maxGridHeight)
        } else {
            presetSections
        }
    }

    @ViewBuilder
    private var presetSections: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xl) {
            if !themeManager.customThemes.isEmpty {
                section(PresetCategory.mine.displayName) {
                    ForEach(themeManager.customThemes) { custom in
                        customTile(custom)
                    }
                }
            }
            if grouped {
                ForEach(catalog.groupedByCategory(), id: \.0) { category, list in
                    section(category.displayName) {
                        ForEach(list) { preset in presetTile(preset) }
                    }
                }
            } else {
                LazyVGrid(columns: columns, spacing: theme.spacing.l) {
                    ForEach(catalog) { preset in presetTile(preset) }
                }
            }
        }
        .padding(.vertical, 2)
    }

    private func section<Tiles: View>(_ title: String, @ViewBuilder tiles: () -> Tiles) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.s) {
            Text(title.uppercased())
                .font(theme.typography.caption.weight(.semibold))
                .tracking(0.8)
                .foregroundStyle(theme.colors.textTertiary)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: columns, spacing: theme.spacing.l) { tiles() }
        }
    }

    private func presetTile(_ preset: PresetTheme) -> some View {
        let isSelected = themeManager.preset.rawValue == preset.id
            && !themeManager.hasCustomOverrides
            && themeManager.activeCustomThemeID == nil
        return Button {
            selectPreset(preset)
        } label: {
            ThemeTile(
                preset: preset,
                previewScheme: preset.previewScheme(fallback: scheme),
                name: preset.displayName,
                isSaved: false,
                isSelected: isSelected,
                theme: theme
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(preset.displayName)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    /// A saved custom theme: the same tile, marked as saved, with Rename and
    /// Delete on a long press.
    private func customTile(_ custom: CustomTheme) -> some View {
        let preset = custom.asPresetTheme()
        let isSelected = themeManager.activeCustomThemeID == custom.id
        return Button {
            themeManager.applyCustomTheme(custom)
        } label: {
            ThemeTile(
                preset: preset,
                previewScheme: preset.previewScheme(fallback: scheme),
                name: custom.name,
                isSaved: true,
                isSelected: isSelected,
                theme: theme
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                renameDraft = custom.name
                renameTarget = custom
            } label: {
                Label("Rename", systemImage: "pencil")
            }
            Button(role: .destructive) {
                themeManager.deleteCustomTheme(id: custom.id)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .accessibilityLabel("\(custom.name), saved theme")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    /// Selecting a preset changes the preset and never the display mode. A
    /// preset's preferred scheme is expressed by its tile previewing itself
    /// in it (`previewScheme(fallback:)`), not by rewriting the user's mode.
    private func selectPreset(_ preset: PresetTheme) {
        if let raw = ThemePreset(rawValue: preset.id) {
            themeManager.preset = raw
        }
        themeManager.resetOverrides()
    }

    // MARK: - Custom

    private var customSection: some View {
        let base = PresetCatalog.theme(for: themeManager.preset).anchors(for: scheme)
        let current = themeManager.overrides?.colors

        return VStack(alignment: .leading, spacing: theme.spacing.s) {
            Text("CUSTOM")
                .font(theme.typography.caption.weight(.semibold))
                .tracking(0.8)
                .foregroundStyle(theme.colors.textTertiary)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 0) {
                colorRow(
                    "Accent",
                    color: Binding(get: { current?.accentPrimary ?? base.accent },
                                   set: { themeManager.setOverrideAnchor(accent: $0) }),
                    isOverridden: current?.accentPrimary != nil
                ) { themeManager.setOverrideAnchor(clearAccent: true) }
                DKRule(theme: theme)
                colorRow(
                    "Background",
                    color: Binding(get: { current?.background ?? base.background },
                                   set: { themeManager.setOverrideAnchor(background: $0) }),
                    isOverridden: current?.background != nil
                ) { themeManager.setOverrideAnchor(clearBackground: true) }
                DKRule(theme: theme)
                colorRow(
                    "Card",
                    color: Binding(get: { current?.surface ?? base.surface },
                                   set: { themeManager.setOverrideAnchor(surface: $0) }),
                    isOverridden: current?.surface != nil
                ) { themeManager.setOverrideAnchor(clearSurface: true) }
                DKRule(theme: theme)
                colorRow(
                    "Text",
                    color: Binding(get: { current?.textPrimary ?? base.textPrimary },
                                   set: { themeManager.setOverrideAnchor(textPrimary: $0) }),
                    isOverridden: current?.textPrimary != nil
                ) { themeManager.setOverrideAnchor(clearTextPrimary: true) }

                if themeManager.hasCustomOverrides {
                    DKRule(theme: theme)
                    actionRow("Save as theme", icon: "bookmark") {
                        saveNameDraft = ""
                        savePromptShown = true
                    }
                    DKRule(theme: theme)
                    actionRow("Reset to preset", icon: "arrow.uturn.backward") {
                        themeManager.resetOverrides()
                    }
                }
            }
            .padding(.horizontal, theme.spacing.m)
            .dkSurface(.group, theme: theme)
        }
    }

    private func colorRow(
        _ label: String,
        color: Binding<Color>,
        isOverridden: Bool,
        reset: @escaping () -> Void
    ) -> some View {
        HStack(spacing: theme.spacing.s) {
            ColorPicker(selection: color, supportsOpacity: false) {
                Text(label)
                    .font(theme.typography.body)
                    .foregroundStyle(theme.colors.textPrimary)
            }
            if isOverridden {
                Button(action: reset) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.body)
                        .foregroundStyle(theme.colors.textTertiary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Reset \(label)")
            }
        }
        .frame(minHeight: 48)
    }

    private func actionRow(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: theme.spacing.m) {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundStyle(theme.colors.accentPrimary)
                    .frame(width: 24)
                    .accessibilityHidden(true)
                Text(title)
                    .font(theme.typography.body)
                    .foregroundStyle(theme.colors.textPrimary)
                Spacer()
            }
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// One theme, drawn as a small app screen in its own colours: its ground, a
/// card in its card colour with its own hairline, two text lines and an
/// accent pill. The name sits underneath, on the host's ground.
struct ThemeTile: View {
    let preset: PresetTheme
    let previewScheme: ColorScheme
    let name: String
    let isSaved: Bool
    let isSelected: Bool
    let theme: Theme

    var body: some View {
        let a = preset.anchors(for: previewScheme)
        let shape = RoundedRectangle(cornerRadius: theme.radii.chip, style: .continuous)
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            ZStack(alignment: .topTrailing) {
                VStack(alignment: .leading, spacing: 6) {
                    // The card: the preset's card colour, outlined by its
                    // own text colour at the rule weight.
                    VStack(alignment: .leading, spacing: 4) {
                        Capsule().fill(a.textPrimary.opacity(0.85)).frame(width: 34, height: 4)
                        Capsule().fill(a.textPrimary.opacity(0.35)).frame(width: 22, height: 4)
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(a.surface, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(a.textPrimary.opacity(SurfaceFinish.ruleOpacity), lineWidth: 1)
                    )
                    Capsule().fill(a.accent).frame(width: 28, height: 8)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .topLeading)

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.footnote)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(a.background, a.accent)
                        .padding(5)
                        .accessibilityHidden(true)
                }
            }
            .frame(height: 70)
            .background(a.background, in: shape)
            .overlay(shape.strokeBorder(a.textPrimary.opacity(SurfaceFinish.ruleOpacity), lineWidth: 1))
            .overlay(
                shape
                    .inset(by: -3)
                    .strokeBorder(theme.colors.accentPrimary, lineWidth: 2)
                    .opacity(isSelected ? 1 : 0)
            )
            .padding(3)

            HStack(spacing: 4) {
                if isSaved {
                    Image(systemName: "bookmark.fill")
                        .font(.caption2)
                        .foregroundStyle(theme.colors.textTertiary)
                        .accessibilityHidden(true)
                }
                Text(name)
                    .font(theme.typography.caption)
                    .foregroundStyle(isSelected ? theme.colors.textPrimary : theme.colors.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 3)
        }
        .contentShape(Rectangle())
    }
}

#if DEBUG
private struct ThemePickerPreviewHost: View {
    let scheme: ColorScheme
    var catalog: [PresetTheme] = PresetCatalog.all
    @StateObject private var manager = ThemeManager()

    var body: some View {
        let theme = Theme.resolve(preset: .forest, scheme: scheme, overrides: nil, finish: .ruled)
        ScrollView {
            DKThemePicker(themeManager: manager, theme: theme, scheme: scheme, catalog: catalog, maxGridHeight: nil)
                .padding(16)
        }
        .background(theme.colors.background)
        .environment(\.colorScheme, scheme)
    }
}

#Preview("Theme picker, dark") { ThemePickerPreviewHost(scheme: .dark) }
#Preview("Theme picker, light") { ThemePickerPreviewHost(scheme: .light) }
#Preview("Theme picker, custom colours") { ThemePickerPreviewHost(scheme: .dark, catalog: []) }
#endif
