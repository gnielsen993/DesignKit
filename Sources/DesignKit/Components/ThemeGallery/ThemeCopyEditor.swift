#if os(iOS)
import SwiftUI

struct ThemeCopyEditor<Sample: View>: View {
    let source: DKThemeChoice
    let mode: ColorScheme
    let finish: SurfaceFinish
    var editingExisting = false
    let save: (DKThemeChoice) -> Void
    @ViewBuilder let preview: (Theme) -> Sample
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var intensity = 0.0
    @State private var changes = ThemeColorOverrides()

    private var original: Theme { source.resolve(mode, finish) }
    private var tuned: DKThemeChoice {
        PaletteIntensity.tune(source, mode: mode, finish: finish, amount: intensity)
    }

    private var draft: DKThemeChoice {
        var choice = tuned
        var colors = mode == .dark ? choice.dark : choice.light
        if changes.background != nil || changes.textPrimary != nil { colors.textSecondary = nil }
        if let value = changes.accentPrimary { colors.accentPrimary = value }
        if let value = changes.background { colors.background = value }
        if let value = changes.surface { colors.surface = value }
        if let value = changes.textPrimary { colors.textPrimary = value }
        choice.replace(colors, for: mode)
        return choice
    }

    private var canSave: Bool {
        let colors = draft.resolve(mode, finish).colors
        func luminance(_ color: Color) -> Double {
            let rgb = color.resolve(in: EnvironmentValues())
            return 0.2126 * Double(rgb.linearRed) + 0.7152 * Double(rgb.linearGreen) + 0.0722 * Double(rgb.linearBlue)
        }
        let text = luminance(colors.textPrimary)
        return [colors.background, colors.surfaceFocus].allSatisfy { color in
            let surface = luminance(color)
            return (max(text, surface) + 0.05) / (min(text, surface) + 0.05) >= 4.5
        }
    }

    var body: some View {
        let theme = draft.resolve(mode, finish)
        let c = tuned.resolve(mode, finish).colors
        let s = original.spacing
        NavigationStack {
            ScrollView {
                VStack(spacing: s.m) {
                    preview(theme)
                        .dynamicTypeSize(.large)
                        .frame(width: 360, height: 480)
                        .foregroundStyle(theme.colors.textPrimary)
                        .background { theme.colors.background }
                        .environment(\.colorScheme, mode)
                        .clipShape(RoundedRectangle(cornerRadius: theme.radii.sheet))
                        .scaleEffect(0.52).frame(width: 188, height: 250)
                        .allowsHitTesting(false).accessibilityHidden(true)
                    TextField("Theme name", text: $name).textFieldStyle(.roundedBorder)
                    if PaletteIntensity.hasColor(original.colors) {
                        intensityControl.padding(.vertical, s.s)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Colors").font(.headline)
                        Text("These colors stay the same in light and dark mode.")
                            .font(.subheadline).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        row("Accent", $changes.accentPrimary, c.accentPrimary)
                        DKRule(theme: original)
                        row("Background", $changes.background, c.background)
                        DKRule(theme: original)
                        row("Card", $changes.surface, c.surfaceFocus)
                        DKRule(theme: original)
                        row("Text", $changes.textPrimary, c.textPrimary)
                    }
                    if !canSave {
                        Text("Increase contrast between text and the background or card to save.")
                            .font(.subheadline)
                    }
                    Button("Reset to " + source.displayName) {
                        intensity = 0
                        changes = ThemeColorOverrides()
                    }.frame(minHeight: 44)
                }.padding(s.l)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(editingExisting ? "Edit Theme" : "Custom").navigationBarTitleDisplayMode(.inline)
            .onAppear { if editingExisting && name.isEmpty { name = source.displayName } }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save and apply") {
                        var choice = draft.fixedCopy(for: mode, finish: finish)
                        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        let fallback = editingExisting ? source.displayName : "My " + source.displayName
                        choice.name = String((title.isEmpty ? fallback : title).prefix(32))
                        if !editingExisting { choice.customID = UUID() }
                        save(choice)
                    }.disabled(!canSave)
                }
            }
        }
        .tint(Theme.resolve(preset: .forest, scheme: mode).colors.textPrimary)
        .preferredColorScheme(mode)
    }

    private var intensityControl: some View {
        let value = Int((intensity * 100).rounded())
        let label = value == 0 ? "Original" : String(format: "%+d%%", value)
        return VStack(spacing: original.spacing.xs) {
            HStack {
                Text("Color intensity").font(.headline)
                Spacer()
                Button { intensity = 0 } label: {
                    HStack(spacing: original.spacing.xs) {
                        if value != 0 { Image(systemName: "arrow.uturn.backward") }
                        Text(label)
                    }
                }
                    .font(.subheadline.weight(.medium))
                    .frame(minHeight: 44)
                    .accessibilityLabel("Reset intensity")
                    .accessibilityValue(label)
            }
            Slider(value: Binding(get: { intensity }, set: { intensity = ($0 * 100).rounded() / 100 }), in: -1...1) {
                Text("Color intensity")
            } minimumValueLabel: {
                Image(systemName: "drop")
            } maximumValueLabel: {
                Image(systemName: "drop.fill")
            }
            .accessibilityValue(label)
        }
    }

    private func row(_ title: String, _ value: Binding<Color?>, _ fallback: Color) -> some View {
        HStack {
            ColorPicker(title, selection: Binding(get: { value.wrappedValue ?? fallback },
                                                  set: { value.wrappedValue = $0 }), supportsOpacity: false)
            if value.wrappedValue != nil {
                Button { value.wrappedValue = nil } label: {
                    Image(systemName: "arrow.uturn.backward").frame(width: 44, height: 44)
                }.accessibilityLabel("Reset " + title)
            }
        }.frame(minHeight: 48)
    }
}
#endif
