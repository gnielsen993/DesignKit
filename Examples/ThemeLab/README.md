# Theme Lab

[View the winter, holiday and tonal studies](Collections.pdf).

[Compare the custom editor, solids and patterns](Ideas.pdf). [See the compact preview](Compact.pdf). Earlier experiments compared [two galleries](Comparison.pdf) and [navigable previews](PreviewFrames.pdf).

From the DesignKit root with a booted iPhone simulator, run the following with its UDID.

```sh
~/.codex/background-build/run bash Examples/ThemeLab/run.sh "$UDID"
```

## Customize

Customize sits beside Apply when space permits. Use Color intensity below the theme name to soften or strengthen the current appearance. Tap the percentage to return to Original. A manually chosen color takes priority until its row is reset. A neutral palette with no hue skips the tuner.

The slider scales each anchor's distance from gray in linear RGB while keeping its luminance. Each color stops when a channel reaches the edge of the available range. The editor saves the resulting colors as the new copy’s starting point. The opposite appearance stays intact. Copies are in memory only. See Tests/IntensityChecks.swift for checks on a simulator build with the lab sources, excluding ThemeLab.swift and Tests/main.swift.

## Expressive

Choose Expressive in the ellipsis or launch with `expressive`. [Compare four scenes and their solid controls](Expressive.png). The 48 candidates stay separate until review. Reduce Transparency hides the artwork.

- Star Orchard shares Golden Tide’s colors. The brightest stars sit beside the figure to keep the chart clear.
- Sunfall pairs apricot and plum with a low sun. Polar Silk carries mint ribbons over violet. Koi Pond pairs coral and ivory fish on cool water.
- All three new palettes cleared the spectrum separation thresholds against each other and the 48 candidates. Color distance ignores decoration.
- All eight treatments in both modes cleared the base chart, check and text targets. On the rendered 360 by 480 Progress backgrounds, sampled chart regions cleared 3:1 and heading and figure regions cleared 4.5:1. Verify placement separately on real screens before adopting any artwork.

## All candidates

Choose All candidates in the ellipsis or launch with `candidates`. [Compare the 48 Stack palettes and eight flagged pairs](Candidates.pdf). Classic opens on Forest. Categories jumps between nine families and Holiday. Gilt Ribbon and Evergreen appear once each, under Holiday. The individual reviews retain the alternatives, including Star Orchard in Water for the upcoming expressive round.

All 96 Stack sample renders cleared 3:1 for chart and check and 4.5:1 for both text levels on the base ground and card. The spectrum thresholds flagged eight of 1,128 pairs. The last two pages show both modes for each pair. This review covers the ruled Progress sample only.

- Classic retains all five original palettes. Forest and Stone share the same neutral surfaces, as do Maroon and Walnut. Their accent colors distinguish them.
- Stone, Paper and Graphite flag in all three combinations when lightness is excluded. Lightness is a deliberate part of these neutral palettes.
- Compare Matcha and Cool Sage in both modes, Honeycomb and Gilt Ribbon by day, and Arctic and Snowmelt at night. Keep both yellows for their different dark treatments.

## Clay and wine

Choose Clay and wine in the ellipsis or launch with `clay` to start on Ember in light mode. [Compare five candidates with Rose Gold, two classics and two holiday palettes](ClayReview.png).

- Ember, Dune and Oxblood keep their colors. Canyon Clay and Red Currant (Holly Stitch) get darker secondary text by day. Dune pairs sand with red while Canyon Clay pairs terracotta with amber.
- All ten samples cleared 3:1 for chart and check and 4.5:1 for primary and secondary labels on the ground and card in both modes. Only the two classics, Walnut and Maroon, triggered a similarity check.

## Water review

Choose Water review in the ellipsis or launch with `water` to start on Poolside in light mode. [Compare the three solids with nearby palettes and the patterned alternatives](Water.png).

