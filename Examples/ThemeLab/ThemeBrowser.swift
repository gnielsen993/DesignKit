import SwiftUI
import DesignKit

/// Only the enlarged sample needs a host. Browsing never touches ThemeManager.
struct ThemeBrowser<Sample: View, Options: View>: View {
    let catalog: [PresetTheme]
    let finish: SurfaceFinish
    let saved: ThemePreset
    @Binding var palette: Bool
    @Binding var dark: Bool
    let apply: (ThemePreset) -> Void
    @ViewBuilder let preview: (Theme) -> Sample
    @ViewBuilder let options: () -> Options
    @State private var framed = true
    @State private var detail: ThemePreset?
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.colorScheme) private var system

    private var host: Theme { Theme.resolve(preset: saved, scheme: system, overrides: nil, finish: finish) }
    private var s: SpacingTokens { host.spacing }
    private var families: [(PresetCategory, [PresetTheme])] { catalog.groupedByCategory() }

    var body: some View {
        ScrollViewReader { scroll in
            VStack(spacing: s.xs) {
                HStack {
                    Text("Themes").font(.custom("Iowan Old Style", size: 34, relativeTo: .largeTitle))
                    Spacer()
                    Button { dark.toggle() } label: {
                        Image(systemName: dark ? "moon.fill" : "sun.max.fill").frame(width: 44, height: 44)
                    }.accessibilityLabel(dark ? "Preview light" : "Preview dark")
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
                        Label(saved.displayName, systemImage: "checkmark.circle.fill")
                            .foregroundStyle(host.colors.accentPrimary).frame(minHeight: 44)
                    }.accessibilityLabel("Find current theme, \(saved.displayName)")
                }.font(.subheadline.weight(.medium))
                DKRule(theme: host)
                ScrollView {
                    VStack(alignment: .leading, spacing: s.xl) {
                        ForEach(families, id: \.0) { category, entries in
                            VStack(alignment: .leading, spacing: s.m) {
                                Text(category.displayName)
                                    .font(.title3.weight(.semibold))
                                    .accessibilityAddTraits(.isHeader)
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: size.isAccessibilitySize ? 150 : 102),
                                                           spacing: s.m)], spacing: s.l) {
                                    ForEach(entries) { entry in
                                        if let preset = ThemePreset(rawValue: entry.id) {
                                            tile(preset).id(entry.id)
                                        }
                                    }
                                }
                            }.padding(.top, s.m).id(category)
                        }
                    }.padding(.horizontal, s.xs).padding(.bottom, s.xl)
                }.scrollIndicators(.hidden)
            }
            .padding(.horizontal, s.l)
            .padding(.top, s.s)
            .foregroundStyle(host.colors.textPrimary)
            .tint(host.colors.textPrimary)
            .background(host.colors.background.ignoresSafeArea())
            .sheet(item: $detail) { item in
                PreviewSheet(
                    presets: families.flatMap { $0.1 }.compactMap { ThemePreset(rawValue: $0.id) },
                    finish: finish, saved: saved, draft: item, dark: dark, framed: $framed, host: host,
                    apply: { selected in
                        apply(selected)
                        detail = nil
                        scroll.scrollTo(selected.id, anchor: .center)
                    }, preview: preview
                )
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
        }
    }

    private func tile(_ preset: ThemePreset) -> some View {
        let mode: ColorScheme = dark ? .dark : .light
        let theme = Theme.resolve(preset: preset, scheme: mode, overrides: nil, finish: finish)
        let shape = RoundedRectangle(cornerRadius: host.radii.card)
        return Button { detail = preset } label: {
            VStack(spacing: s.s) {
                TileArt(theme: theme, palette: palette)
                    .environment(\.colorScheme, mode)
                    .frame(height: 99)
                    .background(theme.colors.background)
                    .clipShape(shape)
                    .overlay(shape.strokeBorder(host.colors.textPrimary.opacity(0.10)))
                    .overlay {
                        if saved == preset {
                            shape.inset(by: -3).stroke(host.colors.accentPrimary, lineWidth: 2)
                        }
                    }
                Text(preset.displayName).font(.subheadline.weight(.medium))
                    .lineLimit(2).minimumScaleFactor(0.85)
            }
        }.buttonStyle(.plain)
        .accessibilityLabel(preset.displayName)
        .accessibilityAddTraits(saved == preset ? .isSelected : [])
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
