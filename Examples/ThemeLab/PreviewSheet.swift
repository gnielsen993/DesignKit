import SwiftUI
import DesignKit

struct PreviewSheet<Sample: View>: View {
    let finish: SurfaceFinish
    let saved: LabChoice
    let item: LabChoice
    let initial: ColorScheme
    let followsSystem: Bool
    @State private var selection: ColorScheme?
    @State private var editing = false
    let apply: (LabChoice, ColorScheme) -> Void
    @ViewBuilder let preview: (Theme) -> Sample
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss

    private var mode: ColorScheme { selection ?? initial }
    private var unchanged: Bool { saved.id == item.id && mode == initial }
    private var caption: String {
        let appearance = mode == .dark ? "Dark" : "Light"
        return followsSystem && mode == initial ? appearance + " · Match System" : appearance
    }
    private var theme: Theme { item.resolve(mode, finish) }
    private var c: ThemeColors {
        item.customID == nil ? theme.colors : LabChoice(base: item.base).resolve(mode, finish).colors
    }
    private var s: SpacingTokens { theme.spacing }

    var body: some View {
        VStack(spacing: s.l) {
            VStack(spacing: s.xs) {
                Text(item.displayName)
                    .font(.title2.bold()).lineLimit(2)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text(caption).font(.subheadline.weight(.medium))
                    .foregroundStyle(c.textSecondary)
            }
                .padding(.horizontal, s.xxl)
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay(alignment: .leading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.subheadline.bold())
                            .frame(width: 44, height: 44)
                    }.accessibilityLabel("Close preview")
                }
            AppearanceComparison(item: item, finish: finish,
                                 mode: Binding(get: { mode }, set: { selection = $0 }), preview: preview)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: s.m) {
                    customizeButton.fixedSize(horizontal: true, vertical: false)
                    applyButton
                }
                VStack(spacing: s.s) {
                    customizeButton
                    applyButton
                }
            }
            .sheet(isPresented: $editing) {
                CustomEditor(source: item, mode: mode, finish: finish, save: { choice in
                    editing = false
                    apply(choice, mode)
                }, preview: preview)
            }
        }
        .padding(.horizontal, s.l)
        .padding(.top, s.xl)
        .padding(.bottom, s.s)
        .foregroundStyle(c.textPrimary)
        .tint(c.textPrimary)
        .animation(reduceMotion ? nil : .easeInOut(duration: theme.motion.slow), value: mode)
        .presentationBackground {
            LinearGradient(colors: [c.accentPrimary.opacity(0.24), c.accentPrimary.opacity(0.06)],
                           startPoint: .top, endPoint: .bottom)
                .background(c.background)
                .animation(reduceMotion ? nil : .easeInOut(duration: theme.motion.slow), value: mode)
        }
        .presentationDetents([size.isAccessibilitySize ? .large : .fraction(0.69)])
    }

    private var customizeButton: some View {
        Button { editing = true } label: {
            Text("Customize").font(.headline)
                .padding(s.l)
                .foregroundStyle(c.textPrimary)
                .background(c.surfaceFocus, in: Capsule())
                .overlay(Capsule().strokeBorder(c.textPrimary.opacity(0.14)))
        }
    }

    private var applyButton: some View {
        Button {
            if unchanged { dismiss() } else { apply(item, mode) }
        } label: {
            Text(unchanged ? "Done" : "Apply theme")
                .font(.headline)
                .padding(s.l).frame(maxWidth: .infinity)
                .foregroundStyle(c.background)
                .background(c.textPrimary, in: Capsule())
        }
    }
}