- Poolside keeps its bright cyan and gains stronger secondary text in light mode. Glacial Run also gets stronger secondary text. Its colors remain close to Poolside (3.4 light, 2.8 dark) and Mint Chip (5.0 light, 4.3 dark).
- Coral Lagoon replaces the contour lines with a solid turquoise ground and pairs it with coral chart and check marks. The distance from Poolside rises to 11.5 light and 9.8 dark.
- Golden Tide uses the same colors as Star Orchard without the stars or gradient. Compare the two as treatments of one palette. Keep Star Orchard in the final exploration of adventurous presets.
- All eight samples cleared 3:1 for chart and check and 4.5:1 for primary and secondary labels on the base ground and card in both modes. These checks exclude decorative overlays. None of the three solids triggered the similarity thresholds with each other or the three neighbors.

## Blues review

Choose Blues review in the ellipsis or launch with `blues` to start on Arctic in light mode. [Compare the six candidates, three neighbors and two alternatives](Blues.png).

- Arctic starts nearly white. Snowmelt carries the blue into the background. Steel Harbor keeps Harbor Rain’s stormy day color, strengthens the secondary text and pairs steel blue with silver at night. The original Harbor Rain and Snowmelt share a cyan accent and score only 1.4 apart in dark mode.
- Midnight keeps a near-black ground at night. Iris Hour carries violet marks on blue in both appearances. Star Orchard uses teal and gold at night. Dracula pairs a gray ground with violet.
- Nord Ink comes from Quiet. Its distance from Snowmelt is 8.7 light and 9.5 dark. Ice Lantern keeps its original color with stronger secondary text for comparison. The original Harbor Rain remains visible as a reference and its light secondary text only reaches 3.72:1.
- All six candidates, the three neighbors and revised Ice Lantern cleared 3:1 for the chart and check and 4.5:1 for both text levels on the sample ground and card in both modes. Steel Harbor raises the night distance from Snowmelt to 9.0. Among the six, only Arctic and Snowmelt flag when lightness is excluded. Their light distance is 10.3 and dark distance is 3.4.

## Orchids review

Choose Orchids review in the ellipsis or launch with `orchids` to start on Ghost Orchid in light mode. [Compare both appearances](Orchids.png). This is a proposal for the lab.

- Ghost Orchid pairs a pale ground with bright magenta. Orchid Smoke adds dusty mauve and a deeper plum card at night. Damson Ink carries a wine tone with stronger secondary text by day.
- Neon Dusk explores a cooler violet ground with pink marks in both appearances. Original Vaporwave remains below for comparison. Its light distance from Ghost Orchid is only 3.1.
- Lilac Rain already appears in Gold and violet. Bellflower falls within the review threshold at 2.97 light and 4.57 dark. Bellflower gets stronger light secondary text here. Pearl Veil appears as a solid to let the burgundy accent stand on its own.
- All eight samples cleared 3:1 for chart and check and 4.5:1 for primary and secondary text against the ground and card in both modes. No pair among the four candidates and Lilac Rain triggered the similarity thresholds.

## Blush review

Choose Blush review in the ellipsis or launch with `blush` to start with Rose Gold in light mode. [Seven candidates](Blush.png) sit above Rose Dawn Ink and the [original palettes](BlushPairs.png). [Compare the pale backgrounds](BlushAlternatives.png). Names identify the studies. The shipping catalog stays intact.

- Rose Gold keeps its exact colors. Sakura Mist takes a cooler pink and a plum night background. The gap from Rose Gold rises from 3.6 to 5.8 by day and from 2.6 to 7.3 at night.
- Coral Reef separates the red accent from Rose Gold and raises light chart contrast from 2.51:1 to 3.34:1. Apricot Silk keeps Apricot Haze’s peach background and moves its night accents from Barbie pink to apricot.
- Barbie, Alpine Rose (Alpenglow) and Rose Dawn Ink keep their main colors with stronger light secondary text. Compare Alpine Rose with Rose Dawn Ink for the muted pink choice. Gabe favors keeping Bubblegum for its recognizable white-pink background. The first row goes from Bubblegum through Sakura Mist to Barbie.
- All seven and Rose Dawn Ink cleared 3:1 for the chart and check and 4.5:1 for primary and secondary text on the sample ground and card in both appearances. None of the 21 pairs among the seven triggered the spectrum review thresholds. These are lab comparisons outside the baseline snapshot.

