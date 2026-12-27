import SwiftUI
import DesignKit

struct PreviewSheet<Sample: View>: View {
    let presets: [ThemePreset]
    let finish: SurfaceFinish
    let saved: ThemePreset
    @State var draft: ThemePreset
    @State var dark: Bool
    let apply: (ThemePreset) -> Void
    @ViewBuilder let preview: (Theme) -> Sample
    @Environment(\.dismiss) private var dismiss

    private var mode: ColorScheme { dark ? .dark : .light }
    private var theme: Theme { Theme.resolve(preset: draft, scheme: mode, overrides: nil, finish: finish) }
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }

    var body: some View {
        VStack(spacing: s.m) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").frame(width: 44, height: 44)
                }.accessibilityLabel("Close preview")
                Spacer()
                VStack(spacing: s.xs) {
                    Text(PresetCatalog.theme(for: draft).category.displayName)
                        .font(.caption.weight(.medium)).foregroundStyle(c.textSecondary)
                    Text(draft.displayName).font(.title2.bold())
                }
                Spacer()
                Button { dark.toggle() } label: {
                    Image(systemName: dark ? "moon.fill" : "sun.max.fill")
                        .frame(width: 44, height: 44)
                }.accessibilityLabel(dark ? "Show light preview" : "Show dark preview")
            }.padding(.horizontal, s.m)
            GeometryReader { space in
                ScrollView {
                    preview(theme)
                        .allowsHitTesting(false)
                        .frame(maxWidth: 440)
                        .padding(.horizontal, s.l)
                        .frame(maxWidth: .infinity, minHeight: space.size.height)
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
            DKRule(theme: theme)
            swatches
            ViewThatFits(in: .horizontal) {
                HStack(spacing: s.l) { revert; action }
                VStack { revert; action }
            }.padding(.horizontal, s.l)
        }
        .padding(.top, s.xl)
        .padding(.bottom, s.s)
        .foregroundStyle(c.textPrimary)
        .tint(c.textPrimary)
        .presentationBackground(c.background)
        .environment(\.colorScheme, mode)
    }

    private var swatches: some View {
        ScrollViewReader { scroll in
            ScrollView(.horizontal) {
                HStack(spacing: s.m) {
                    ForEach(presets) { item in
                        let colors = Theme.resolve(preset: item, scheme: mode, overrides: nil, finish: finish).colors
                        Button { draft = item } label: {
                            ZStack {
                                Circle().fill(colors.background)
                                Circle().strokeBorder(c.textPrimary.opacity(0.18))
                                Circle().fill(colors.accentPrimary).padding(s.s)
                                if draft == item {
                                    Image(systemName: "checkmark").font(.headline).foregroundStyle(colors.background)
                                    Circle().inset(by: -3).stroke(c.textPrimary, lineWidth: 2)
                                }
                            }.frame(width: 46, height: 46)
                        }
                        .id(item)
                        .accessibilityLabel(item.displayName)
                        .accessibilityAddTraits(draft == item ? .isSelected : [])
                    }
                }.padding(.horizontal, s.l).padding(.vertical, s.s)
            }
            .scrollIndicators(.hidden)
            .onChange(of: draft, initial: true) { _, id in scroll.scrollTo(id, anchor: .center) }
        }
    }

    private var revert: some View {
        Button { draft = saved } label: {
            Label(saved == draft ? "Current" : saved.displayName,
                  systemImage: saved == draft ? "checkmark.circle.fill" : "arrow.uturn.backward")
                .font(.subheadline.weight(.medium))
                .fixedSize(horizontal: true, vertical: false)
                .frame(minHeight: 44)
        }.disabled(saved == draft)
        .accessibilityLabel(saved == draft ? "Current theme" : "Return to \(saved.displayName)")
    }

    private var action: some View {
        Button {
            if saved == draft { dismiss() } else { apply(draft) }
        } label: {
            Text(saved == draft ? "Done" : "Apply \(draft.displayName)")
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
                .padding(s.l).frame(maxWidth: .infinity)
                .foregroundStyle(c.background)
                .background(c.textPrimary, in: Capsule())
        }
    }
}
