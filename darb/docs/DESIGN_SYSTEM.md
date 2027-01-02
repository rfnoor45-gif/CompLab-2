# Design system

See it live in any non-production build: Profile → About → Design system.

## Identity

Two ideas carry DARB. Everything else stays quiet so they can be seen.

**The bend.** The mark is the letter د drawn as a road that turns, with its last
stretch in red. It is the app icon, the loading animation and, very large and
without its red, the empty map workspace. It is a letter, so it never mirrors.

**The direction sign.** The primary action is shaped like a road sign, pointed at
the end the reader is heading for: left in Arabic, right in English. One per
screen.

## Colour

Cool neutrals and one red. Red means *the way*: the primary action, the current
section, the destination. It is not decoration.

| Role | Dark | Light | Use |
| --- | --- | --- | --- |
| `background` | `#0E0F10` | `#F1F2F2` | Behind everything |
| `surface` | `#17191A` | `#FFFFFF` | Panels, bars, fields |
| `surfaceRaised` | `#212425` | `#E6E8E9` | Notices, disabled fills |
| `line` | `#2E3234` | `#D3D7D9` | Decorative hairlines |
| `outline` | `#747B7F` | `#7B8387` | Control boundaries (3:1) |
| `ink` | `#F2F3F3` | `#121415` | Main text |
| `inkMuted` | `#A6ACAF` | `#50575B` | Secondary text |
| `accent` | `#D92B26` | `#D92B26` | Red fills |
| `onAccent` | `#FFFFFF` | `#FFFFFF` | Text on red |
| `accentInk` | `#FF6A61` | `#B81F1B` | Red text and small icons |

Text pairs meet WCAG AA; `test/unit/design_system_test.dart` fails if a change
breaks that. Selected options invert (`background` on `ink`) instead of turning
red.

## Type

| Face | Used for |
| --- | --- |
| Alexandria (variable) | Titles |
| IBM Plex Sans Arabic (400, 500, 600) | Text, labels, controls |

Each covers Arabic and Latin, so mixed text keeps one voice. Arabic is never
letter-spaced, because spacing breaks its joined letters, and it gets more line
height than English. The theme is therefore built for one language at a time.

## Measures

- Spacing: 4, 8, 12, 16, 24, 32, 48.
- Corners: 4 on controls and panels, 12 on sheets.
- Touch targets: 52.
- Hairlines instead of shadows.
- Motion: 140 ms and 240 ms with one curve. Zero when the system asks for reduced
  motion. No ripple shaders, for the sake of mid-range GPUs.

## Layout

Below 720 px wide, sections are in a bar at the bottom. From 720 px they move to a
rail on the starting side, and the map gets a side panel. Text pages stop at
640 px.

In both, a red segment travels along a hairline to the current section, like a
position on a route.

## Components

All in `lib/shared/widgets/`.

| Component | Use |
| --- | --- |
| `DarbButton.sign` | The one primary action |
| `DarbButton.outlined`, `.quiet` | Secondary and tertiary actions |
| `DarbIconButton` | Icon-only action; needs a spoken label |
| `DarbPanel`, `DarbRowGroup`, `DarbRow` | Cards, grouped rows, one row |
| `DarbTextField` | Text input with a clear button |
| `DarbChoice` | Two to four visible options |
| `DarbNotice` | Says what isn't ready and what will come |
| `showDarbSheet`, `confirmWithSheet` | Sheets; confirmation of what can't be undone |
| `showDarbMessageOn` | Short message after an action |
| `DarbPage`, `DarbSection` | Scrolling page with a title; titled group |
| `DarbMark`, `DarbLoading` | Mark; loading state |

Icons are Material's *sharp* set, which suits the square corners. Only the icons
used are shipped.

## Words

Standard names for standard actions. Say what happened and what to do next. Arabic
is written as Arabic, not translated word for word from English.