## Gold and violet

Open Gold and violet from the ellipsis or launch with `gold dark` to start on Voltage. [Six candidates](GoldViolet.png) include the holiday choice Gilt Ribbon. The earlier treatments remain available below the proposed group. These names identify comparisons only.

- [Compare Lemonade against Voltage](Lemonade.png). Voltage stays intact. All Lemonade studies use the same light palette. The original loses violet at night, and the earlier purple reversal echoes Voltage’s yellow night accent. Lemon Zest keeps the original dark ground. Lemon Drop uses a deeper ground, a gold card and stronger violet marks. Gabe prefers Lemon Drop for Lemonade.
- Lilac Rain separates the light palette from Voltage more clearly than Lavender. Their light distance rises from 2.9 to 7.8. Check Lilac Rain against Bellflower before finalizing the violet group.
- Keep both [Honeycomb and Gilt Ribbon](Honeycomb.png). Gabe values Honeycomb’s solid yellow and loves the cream light palette of Gilt Ribbon. Only Honeycomb at night changed. The amber ground and yellow accent bring their dark distance from zero to 11.3. They still flag in light mode at 2.9. Gruvbox Ink retains the orange and strengthens light secondary text on the card from 3.76:1 to 5.21:1.
- Both modes of all six candidates plus Lemon Zest cleared the sample chart and check target of 3:1 and text target of 4.5:1. This review is separate from the baseline spectrum snapshot.

## Quiet review

Open Quiet review in the ellipsis or launch with `quiet` to start with Paper in light mode. [Five Quiet choices](Quiet.png) sit above the four original palettes being reconsidered. [Compare treatments](QuietComparisons.png) against the same Progress scene. Names distinguish the studies in the lab.

- Paper and Cream stay intact. Graphite gives Charcoal a softer gray ground. Its dark distance from Paper rises from 2.9 to 17.0. Both still flag when lightness is excluded. Here brightness is the reason to choose one over the other.
- Serika Gold keeps the yellow night accent. Darker gold raises the light chart from 1.46:1 to 3.42:1. Adjusted secondary ink covers both modes. Nord Ink changes only the light secondary label, improving its card contrast from 4.08:1 to 5.26:1.
- Dune tests a clay accent and a warmer ground for Sand. The distances from Cream rise from 3.8 and 3.0 to 6.7 and 7.3. Gabe likes its distinct edge. It now sits beside Canyon Clay in [Clay and wine](ClayAndWine.png) for comparison.
- Checked 12 ruled sample appearances for the five choices and Dune. The chart on the ground and check on the card cleared 3:1. Primary and secondary text on each surface cleared 4.5:1. The earlier audit still describes the originals.

## Green review

Open Green review from the ellipsis or launch with `greens` to start on Matcha in light mode. [See the proposed six everyday choices and Evergreen](Greens.png). Gabe approved the six everyday greens and one seasonal split. The lighter Sage treatment remains a trial. Other galleries and saved choices remain accessible. No calendar behavior is implied.

