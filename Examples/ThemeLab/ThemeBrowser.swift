import SwiftUI
import DesignKit

/// Only the enlarged sample needs a host. Browsing never touches ThemeManager.
struct ThemeBrowser<Sample: View, Options: View>: View {
    let catalog: [PresetTheme]
    let finish: SurfaceFinish
    let saved: LabChoice
    @Binding var custom: [LabChoice]
    @Binding var palette: Bool
    @Binding var preference: ColorScheme?
    let apply: (LabChoice) -> Void
    @ViewBuilder let preview: (Theme) -> Sample
    @ViewBuilder let options: () -> Options
    @State private var detail: LabChoice?
    @State private var editing: LabChoice?
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.colorScheme) private var system

    private var appearance: ColorScheme { preference ?? system }
    private var host: Theme {
        // Keep navigation legible even for a custom palette with identical ink and ground.
        saved.customID == nil ? saved.resolve(appearance, finish) : LabChoice(base: saved.base).resolve(appearance, finish)
    }
    private var s: SpacingTokens { host.spacing }
    private var families: [(PresetCategory, [PresetTheme])] { catalog.groupedByCategory() }

    var body: some View {
        ScrollViewReader { scroll in
            VStack(spacing: s.xs) {
                HStack {
                    Text("Themes").font(.custom("Iowan Old Style", size: 34, relativeTo: .largeTitle))
                    Spacer()
                    Button { editing = saved } label: {
                        Label("Custom", systemImage: "paintpalette").font(.subheadline.weight(.medium))
                            .frame(minHeight: 44)
                    }
                    Menu {
                        Picker("Display", selection: $preference) {
                            Text("Match System").tag(ColorScheme?.none)
                            Text("Light").tag(ColorScheme?.some(.light))
                            Text("Dark").tag(ColorScheme?.some(.dark))
                        }
                    } label: {
                        Image(systemName: preference == nil ? "circle.lefthalf.filled" :
                                appearance == .dark ? "moon.fill" : "sun.max.fill")
                            .frame(width: 44, height: 44)
                    }.accessibilityLabel("Display")
                    Menu {
                        Picker("Tiles", selection: $palette) {
                            Text("Miniatures").tag(false)
                            Text("Palettes").tag(true)
                        }
                        options()
                    } label: {
                        Image(systemName: "ellipsis").frame(width: 44, height: 44)
                    }.accessibilityLabel("Lab options")
                }
                HStack {
                    Menu {
                        if !custom.isEmpty { Button("Saved") { scroll.scrollTo("Saved", anchor: .top) } }
                        ForEach(LabChoice.collections, id: \.title) { section in
                            Button(section.title) { scroll.scrollTo(section.title, anchor: .top) }
                        }
                        ForEach(families, id: \.0) { family, _ in
                            Button(family.displayName) { scroll.scrollTo(family, anchor: .top) }
                        }
                    } label: {
                        HStack(spacing: s.s) {
                            Text("Categories")
                            Image(systemName: "chevron.up.chevron.down").font(.caption)
                        }.frame(minHeight: 44)
                    }
                    Spacer()
                    Button { scroll.scrollTo(saved.id, anchor: .center) } label: {
                        Label(saved.displayName, systemImage: "checkmark.circle.fill").lineLimit(1)
                            .foregroundStyle(host.colors.accentPrimary).frame(minHeight: 44)
                    }.accessibilityLabel("Find current theme, \(saved.displayName)")
                }.font(.subheadline.weight(.medium))
                DKRule(theme: host)
                ScrollView {
                    VStack(alignment: .leading, spacing: s.xl) {
                        if !custom.isEmpty { group("Saved", custom).id("Saved") }
                        ForEach(LabChoice.collections, id: \.title) { section in
                            group(section.title, section.choices).id(section.title)
                        }
                        ForEach(families, id: \.0) { category, entries in
                            group(category.displayName, entries.compactMap { entry in
                                ThemePreset(rawValue: entry.id).map { LabChoice(base: $0) }
                            }).id(category)
                        }
                    }.padding(.horizontal, s.xs).padding(.bottom, s.xl)
                }.scrollIndicators(.hidden)
            }
            .padding(.horizontal, s.l)
            .padding(.top, s.s)
            .foregroundStyle(host.colors.textPrimary)
            .tint(host.colors.textPrimary)
            .background(host.colors.background.ignoresSafeArea())
            .environment(\.colorScheme, appearance)
            .sheet(item: $editing) { item in
                CustomEditor(source: item, mode: appearance, finish: finish,
                             save: { choice in
                                 custom.insert(choice, at: 0)
                                 apply(choice)
                                 editing = nil
                                 scroll.scrollTo("Saved", anchor: .top)
                             }, preview: preview)
            }
            .sheet(item: $detail) { item in
                PreviewSheet(
                    finish: finish, saved: saved, item: item, initial: appearance, followsSystem: preference == nil,
                    apply: { selected, mode in
                        if mode != appearance { preference = mode }
                        if selected.customID != nil && !custom.contains(where: { $0.id == selected.id }) {
                            custom.insert(selected, at: 0)
                        }
                        apply(selected)
                        detail = nil
                        scroll.scrollTo(selected.id, anchor: .center)
                    }, preview: preview
                )
                .presentationDragIndicator(.visible)
            }
        }
    }

    private func group(_ title: String, _ choices: [LabChoice]) -> some View {
        VStack(alignment: .leading, spacing: s.m) {
            Text(title).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: size.isAccessibilitySize ? 150 : 102),
                                         spacing: s.m)], spacing: s.l) {
                ForEach(choices) { choice in tile(choice).id(choice.id) }
            }
        }.padding(.top, s.m)
    }

    private func tile(_ preset: LabChoice) -> some View {
        let mode: ColorScheme = appearance
        let theme = preset.resolve(mode, finish)
        let shape = RoundedRectangle(cornerRadius: host.radii.card)
        return Button { detail = preset } label: {
            VStack(spacing: s.s) {
                TileArt(theme: theme, palette: palette)
                    .environment(\.colorScheme, mode)
                    .frame(height: 99)
                    .background { LabGround(theme: theme, pattern: preset.pattern).environment(\.colorScheme, mode) }
                    .clipShape(shape)
                    .overlay(shape.strokeBorder(host.colors.textPrimary.opacity(0.10)))
                    .overlay {
                        if saved.id == preset.id {
                            shape.inset(by: -3).stroke(host.colors.accentPrimary, lineWidth: 2)
                        }
                    }
                Text(preset.displayName).font(.subheadline.weight(.medium))
                    .lineLimit(2).minimumScaleFactor(0.85)
            }
        }.buttonStyle(.plain)
        .accessibilityLabel(preset.displayName)
        .accessibilityAddTraits(saved.id == preset.id ? .isSelected : [])
    }
}

