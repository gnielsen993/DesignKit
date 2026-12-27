# Stack palette review, December 26

[Open the eight-page comparison](ThemeAudit.pdf). Each pair shows light on the left and dark on the right. Page one shows the previous and proposed colors. The next seven pages group possible neighbors by eye. These are SwiftUI renders of the same Progress scene in the lab. The holiday examples show the solid lab colors. The separate cranberry plate experiment has yet to be integrated.

## What earns a tile

Keep a recognizable relationship between the ground and accent in both appearances. A reversal can work when both colors stay visible. Check the preview in isolation and then hide the names and compare the miniatures. Only introduce a sibling if it serves a different preference in both appearances. Preserve saved preset IDs and existing selections during any catalog change.

| Page | Recommendation for review |
|---|---|
| 2 · Blues | Keep Nord for slate and Poolside for saturated aqua. Try Snowmelt as the next Arctic treatment. Ice Lantern competes with it by day and Harbor Rain by night. Hold those two and Glacial Run, which relies on texture to separate it from Poolside. Midnight keeps a deeper blue ground. |
| 3 · Violet and sky | Keep Iris Hour blue with violet accents and Star Orchard teal with amber and gold. Inspect the star overlay against the chart. Treat Lilac Rain as a Lavender refinement. Hold Bellflower. Give Voltage a recognizable yellow cue in light mode and differentiate Ghost Orchid from Vaporwave by day. |
| 4 · Yellow and warm neutrals | Try the purple and lemon reversal as one Lemonade. Keep Gilt Ribbon and drop Honeycomb from the shortlist. Their dark base colors match exactly. Keep Gruvbox distinct through orange. Review Cream beside Sand and repair Serika's weak yellow chart. |
| 5 · Greens | Keep Matcha and Mint Chip. Review Sage and Forest Night first. Hold Frost Fern and Salt Marsh until each has a distinct role. Test Pine Flannel with cranberry, and retain Meadow Light only if the green accent survives at night. |
| 6 · Pinks | Preserve Barbie's strong pink. Compare Bubblegum, Sakura, Rose Gold and Coral without labels before expanding this group. Push Apricot Haze toward peach at night. Fix Rose Dawn's labels before using it as the basis for Alpenglow. |
| 7 · Wine and spice | Keep Oxblood and Ember. Canyon Clay adds a warm ground. Compare Holly Stitch with Oxblood in dark mode and Damson Ink with Orchid Smoke. Hold Pearl Veil until its gradient works behind small text. Dracula has a distinct violet accent on charcoal. |
| 8 · Classics and neutrals | Retain the five classic accent choices. They share a ground deliberately. Revisit Paper versus Charcoal at night. Compare Frostlime to the green group before adding seasonal greens. |

## Evidence and limits

[Pair rankings](Similarity.csv) cover 34 Stack presets and 22 trial entries, including a second Lemonade for comparison. The 1,540 unique pairs are sorted by mean distance. Compare the individual light and dark columns too. Lower is closer. Scores use Euclidean OKLab distance times 100, weighted 40% ground, 20% focus card, 30% accent and 10% primary text. These are review priorities. They do not measure patterns, gradients, legibility or preference.

[Contrast ratios](Contrast.csv) use sRGB relative luminance for resolved ruled colors in both appearances. Screening targets are 3:1 for the chart and check, 4.5:1 for small text. All four revisions clear those base checks. The lowest new chart ratio is 3.09:1 for light Snowmelt. Check thin strokes on device.

- Coral and Serika miss both graphic targets in light mode. Primary text clears both text targets throughout.
- Secondary text misses 4.5:1 on 19 light grounds. On focus cards, review light Rose Dawn, Nord, Gruvbox and Alpenglow, plus dark Serika and Ice Lantern. See the CSV for every combination. The sample uses secondary text on the card. A ground warning matters wherever a host uses that combination.
- Before release, check actual composited pixels over patterns and sheet gradients, selected and disabled controls, custom overrides, accessibility settings and the real Stack and GameDrawer scenes. Verify persistence, restored selections, purchase cancellation and Apply separately. This review covers the Stack palette candidates only.