- [Compare the light color swaps](MintCheck.png). Cool Sage uses Frostlime’s pale background and card with a softened green accent. Its dark appearance and both appearances of Matcha stay unchanged. The original Sage is in Spectrum. The warmer Matcha and cooler Sage are still close in the score, so compare the actual tiles. No extra tuner was added.
- [Compare the alternatives](GreenAlternatives.png). Meadow Light and Matcha are 13.4 points apart by day and 12.1 at night. Keep both. Sage and Forest Night score 2.5 and 2.4. Try Sage for quiet green. Retain Frost Fern for cool turquoise even though it flags against Sage. Compare Frostlime to the remaining pale choices before deciding whether its brighter accent is enough.
- Plain Pine Flannel and Frost Fern score 1.4 apart in each mode with lightness excluded. Try Evergreen for the holiday role. The everyday collection keeps Mint Chip for vivid mint.
- [Compare Salt Marsh with the marine blue trial](SaltMarsh.png). The original and Frost Fern share their dark accent. The blue trial moves the pair from 8.2 to 13.1 in light and 3.2 to 7.3 in dark. The name distinguishes variants during review. The original remains under Alternatives.
- The six everyday candidates and Evergreen cleared base chart and check contrast of 3:1 and primary and secondary text contrast of 4.5:1 on the sample ground and card in both appearances. Meadow Light and Mint Chip use stronger secondary ink in this study. The earlier spectrum snapshot remains unchanged.

## Spectrum study

[Compare nine families in both appearances](Spectrum.pdf). The PDF shows the original study. The live Spectrum gallery now includes 34 Stack presets and 24 studies with [Dune in Clay and wine](ClayAndWine.png) and the revised dark Honeycomb. The order is hand arranged by color and purpose. Use Categories to jump between families and Display to change appearance without reordering. The ellipsis switches between Expressive, All candidates, Clay and wine, Water review, Blues review, Orchids review, Blush review, Gold and violet, Quiet review, Green review, Spectrum, Full catalog (earlier grouping) and Shortlist. The lab defaults to Spectrum. Launch with `all` or `shortlist` for the earlier comparisons.

Gabe found the shortlist too narrow. Preserve quiet, vivid and distinctive choices within a family. Keep existing favorites reachable. Review the candidates in context before deciding which to combine.

### Review thresholds

[All 1,653 pairs](SpectrumPairs.csv) use the [resolved Stack color snapshot](SpectrumColors.csv). Run `python3 Tests/spectrum.py` here to recalculate from that snapshot. Refresh the snapshot from the ruled Progress sample after any palette change. Scores are 100 times OKLab distance, weighted 40% background, 20% card, 30% accent and 10% primary text. Lower scores mean more similar colors.

These are working thresholds for this catalog. They flag 30 pairs for visual review. No theme is removed by the score.

- Both appearances at or below 5 flags 17 pairs. A cutoff of 4 flags only five and misses Pine Flannel versus Salt Marsh. At 6 it flags 29, including distinct roles like Meadow Light and Mint Chip.
- One appearance at or below 3 adds seven pairs. Inspect that mode. Voltage resembles Lavender by day but has its own electric yellow at night.
- Both appearances at or below 2 after excluding OKLab lightness adds another six pairs. This tests whether brightness accounts for most of the separation. It also flags intentional neutrals, so check the reason for choosing each one.

### First decisions to explore

- Keep Meadow Light, Matcha and Mint Chip for lime, quiet olive and bright mint. Compare Sage to Forest Night. Keep Frost Fern as the cool everyday green and try cranberry Evergreen for holiday instead of plain Pine Flannel. Check Salt Marsh against both.
- Keep Voltage as a reference. The Lemonade trial borrows the same purple-to-yellow accent change even though the ground differs. Explore a golden ground with violet marks in both appearances before accepting the reversal.
- Keep Rose Gold as the warm blush reference when evaluating Sakura and Coral. Preserve Paper and Serika as quiet choices. Serika still needs a stronger light chart. Review repeated roles, patterns and seasonal use even when scores are high.

## Earlier shortlist study

[Compare all 16 Stack choices in light and dark](Shortlist.png). Open the ellipsis and choose Full catalog to revisit the 56-entry comparison, or launch with `all`. A selected theme outside the current gallery stays under Saved. GameDrawer has its additional Classic slot. This experiment does not remove any shipped preset or change saved identifiers.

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