/// Compare a compact, anonymous layout with a plain swatch of the same roles.
private struct TileArt: View {
    let theme: Theme
    let palette: Bool
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }

    var body: some View {
        if palette {
            GeometryReader { box in
                ZStack {
                    Circle().fill(c.surfaceFocus)
                        .overlay(Circle().strokeBorder(c.textPrimary.opacity(0.08)))
                        .frame(width: box.size.width * 0.88)
                        .position(x: box.size.width * 0.30, y: box.size.height * 0.90)
                    Circle().fill(c.accentPrimary)
                        .frame(width: box.size.width * 0.65)
                        .position(x: box.size.width * 0.72, y: box.size.height * 0.64)
                    Circle().fill(c.textPrimary)
                        .frame(width: box.size.width * 0.16)
                        .position(x: box.size.width * 0.28, y: box.size.height * 0.27)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: s.s) {
                Capsule().fill(c.textPrimary.opacity(0.77)).frame(width: 38, height: 5)
                VStack(spacing: s.s) {
                    HStack(spacing: s.xs) {
                        Circle().fill(c.accentPrimary).frame(width: 12, height: 12)
                        Capsule().fill(c.textPrimary.opacity(0.32)).frame(height: 4)
                    }
                    Capsule().fill(c.textPrimary.opacity(0.15)).frame(height: 4)
                }
                .padding(s.s)
                .background(c.surfaceFocus, in: RoundedRectangle(cornerRadius: s.s))
                HStack {
                    Capsule().fill(c.textPrimary.opacity(0.23)).frame(width: 26, height: 4)
                    Spacer()
                    Capsule().fill(c.accentPrimary).frame(width: 32, height: 10)
                }
            }.padding(s.m)
        }
    }
}
