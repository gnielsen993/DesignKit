# Theme Lab

Open [the comparison](Comparison.pdf) for iPhone 18 Pro simulator renders of the two approaches. This standalone experiment sits outside the library target. It uses the real preset resolver with sample SwiftUI content. No app data, saved defaults, widgets, analytics, purchases or custom colors are involved.

From the DesignKit root, with a booted iPhone simulator, run the following with its UDID.

```sh
~/.codex/background-build/run bash Examples/ThemeLab/run.sh "$UDID"
```

The two rectangles switch from gallery to live. The grid switches back. Use the sun or moon for preview appearance and the ellipsis for Stack or GameDrawer. Swipe the live scene or tap a swatch. Apply only lasts until relaunch. Optional launch arguments include `game live dark dracula` or `detail sakura`.

## What we learned

Snapchat’s tile grid and enlarged sheet suggested A. MD Calculator’s stationary sample suggested B. On this phone A shows 12 named options. B shows six full swatches. Starting on Forest, open and close Sakura, Poolside and Lemonade in A, six taps. In B, tap the three swatches then return to Forest, four taps. This is a scripted comparison with adjacent presets. Reaching Dracula from Forest already needs a scroll in B. The game grid shows the shape of the board well but needs the enlarged preview to judge number colors.

Try a gallery that opens directly into the live comparison next. Preserve the gallery scroll offset and offer an immediate return to the current theme. This combination has not been tested.

## Handoff

- DesignKit can own the catalog layout, draft ID, temporary scheme, saved marker, preview presentation and Apply callback. Keep the existing picker available until both apps adopt the replacement.
- Give each app the resolved theme, appearance and compact or full format. Supply a lightweight sample without fetching data or mutating the global manager. Exercise previews should use Stack's real training roles. GameDrawer should supply its configured Classic slot and a board with a wider range of digits.
- Each host owns allowed presets, custom overrides and persistence. Stack also handles Pro, cancellation, restore, returning to the same draft and saved feedback. Returning from purchase still requires Apply.
- Verify real app integrations, Dynamic Type, VoiceOver, custom themes and reduced motion before shipping. The menu and layout switch are comparison controls only.
