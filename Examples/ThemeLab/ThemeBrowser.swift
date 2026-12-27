import SwiftUI
import DesignKit

/// The experiment owns no defaults, purchase logic or app content.
struct ThemeBrowser<Sample: View, Options: View>: View {
    @Binding var gallery: Bool
    let presets: [ThemePreset]
    let finish: SurfaceFinish
    let saved: ThemePreset
    @Binding var draft: ThemePreset
    @Binding var dark: Bool
    @Binding var detail: ThemePreset?
    let apply: (ThemePreset) -> Void
    @ViewBuilder let preview: (Theme, Bool) -> Sample
    @ViewBuilder let options: () -> Options
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.colorScheme) private var system

    private var mode: ColorScheme { dark ? .dark : .light }
    private var host: Theme { Theme.resolve(preset: saved, scheme: system) }
    private var s: SpacingTokens { host.spacing }
    var body: some View {
        VStack(spacing: s.m) {
            HStack {
                Text("Themes").font(.largeTitle.bold())
                Spacer()
                Button { dark.toggle() } label: {
                    Image(systemName: dark ? "moon.fill" : "sun.max.fill")
                        .frame(width: 44, height: 44).background(host.colors.surfaceControl, in: Circle())
                }
                .accessibilityLabel(dark ? "Preview light" : "Preview dark")
                Button { gallery.toggle() } label: {
                    Image(systemName: gallery ? "rectangle.on.rectangle" : "square.grid.2x2")
                        .frame(width: 44, height: 44).background(host.colors.surfaceControl, in: Circle())
                }
                .accessibilityLabel(gallery ? "Live preview" : "Gallery")
                Menu(content: options) {
                    Image(systemName: "ellipsis").frame(width: 44, height: 44)
                        .background(host.colors.surfaceControl, in: Circle())
                }.accessibilityLabel("Change sample app")
            }
            .padding(.horizontal, s.l)
            if gallery { grid } else { live }
        }
        .padding(.top, s.s)
        .foregroundStyle(host.colors.textPrimary)
        .tint(host.colors.accentPrimary)
        .background(host.colors.background.ignoresSafeArea())
        .sheet(item: $detail) { item in
            let colors = Theme.resolve(preset: item, scheme: mode, overrides: nil, finish: finish).colors
            VStack(spacing: s.l) {
                HStack {
                    Button { detail = nil } label: {
                        Image(systemName: "xmark").frame(width: 44, height: 44)
                    }.accessibilityLabel("Close preview")
                    Spacer()
                    Text(item.displayName).font(.title2.bold())
                    Spacer()
                    Button { dark.toggle() } label: {
                        Image(systemName: dark ? "moon.fill" : "sun.max.fill")
                            .frame(width: 44, height: 44)
                    }.accessibilityLabel(dark ? "Show light sheet" : "Show dark sheet")
                }
                ScrollView { scene(item) }
                    .scrollBounceBehavior(.basedOnSize)
                if item != saved { Text("Current theme: \(saved.displayName)").font(.subheadline).foregroundStyle(colors.textSecondary) }
                action(item, colors: colors)
            }
            .padding(s.l)
            .foregroundStyle(colors.textPrimary)
            .tint(colors.textPrimary)
            .presentationBackground(colors.background)
            .presentationDetents([.fraction(0.76), .large])
            .presentationDragIndicator(.visible)
            .environment(\.colorScheme, mode)
        }
    }

    private var grid: some View {
        ScrollViewReader { scroll in
            VStack(spacing: s.s) {
                HStack {
                    Text("All themes").font(.headline)
                    Spacer()
                    Button {
                        draft = saved
                        scroll.scrollTo(saved, anchor: .center)
                    } label: {
                        Label(saved.displayName, systemImage: "checkmark.circle.fill")
                            .font(.subheadline.weight(.medium)).frame(minHeight: 44)
                    }.accessibilityLabel("Find current theme, \(saved.displayName)")
                }.padding(.horizontal, s.l)
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: size.isAccessibilitySize ? 158 : 104),
                                                   spacing: s.m)], spacing: s.l) {
                        ForEach(presets) { item in
                            let theme = Theme.resolve(preset: item, scheme: mode, overrides: nil, finish: finish)
                            Button {
                                detail = item
                            } label: {
                                VStack(spacing: s.s) {
                                    preview(theme, true)
                                        .environment(\.colorScheme, mode)
                                        .dynamicTypeSize(.medium)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 132)
                                        .background(theme.colors.background)
                                        .clipShape(tile)
                                        .overlay(tile.strokeBorder(host.colors.border))
                                        .overlay { if item == saved { ring } }
                                    Text(item.displayName).font(.subheadline.weight(.medium))
                                        .lineLimit(2).minimumScaleFactor(0.85)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(item.displayName)
                            .accessibilityAddTraits(item == saved ? .isSelected : [])
                            .id(item)
                        }
                    }.padding(s.l)
                }
            }
        }
    }

    private var tile: RoundedRectangle { RoundedRectangle(cornerRadius: host.radii.card) }
    private var ring: some View {
        tile.inset(by: -3).stroke(host.colors.accentPrimary, lineWidth: 2)
    }

    private func scene(_ item: ThemePreset) -> some View {
        let sample = Theme.resolve(preset: item, scheme: mode, overrides: nil, finish: finish)
        let colors = sample.colors
        return preview(sample, false)
            .environment(\.colorScheme, mode)
            .allowsHitTesting(false)
            .padding(s.l)
            .frame(maxWidth: .infinity)
            .background(colors.background, in: tile)
            .overlay(tile.strokeBorder(colors.textPrimary.opacity(0.12)))
    }

    private var live: some View {
        VStack(spacing: s.m) {
            GeometryReader { space in
                ScrollView {
                    scene(draft).padding(.horizontal, s.l)
                        .frame(minHeight: space.size.height)
                        .contentShape(Rectangle())
                        .simultaneousGesture(DragGesture(minimumDistance: 25).onEnded { value in
                            let offset = value.translation
                            guard abs(offset.width) > max(45, abs(offset.height)),
                                  let index = presets.firstIndex(of: draft) else { return }
                            let target = index + (offset.width < 0 ? 1 : -1)
                            if presets.indices.contains(target) { draft = presets[target] }
                        })
                }.scrollBounceBehavior(.basedOnSize)
            }
            ViewThatFits(in: .horizontal) {
                HStack { selection; Spacer(); revert }
                VStack { selection; revert }
            }.padding(.horizontal, s.l)
            ScrollViewReader { scroll in
                ScrollView(.horizontal) {
                    HStack(spacing: s.m) {
                        ForEach(presets) { item in
                            let c = Theme.resolve(preset: item, scheme: mode, overrides: nil, finish: finish).colors
                            Button { draft = item } label: {
                                VStack(spacing: s.s) {
                                    ZStack {
                                        c.background
                                        Circle().fill(c.surface).frame(width: 40)
                                        Circle().fill(c.accentPrimary).frame(width: 27)
                                        if draft == item {
                                            Image(systemName: "checkmark").font(.headline).foregroundStyle(c.background)
                                        }
                                    }
                                    .frame(width: 52, height: 58)
                                    .clipShape(tile)
                                    .overlay(tile.strokeBorder(host.colors.border))
                                    .overlay { if draft == item { ring } }
                                }
                            }
                            .buttonStyle(.plain)
                            .id(item)
                            .accessibilityLabel(item.displayName)
                            .accessibilityAddTraits(draft == item ? .isSelected : [])
                        }
                    }.padding(.horizontal, s.l).padding(.vertical, s.s)
                }
                .scrollIndicators(.hidden)
                .onChange(of: draft, initial: true) { _, id in scroll.scrollTo(id, anchor: .center) }
            }
            action(draft, colors: host.colors).padding(.horizontal, s.l)
        }.padding(.bottom, s.s)
    }

    private var selection: some View {
        VStack(alignment: .leading, spacing: s.xs) {
            Text(draft.displayName).font(.title2.bold())
            Text("Swipe preview to compare").font(.caption).foregroundStyle(host.colors.textSecondary)
        }
    }
    private var revert: some View {
        Button { draft = saved } label: {
            Label(saved == draft ? "Current" : saved.displayName, systemImage: saved == draft ? "checkmark.circle.fill" : "arrow.uturn.backward")
                .font(.subheadline.weight(.medium)).frame(minHeight: 44)
        }.disabled(saved == draft).accessibilityLabel("Return to \(saved.displayName)")
    }
    private func action(_ item: ThemePreset, colors: ThemeColors) -> some View {
        Button { apply(item) } label: {
            Text(saved == item ? "Current theme" : "Apply \(item.displayName)")
                .font(.headline)
                .padding(s.l).frame(maxWidth: .infinity)
                .foregroundStyle(colors.background)
                .background(colors.textPrimary, in: Capsule())
        }.disabled(saved == item)
    }
}
