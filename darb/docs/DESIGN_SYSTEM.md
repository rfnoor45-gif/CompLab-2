# Design system

See it live in any non-production build: Profile → About → Design system.

## Direction

DARB is a **Swiss** typographic poster, set in Arabic and read from the right. A
white sheet, one grotesque, one red, rules instead of boxes, and everything hung
from the starting margin. Nothing is centred, rounded, shaded or tinted for effect.

Keep to that one direction. Cards, soft corners, gradients, a second accent or a
decorative typeface would each undo it.

Three things are DARB's own:

**The folio.** A screen that isn't finished carries the number of the phase that
will build it, set as large as the space allows: 02 on the map, 04 on the trip. The
number is information, not ornament, and it leaves the screen when that phase lands.
The words beside it name the same phase, and a test compares the two.

**The direction sign.** The primary action is shaped like a road sign, pointed at
the end the reader is heading for: left in Arabic, right in English. One per screen.

**The bend.** The mark is the letter د drawn as a road that turns, with its last
stretch in red. It is the app icon, the launch screen and the loading animation. It
is a letter, so it never mirrors.

## Colour

Red means *the way*: the primary action, the current section, the destination. It is
a fill, never text and never decoration.

| Role | Light | Dark | Use |
| --- | --- | --- | --- |
| `background` | `#FFFFFF` | `#0E0F10` | The sheet |
| `tint` | `#F7F7F8` | `#212425` | The one quiet fill: disabled actions |
| `line` | `#D9DBDD` | `#2E3234` | Hairlines |
| `outline` | `#74787B` | `#747B7F` | Resting input line, disabled icons (3:1) |
| `ink` | `#121415` | `#F2F3F3` | Text, section rules, control borders |
| `inkMuted` | `#55595C` | `#A6ACAF` | Secondary text |
| `accent` | `#E4002B` | `#E4002B` | Red |
| `onAccent` | `#FFFFFF` | `#FFFFFF` | Text on red |

Dark is the same sheet printed in negative, for driving at night. Text meets WCAG
AA: one test checks the palette, another every visible text on every screen.
Selected options invert (`background` on `ink`) instead of turning red.

## Type

One family, two weights: IBM Plex Sans Arabic, regular and bold. Hierarchy comes
from size and position. It is a grotesque drawn for Arabic and Latin together, so
mixed text keeps one voice. IBM Plex Sans Condensed Bold is used for the folio and
nothing else.

| Style | Size | Use |
| --- | --- | --- |
| `displaySmall` | 52 | Page title |
| `headlineMedium` | 28 | The question on the map, map message |
| `headlineSmall` | 24 | Sheet and search titles |
| `titleLarge` | 20 | Names of places, text input |
| `labelLarge` | 17 | Buttons |
| `titleSmall` | 15 | Section and row titles |
| `bodyMedium` | 15 | Text |
| `bodySmall`, `labelMedium` | 13 | Row details, navigation |

Arabic is never letter-spaced, because spacing breaks its joined letters, and it
gets more line height than English. The theme is therefore built for one language at
a time. Titles and the map question grow less than other text when the person asks
for larger text, because they start several times larger.

## Structure

- **Margin:** 16. Titles, rules, rows, icons and controls all start on it.
- **Rules:** a 2 px ink rule opens a section. A 1 px line separates rows.
- **Grid:** four columns. The map shows them, and the navigation bar stands on the
  same four.
- **Corners:** square.
- **Spacing:** 4, 8, 12, 16, 24, 32, 48.
- **Touch targets:** 52.
- **Motion:** 140 ms and 240 ms with one curve. Zero when the system asks for
  reduced motion. No ripple shaders, for the sake of mid-range GPUs.

Below 720 px wide, sections are in a bar at the bottom. From 720 px they move to a
rail on the starting side, and the map gets a side panel. From 600 px of page width,
a section sets its title beside its content: one third to two thirds. Pages stop at
880 px and leave the far side empty.

A red segment travels along the edge of the navigation to the current section, like a
position on a route.

## Components

All in `lib/shared/widgets/`.

| Component | Use |
| --- | --- |
| `DarbFolio` | Phase number on unfinished parts |
| `DarbNotice` | Folio with words: what isn't ready and what will come |
| `DarbButton.sign` | The one primary action |
| `DarbButton.outlined`, `.quiet` | Secondary and tertiary actions |
| `DarbIconButton` | Icon-only action; needs a spoken label. At a margin, align its icon to that margin |
| `DarbPage`, `DarbSection` | Scrolling page with a title; part of a page under a rule |
| `DarbRowGroup`, `DarbRow` | Ruled rows; one row, with an optional second column |
| `DarbTextField` | Text input on a line, with a clear button |
| `DarbChoice` | Two to four visible options |
| `showDarbSheet`, `confirmWithSheet` | Sheets; confirmation of what can't be undone |
| `showDarbMessageOn` | Short message after an action |
| `DarbMark`, `DarbLoading` | Mark; loading state |

Icons are Material's *sharp* set. Only the icons used are shipped. Use one where it
tells things apart, not in front of every row.

## Words

Standard names for standard actions. Say what happened and what to do next. Every
word and number on screen is real: no sample places, no invented figures, no labels
that only fill space. Arabic is written as Arabic, not translated word for word from
English.
