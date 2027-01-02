# Design system

See it live in any build that isn't production: Profile → About DARB → Design
system.

## Direction

DARB is a quiet instrument around a map. The map fills the screen; everything else
floats over it on soft, rounded surfaces and steps aside when asked. Charcoal at
night, warm paper by day, and one red.

What is DARB's own:

**The route sign.** A ring where you start, dots for a road that isn't known yet, and
a red square where you arrive. It is the same sign in the trip panel and on the trip
screen, and Phase 04 can draw it on the map.

**The mark.** The letter د as a road that turns, its last stretch in red: the same red
end as the route sign. It is a letter, so it never mirrors.

**The coordinate canvas.** Before there is map data, the workspace shows what is
already true: meridians, parallels and distances around Baghdad, drawn to scale. No
roads, no rivers, no places.

## Colour

Red means *the way*: the one primary action, the current section, the destination. It
is never a large surface.

| Role | Light | Dark | Use |
| --- | --- | --- | --- |
| `background` | `#F6F4F1` | `#14161A` | Behind everything |
| `surface` | `#FFFFFF` | `#1C1F24` | Cards, bars, panels, sheets |
| `field` | `#F1EEEA` | `#272B31` | What can be filled in or chosen from, notices |
| `control` | `#FFFFFF` | `#3B4048` | The chosen segment |
| `line` | `#E7E3DD` | `#2C3037` | Separators |
| `outline` | `#857F77` | `#7D848D` | Control boundaries (3:1) |
| `ink` | `#1D1B19` | `#F1EFEC` | Main text |
| `inkMuted` | `#5F5A54` | `#A9ADB3` | Secondary text |
| `accent` | `#D02B2E` | `#D02B2E` | Red under white |
| `mapCanvas`, `mapZone`, `mapLine` | | | The coordinate canvas |

A **tone** is a soft fill with the colour that stays legible on it. Report categories
use them: traffic is amber, accident red, hazard yellow, closure slate. Each also has
its own icon and words, so colour never carries the meaning alone.

There is no pure black on white or white on black. Dark surfaces rise by getting
lighter. All text meets WCAG AA: one test checks the palette, another every visible
text against what is painted behind it.

## Type

| Face | Sets |
| --- | --- |
| Vazirmatn | Arabic |
| Figtree | Latin, and all numerals |

The engine picks per letter, so a street name or a number looks the same in both
languages. Three weights: 400 to read, 600 to act on or find, 700 for titles.

| Style | Size | Use |
| --- | --- | --- |
| `displaySmall` | 30 / 700 | Page title. Nothing is larger |
| `headlineSmall` | 22 / 700 | Sheet title |
| `titleLarge` | 18 / 600 | Section title |
| `titleMedium` | 16 / 600 | Names of places, input |
| `titleSmall` | 15 / 600 | Row title |
| `bodyLarge` | 16 / 400 | Hints, empty fields |
| `bodyMedium` | 14 / 400 | Text |
| `bodySmall` | 13 / 400 | Row details |
| `labelLarge` | 16 / 600 | Buttons |
| `labelSmall` | 12 / 600 | Navigation, field labels |

Arabic gets more line height and is never letter-spaced, because spacing breaks its
joined letters. The theme is therefore built for one language at a time.

## Tokens

All in `lib/app/theme/darb_tokens.dart`.

| Token | Values |
| --- | --- |
| `DarbSpace` | 4, 8, 12, 16, 24, 32. Page margin 16 |
| `DarbRadius` | 10 segments and tiles, 14 buttons and fields, 20 cards, 28 sheets |
| `DarbElevation` | `flat` on the page, `floating` over the map, `overlay` over everything |
| `DarbSize` | Touch 52, compact 48. Icons 20 and 24, icon tile 40 |
| `DarbMotion` | 140 ms for feedback, 260 ms for what travels, one curve |

Something inside a rounded surface takes the next smaller radius.

## Motion

- Buttons give way slightly under a finger (to 97 %).
- Sections fade and rise a few pixels. Search rises from the screen it belongs to.
- The navigation mark and the chosen segment slide.
- Swapping turns the control half a turn.
- Search and panel slide off when the map is expanded.
- Theme changes blend.

Everything animates opacity or position only, except the trip panel's height. All of
it is off when the system asks for reduced motion.

## Layout

| Width | Layout |
| --- | --- |
| Below 720 px | Navigation bar below. On the map, the trip panel is docked to it |
| From 720 px | Navigation rail at the start. Search and trip float in a side panel |

Text pages stop at 640 px. From 1.4 times the normal text size, things that stood side
by side stack: options, report categories, a button beside text, the two stops of a
trip. No word of DARB's own text is ever cut in the middle, and a test checks it.

## Components

All in `lib/shared/widgets/` unless noted.

| Component | Use |
| --- | --- |
| `DarbButton.primary` | The one red action on a screen |
| `DarbButton.secondary`, `.quiet` | Other actions. All three can be `compact` |
| `DarbIconButton`, `DarbMapControls` | Icon actions; joined controls over the map |
| `DarbSurface`, `DarbPressable` | The rounded surface; press feedback |
| `DarbIconTile` | Icon on a tone |
| `DarbGroup`, `DarbRow`, `DarbSwitchRow` | Card of rows; row; on/off row |
| `DarbChoice` | Two to four visible options |
| `DarbTextField` | Text input with a clear button and a length limit |
| `DarbName` | Text a person typed, laid out in its own direction |
| `RouteLine` | The route sign |
| `DarbNotice` | What isn't available yet, and when it arrives |
| `DarbEmptyState` | Where content will be |
| `DarbLoading` | Loading state |
| `showDarbSheet`, `confirmWithSheet` | Bottom sheets; asking before what can't be undone |
| `reportIfUnsaved` | A message when something could not be saved |
| `DarbPage`, `DarbSection` | Page with a title; part of a page |
| `DarbNavigation` (`lib/app/shell/`) | Bar and rail |

Icons are Material's *rounded* set. Outlined where there is a filled version for the
active state, filled elsewhere. Only the icons used are shipped.

## Words

Arabic is the first language and is written as Arabic, not translated word for word.
Use standard names for standard actions. Say what happened and what to do next. Every
word and number on screen is true: no sample places, no invented figures.

## Testing a change

```sh
flutter run -t lib/dev/break_ui.dart
```

runs the whole app with a switch between kind data, the worst realistic data, none and
exactly one. Look at the worst case first.
