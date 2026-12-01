# The ruled design language

The look every app is moving to, starting with Stack 2.2 (decided with Gabe on
2026-11-30). This is the reference for adopting it in GameKit and HabitsTracker
and for judging new components. Stack's `DESIGN.md` is the fullest worked
example.

## In one paragraph

Two tones per screen: the ground and the card. Content that belongs together
as one unit is a card, filled with the theme's own card colour and outlined by
a hairline. Everything else sits flat on the ground, separated by that same
hairline. Controls (keys, fields, chips) take the tone they are not sitting on.
No coloured discs behind icons, no shadows, no boxes of different widths side
by side. Settings are borderless groups of one-line rows. Every colour comes
from the preset or the user's custom theme; nothing here picks a grey.

## Why, and what was rejected

Built as five versions on the simulator before settling. The rejections are
the useful part:

| Tried | Why it went |
|---|---|
| Cards with a one-point border on a contrasting fill (the old default) | Three tones (ground, card, rim). Grey boxes of different widths stacked on black read as a settings screen; the inset-grouped list *is* the Settings app's style. |
| Everything flat, no cards | "Too similar through everything". The live unit (Stack's live set) lost its weight. |
| One surface lifted with an accent tint | The tint "just doesn't work" in places. |
| One neutral grey highlight | "Very standout with all the accents", and "a pink/barbie may not have grey". |
| Cards outlined by a rim lit at the top | Kept the outline idea, dropped the rims on every card. |

What stayed: the rule between items ("smooth yet stable"), and an outline on a
card that stands alone, like an iOS notification.

## The pieces

| API | Use |
|---|---|
| `SurfaceFinish.ruled` | Set on the app's `ThemeManager` (`surfaceFinish = .ruled`) at launch. `.standard` is the old look and stays the package default until each app adopts. |
| `dkSurface(.focus, theme:)` | The one card on a screen: card colour, hairline outline. |
| `dkSurface(.group, theme:)` | A list of rows that belong together, such as a settings section. Filled, never outlined, because several sit on one screen. |
| `dkSurface(.container, theme:)` / `DKCard` | Anything else: flat on the ground with a rule beneath it. Flat content takes no horizontal inset of its own (`DKCard` drops it under ruled), so it lines up with the screen margin. |
| `DKRule(theme:)` | Every divider. A plain `Divider()` ignores the theme. |
| `theme.ruleColor` | The hairline colour, for anything drawing its own outline. |
| `theme.controlFill(inCard:)` | A control's fill: card colour on the ground; inside a card, a quiet step of the card toward the text colour (never the ground: black inside grey reads as a hole). |
| `DKThemePicker` | Redesigned for the language: one scrolling page, presets as tiny app screens three across, the selection as a ring and a check, custom colours as a group of rows. Same initializer as before. |

## What the finish does to colour

Only one thing: in dark mode a neutral near-black ground (the classic family's
`#090909`) deepens to true black. Identity presets (Dracula's slate, the bright
family's colours) keep their grounds, and a user's custom background always
wins. Containers take the ground, controls and cards take the card colour. The
finish never invents a colour.

## Adopting it in an app

1. Set `surfaceFinish = .ruled` where the app creates its `ThemeManager`; if a
   widget resolves the theme, pass `finish: storage.loadSurfaceFinish()`.
2. Replace every hand-drawn `background(surface) + clipShape + stroke(border)`
   with `dkSurface(role:)`, and every `Divider()` with `DKRule`.
3. One screen margin for every top-level screen (Stack uses 20 points), and
   no extra horizontal inset on anything flat inside it.
4. Decide each screen's one card (`.focus`). Most screens have one; many have
   none.
5. Route control fills through `controlFill(inCard:)`.
6. Settings: one-line rows (48 points, plain accent icon, value on the right,
   chevron when it navigates), grouped with `.group`, equal widths. A choice of
   a few values is one menu row (value and an up-down chevron, the choices in
   a menu over the row), not a segmented control in a box. Stack's
   `SettingsGroup` and `SettingsRowLabel` are the pattern; they move into
   DesignKit once a second app uses them (the two-app rule).
7. Look at every screen in a dark classic preset, a light preset, a bright
   preset (Barbie) and an identity preset (Dracula) before calling it done.

## Open

- Light mode: a white card on an off-white ground needs its hairline to show;
  judged on Stack only so far.
- `SettingsGroup` / `SettingsRowLabel` are app code in Stack until a second app
  adopts them.
