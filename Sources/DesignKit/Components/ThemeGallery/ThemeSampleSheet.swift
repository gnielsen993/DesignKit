#if os(iOS)
import SwiftUI


struct ThemeSampleSheet<Sample: View, Unlock: View>: View {
    let finish: SurfaceFinish
    let saved: DKThemeChoice
    let item: DKThemeChoice
    let initial: ColorScheme
    let followsSystem: Bool
    let unlocked: Bool
    let canCustomize: Bool
    let unlock: (String) -> Unlock
    let attached: Bool
    let close: () -> Void
    @State private var selection: ColorScheme?
    @State private var editing = false
    let apply: (DKThemeChoice, ColorScheme) -> Void
    @ViewBuilder let preview: (Theme) -> Sample
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var mode: ColorScheme { item.fixedScheme ?? selection ?? initial }
    private var editableCopy: Bool { item.fixedScheme != nil && item.customID != nil }
    private var unchanged: Bool {
        saved.id == item.id && (item.fixedScheme != nil || mode == initial)
    }
    private var caption: String {
        let status = unchanged ? "In use" : "Preview"
        if item.fixedScheme != nil { return status + " · Fixed colors" }
        return followsSystem && mode == initial ? status + " · Match System" : status
    }
    private var theme: Theme { item.resolve(mode, finish) }
    private var c: ThemeColors {
        item.overrides == nil ? theme.colors : DKThemeChoice(base: item.base).resolve(mode, finish).colors
    }
    private var s: SpacingTokens { theme.spacing }

    var body: some View {
        if attached {
            AttachedThemePreview(theme: theme, colors: c, close: close) {
                panel
            }
        } else {
            panel
                .presentationBackground { ThemePreviewGround(theme: theme, colors: c) }
                .presentationDetents([size.isAccessibilitySize ? .large : .fraction(0.69)])
        }
    }

    private var panel: some View {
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
                    Button { close() } label: {
                        Image(systemName: "xmark").font(.subheadline.bold())
                            .frame(width: 44, height: 44)
                    }.accessibilityLabel("Close preview")
                }
            if item.fixedScheme == nil {
                Picker("Preview appearance", selection: Binding(get: { mode }, set: { selection = $0 })) {
                    Text("Light").tag(ColorScheme.light)
                    Text("Dark").tag(ColorScheme.dark)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 280)
                .environment(\.colorScheme, mode)
            }
            AppearanceComparison(item: item, finish: finish,
                                 mode: Binding(get: { mode }, set: { selection = $0 }), preview: preview)
                .frame(minHeight: attached ? 180 : nil)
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
                ThemeCopyEditor(source: item, mode: mode, finish: finish, editingExisting: editableCopy, save: { choice in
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
    }

    @ViewBuilder private var customizeButton: some View {
        if !canCustomize {
            if unlocked { unlock("Customize") }
        } else {
            editButton
        }
    }

    private var editButton: some View {
        Button { editing = true } label: {
            Text(editableCopy ? "Edit" : "Customize").font(.headline)
                .padding(s.l)
                .foregroundStyle(c.textPrimary)
                .background(c.surfaceFocus, in: Capsule())
                .overlay(Capsule().strokeBorder(c.textPrimary.opacity(0.14)))
        }
    }

    @ViewBuilder private var applyButton: some View {
        if unlocked { commitButton } else { unlock("Unlock with Pro") }
    }

    private var commitButton: some View {
        Button {
            if unchanged { close() } else { apply(item, mode) }
        } label: {
            Text(unchanged ? "Done" : "Apply theme")
                .font(.headline)
                .padding(s.l).frame(maxWidth: .infinity)
                .foregroundStyle(c.background)
                .background(c.textPrimary, in: Capsule())
        }
    }
}
#endif
