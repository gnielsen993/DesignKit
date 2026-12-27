import SwiftUI
import DesignKit

struct PreviewSheet<Sample: View>: View {
    let presets: [ThemePreset]
    let finish: SurfaceFinish
    let saved: ThemePreset
    @State var draft: ThemePreset
    @State var dark: Bool
    @Binding var framed: Bool
    let host: Theme
    let apply: (ThemePreset) -> Void
    @ViewBuilder let preview: (Theme) -> Sample
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.dismiss) private var dismiss

    private var mode: ColorScheme { dark ? .dark : .light }
    private var theme: Theme { Theme.resolve(preset: draft, scheme: mode, overrides: nil, finish: finish) }
    private var c: ThemeColors { theme.colors }
    private var s: SpacingTokens { theme.spacing }

    private var controls: ThemeColors { framed ? c : host.colors }

    var body: some View {
        VStack(spacing: 0) {
            if framed { header }
            stage
            if !framed { header }
            swatches
            ViewThatFits(in: .horizontal) {
                HStack(spacing: s.l) { revert; action }
                VStack { revert; action }
            }
            .padding(.horizontal, s.l)
            .padding(.top, s.s)
            .padding(.bottom, s.s)
        }
        .foregroundStyle(controls.textPrimary)
        .tint(controls.textPrimary)
        .background {
            if framed {
                LinearGradient(colors: [c.accentPrimary.opacity(0.20), c.accentPrimary.opacity(0.06)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
            }
        }
        .presentationBackground(controls.background)
    }

    private var header: some View {
        HStack(spacing: s.xs) {
            Button { dismiss() } label: {
                Image(systemName: "xmark").frame(width: 44, height: 44)
            }.accessibilityLabel("Close preview")
            VStack(alignment: .leading, spacing: 0) {
                Text(PresetCatalog.theme(for: draft).category.displayName)
                    .font(.caption.weight(.medium)).foregroundStyle(controls.textSecondary)
                Text(draft.displayName).font(.title2.bold())
            }
            Spacer(minLength: 0)
            Button { framed.toggle() } label: {
                Image(systemName: framed ? "arrow.up.left.and.arrow.down.right" : "arrow.down.right.and.arrow.up.left")
                    .frame(width: 44, height: 44)
            }.accessibilityLabel(framed ? "Expand preview" : "Frame preview")
            Button { dark.toggle() } label: {
                Image(systemName: dark ? "moon.fill" : "sun.max.fill")
                    .frame(width: 44, height: 44)
            }.accessibilityLabel(dark ? "Show light preview" : "Show dark preview")
        }
        .padding(.horizontal, s.s)
        .padding(.top, framed ? s.l : s.s)
        .padding(.bottom, framed ? s.m : s.xs)
    }

    private var stage: some View {
        GeometryReader { space in
            let inset = framed ? s.l : 0
            let available = space.size.width - inset * 2
            let scale = framed && !size.isAccessibilitySize ? min(1, available / 394, space.size.height / 650) : 1
            let width = min(available / scale, 480)
            let height = space.size.height / scale
            let shape = RoundedRectangle(cornerRadius: framed ? theme.radii.sheet : 0, style: .continuous)
            preview(theme)
                .padding(.top, framed ? s.s : s.xl)
                .frame(width: width, height: height)
                .foregroundStyle(c.textPrimary)
                .tint(c.accentPrimary)
                .environment(\.colorScheme, mode)
                .background(c.background)
                .clipShape(shape)
                .overlay(shape.strokeBorder(c.textPrimary.opacity(framed ? 0.15 : 0)))
                .shadow(color: c.textPrimary.opacity(framed ? 0.08 : 0), radius: s.m, y: s.xs)
                .scaleEffect(scale)
                .frame(width: space.size.width, height: space.size.height)
                .background(framed ? Color.clear : c.background)
                .contentShape(Rectangle())
                .simultaneousGesture(DragGesture(minimumDistance: 25).onEnded { value in
                    let offset = value.translation
                    guard abs(offset.width) > max(45, abs(offset.height)),
                          let index = presets.firstIndex(of: draft) else { return }
                    let target = index + (offset.width < 0 ? 1 : -1)
                    if presets.indices.contains(target) { draft = presets[target] }
                })
        }
        .overlay(alignment: .bottom) {
            if !framed { DKRule(theme: host) }
        }
        .padding(.bottom, framed ? s.m : 0)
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
                                Circle().strokeBorder(controls.textPrimary.opacity(0.18))
                                Circle().fill(colors.accentPrimary).padding(s.s)
                                if draft == item {
                                    Image(systemName: "checkmark").font(.headline).foregroundStyle(colors.background)
                                    Circle().inset(by: -3).stroke(controls.textPrimary, lineWidth: 2)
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
                .foregroundStyle(controls.background)
                .background(controls.textPrimary, in: Capsule())
        }
    }
}
