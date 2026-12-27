# Theme Lab

[View the winter, holiday and tonal studies](Collections.pdf).

[Compare the custom editor, solids and patterns](Ideas.pdf). [See the compact preview](Compact.pdf). Earlier experiments compared [two galleries](Comparison.pdf) and [navigable previews](PreviewFrames.pdf).

From the DesignKit root with a booted iPhone simulator, run the following with its UDID.

```sh
~/.codex/background-build/run bash Examples/ThemeLab/run.sh "$UDID"
```

## Shortlist study

[Compare all 16 Stack choices in light and dark](Shortlist.png). Open the ellipsis and toggle Full catalog to revisit the 56-entry comparison, or launch with `all`. A selected theme outside the current gallery stays under Saved. GameDrawer has its additional Classic slot. This experiment does not remove any shipped preset or change saved identifiers.

- Soft keeps one cool blue, one blush and one olive. Snowmelt takes the blue slot over Nord and Arctic for this trial.
- Bright keeps Lemonade, Poolside and Barbie. Poolside and Barbie use darker secondary ink by day.
- Dusk keeps Iris Hour, Orchid Smoke and Star Orchard. Orchid Smoke carries more color by day than Ghost Orchid while keeping the plum ground at night.
- Holiday pairs Evergreen with Gilt Ribbon. Cranberry marks distinguish Evergreen from the earlier monochrome greens. Honeycomb shared Gilt Ribbon’s dark colors.
- Classic stays together at the end. Its five choices vary the accent on a shared neutral ground.

On the Stack Progress sample all 32 appearances cleared the base checks described in the [earlier audit](PaletteAudit.md). The audit tables describe the full comparison at the time, before the shortlist refinements. Verify composited controls and host content separately.

## Try the combined picker

Use Categories to jump between the preset families. Tap the saved name to find its tile. Under the ellipsis, switch between Miniatures and Palettes or choose Stack and GameDrawer. The lab also accepts optional launch arguments `game`, `dark` and `palette`.

Display offers Match System, Light and Dark for each sample. Open a tile to start at the current appearance. The title states what Apply will use. Tap the handle to switch or drag toward the chevron to compare. The moon marks dark and the sun marks light. Release near either side to select it. Fast horizontal flicks select by direction. A midpoint tie keeps the starting side. Closing discards the draft.

Apply saves the chosen theme in memory until relaunch. Switching sides and applying also selects that appearance. Returning to the starting side before applying preserves the existing preference, including Match System. Use Display to resume following the system after an explicit change.

## Handle comparison

[Earlier study of current and destination icons](Handle.pdf). Launch with `destination` to reverse the default icons. The 72pt edge picker suggested anchoring the control to the edge and expanding it on touch. The sample tracks the finger directly. On release or tap, the grip and sheet colors ease over 0.40 seconds with Reduce Motion off.

## Appearance picker

Gabe proposed one scene with a light and dark divider. Snapchat informed the compact framing. MD Calculator informed the immediate feedback. Claude’s reversible incognito transition inspired replacing the symbol inside the moving handle. The grip expands during a drag. The dark handle carries a crescent and the light handle carries a sun. The same drag fraction drives the handle fill, the shadow crossing the disc, the rays and the chevron changing sides. Reversing the drag retraces the motion. The title updates on release.

Verified slow releases, a short fast flick, taps, dismissal, applying and reopening, and returning to Match System on the iPhone 18 Pro simulator. Physical haptics and VoiceOver need device checks. Run the nine endpoint checks from this directory with `~/.codex/background-build/run swiftc SnapRule.swift Tests/main.swift -o /private/tmp/theme-snap-check && /private/tmp/theme-snap-check`.

## Winter and holiday studies

The holiday tiles now default to solid colors following the Stack trial. Collections.pdf records the earlier patterned experiment. Winter draws on foliage, ice and mountain light. Holiday explores three original textile patterns. The recording suggested the warmth of holiday pajamas. Pine Flannel layers pine and red thread with gold pinstripes. Holly Stitch draws diamond shapes from individual knit stitches. Gilt Ribbon uses bands of gold. Choose Plaid, Knit or Ribbon in the custom editor to try them on another palette.

In Full catalog, start with Palette pairs. The Lemonade tile there tests a purple night background. Bright retains the catalog version for comparison. See the [palette audit](PaletteAudit.md) and [light and dark samples](ThemeAudit.pdf). The Current and Refined rows in Collections.pdf are historical.

These are static lab groups. No calendar scheduling, catalog changes or automatic theme changes. On iPhone 18 Pro, checked the three textile scenes in both appearances, the tonal comparison, category jumps and selecting Plaid on Honeycomb. Production would need contrast and accessibility checks on real screens.

## Custom and previous studies

Choose Custom in the gallery to start from the active theme or Customize in a compact preview to start from that tile. Accent, background, card and text affect the previewed appearance. The pattern applies to both appearances. Save and apply creates a named copy under Saved for this app until relaunch. Cancel discards changes. This lab does not migrate or modify real saved themes.

The Snapchat recording inspired comparing solids with decorated backgrounds. The first three palettes mix existing anchors. The next three use original drawn backgrounds. They appear in tiles and samples only. Reduce Transparency suppresses decoration. All six are proposals. Check contrast and game number colors before promoting any to the catalog.

On iPhone 18 Pro, checked both editor entry points, changed an accent using the system color grid, changed patterns, saved a copy, and inspected light and dark samples.

## Findings

Gabe chose Miniatures and approved the grouped gallery density on December 26, 2026. Keep three columns at the tested iPhone width and adapt for other sizes. Palettes remains a lab comparison only.

The navigable previews asked people to explore the app while choosing a color. Gabe wants one smaller screen with no switching. Snapchat inspired the compact sheet with the gallery still visible. Stack uses a Progress chart and goal card to show type, accent and surfaces. GameDrawer uses Minesweeper. Each is a static illustration with fictional content. The sheet title and action scale independently.

On iPhone 18 Pro, checked the Sakura preview and Apply, dismissed Rose Gold in dark appearance, and inspected Dracula on the game board.

## Handoff

DesignKit can own both tile designs, the grouped catalog, draft selection, preview appearance and Apply callback. Only the expanded view needs app content. A host supplies a read-only scene for a resolved theme. Stack can supply a simplified Progress snapshot. GameDrawer should supply its configured Classic preset and game pieces. The samples here approximate the actual interfaces using static data. The standalone simulator target is outside the package library.

Real persistence, custom color storage, saved themes, premium access, purchases, widgets and analytics stay with the hosts. Stack must preserve the draft across the Pro route and require explicit Apply. Check Dynamic Type, VoiceOver, real host integration and contrast before shipping.
