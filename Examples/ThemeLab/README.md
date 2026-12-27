# Theme Lab

[See the compact preview](Compact.pdf). Earlier experiments compared [two galleries](Comparison.pdf) and [navigable previews](PreviewFrames.pdf).

From the DesignKit root with a booted iPhone simulator, run the following with its UDID.

```sh
~/.codex/background-build/run bash Examples/ThemeLab/run.sh "$UDID"
```

## Try the combined picker

Use Categories to jump between the preset families. Tap the saved name to find its tile. Under the ellipsis, switch between Miniatures and Palettes or choose Stack and GameDrawer. The lab also accepts optional launch arguments `game`, `dark` and `palette`.

Choose light or dark in the gallery. Tap a tile for one still scene. Close or drag down to discard, or tap Apply theme to update only this lab until relaunch. The two app samples have independent selections.

## Findings

Gabe chose Miniatures and approved the grouped gallery density on December 26, 2026. Keep three columns at the tested iPhone width and adapt for other sizes. Palettes remains a lab comparison only.

The navigable previews asked people to explore the app while choosing a color. Gabe wants one smaller screen with no switching. Snapchat inspired the compact sheet with the gallery still visible. Stack uses a Progress chart and goal card to show type, accent and surfaces. GameDrawer uses Minesweeper. Each is a static illustration with fictional content. The sheet title and action scale independently.

On iPhone 18 Pro, checked the Sakura preview and Apply, dismissed Rose Gold in dark appearance, and inspected Dracula on the game board.

## Handoff

DesignKit can own both tile designs, the grouped catalog, draft selection, preview appearance and Apply callback. Only the expanded view needs app content. A host supplies a read-only scene for a resolved theme. Stack can supply a simplified Progress snapshot. GameDrawer should supply its configured Classic preset and game pieces. The samples here approximate the actual interfaces using static data. The standalone simulator target is outside the package library.

Real persistence, custom colors, saved themes, premium access, purchases, widgets and analytics stay with the hosts. Stack must preserve the draft across the Pro route and require explicit Apply. Check Dynamic Type, VoiceOver, real host integration and contrast before shipping.
