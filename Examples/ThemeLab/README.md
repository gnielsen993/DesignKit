# Theme Lab

[Compare the expanded previews](PreviewFrames.pdf) across Train, Progress, Home and Minesweeper. [Compare the original galleries](Comparison.pdf). The [first experiment](https://github.com/gnielsen993/DesignKit/tree/2dedd3e/Examples/ThemeLab) compared separate gallery and live modes.

From the DesignKit root with a booted iPhone simulator, run the following with its UDID.

```sh
~/.codex/background-build/run bash Examples/ThemeLab/run.sh "$UDID"
```

## Try the combined picker

Use Categories to jump between the preset families. Tap the saved name to find its tile. Under the ellipsis, switch between Miniatures and Palettes or choose Stack and GameDrawer. The lab also accepts optional launch arguments `game`, `dark` and `palette`.

Tap a tile to open the sample. Use the diagonal arrows to switch between framed and edge-to-edge views. In Stack, tap Home, Train or Progress to change scenes. Swipe across the scene or tap a swatch to compare. The sun or moon in the sheet changes only the sample. Return to the saved preset using its name. Close to discard changes or Apply to update the lab until relaunch. The two app samples have independent selections.

## Findings

Gabe chose Miniatures and approved the density shown in the comparison on December 26, 2026. Preserve the grouped layout and three columns at the tested iPhone width. Keep adaptive sizing. Palettes remains a lab comparison only.

Numbers and controls repeated across every tile made the old grid hard to scan. Snapchat inspired the simpler anonymous miniature and the jump in detail on opening a theme. The second option uses overlapping shapes for ink, surface and accent. The MD Calculator study inspired changing palettes against fixed content. Retain the category order from DesignKit. Miniatures show contrast between roles better. Palettes emphasize the accent.

On iPhone 18 Pro, checked jumping to Sweet and Moody, selecting Sakura, swiping to Rose Gold, returning to Forest, toggling dark, dismissing back to Sweet, and swiping from Dracula to Gruvbox before applying in the game sample. This is simulator testing, with no user preference study.

## Expanded preview comparison

A borrows the inset and themed surroundings from Snapchat. It keeps the simulated app navigation separate from the real picker actions. B uses MD Calculator’s stable control area beneath a full-width scene. It shows type at actual size, though the fixed controls can be bright against a dark draft. The choice remains open.

On iPhone 18 Pro, switched frames on Sakura in Train and Progress, changed to Home and swiped to Rose Gold in dark appearance, returned to Forest and closed. Checked both layouts on Minesweeper and applied Dracula to the lab.

## Handoff

DesignKit can own both tile designs, the grouped catalog, draft selection, preview appearance and Apply callback. Only the expanded view needs app content. A host supplies a read-only scene for a resolved theme. Stack should reuse the workout header, exercise rail and set card. GameDrawer should supply its configured Classic preset and game pieces. The samples here approximate the actual interfaces using static data. The standalone simulator target is outside the package library.

Real persistence, custom colors, saved themes, premium access, purchases, widgets and analytics stay with the hosts. Stack must preserve the draft across the Pro route and require explicit Apply. Check Dynamic Type, VoiceOver, real host integration and contrast before shipping.
