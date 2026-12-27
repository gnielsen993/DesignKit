# Theme Lab

[View the winter, holiday and tonal studies](Collections.pdf).

[Compare the custom editor, solids and patterns](Ideas.pdf). [See the compact preview](Compact.pdf). Earlier experiments compared [two galleries](Comparison.pdf) and [navigable previews](PreviewFrames.pdf).

From the DesignKit root with a booted iPhone simulator, run the following with its UDID.

```sh
~/.codex/background-build/run bash Examples/ThemeLab/run.sh "$UDID"
```

## Try the combined picker

Use Categories to jump between the preset families. Tap the saved name to find its tile. Under the ellipsis, switch between Miniatures and Palettes or choose Stack and GameDrawer. The lab also accepts optional launch arguments `game`, `dark` and `palette`.

Choose light or dark for gallery thumbnails and the color editor. Tap a tile, then drag across the sample to reveal more light on the left or dark on the right. The divider starts in the middle each time and moves only the mask. VoiceOver offers quarter steps. Applying the theme keeps the host display setting. Close or drag down to discard, or tap Apply theme to update only this lab until relaunch. The two app samples have independent selections.

## Appearance comparison

Gabe proposed comparing one theme across appearances on one fixed scene. The Snapchat sheet informed the framing. The MD Calculator study informed real-time feedback during a drag. Verified on iPhone 18 Pro with Stack and GameDrawer. Checked full light, full dark, dragging back from the exposed grip, closing, applying and reopening. VoiceOver needs a device check.

## Winter and holiday studies

The holiday tiles now default to solid colors following the Stack trial. Collections.pdf records the earlier patterned experiment. Winter draws on foliage, ice and mountain light. Holiday explores three original textile patterns. The recording suggested the warmth of holiday pajamas. Pine Flannel layers pine and red thread with gold pinstripes. Holly Stitch draws diamond shapes from individual knit stitches. Gilt Ribbon uses bands of gold. Choose Plaid, Knit or Ribbon in the custom editor to try them on another palette.

Color studies tint the ground, card, text and accent together. Compare Current and Refined by column. Arctic pairs with Snowmelt, Lemonade with Honeycomb and Lavender with Lilac Rain. The Current row repeats three catalog entries for comparison only. First collection retains the six earlier palettes with working names Apricot Haze, Iris Hour, Meadow Light, Glacial Run, Star Orchard and Pearl Veil.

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
