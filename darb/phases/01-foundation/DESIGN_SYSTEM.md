# DARB design system

The ideas behind it are in `DESIGN_IDENTITY.md`. See it live in any build that isn't
production: Profile → About DARB → Design system.

## Colour

Roles in `lib/app/theme/darb_colors.dart`. Widgets use roles, never hex values.

| Role | Light | Dark | Use |
| --- | --- | --- | --- |
| `page` | `#F4F1EC` | `#111213` | Behind everything |
| `surface` | `#FFFFFF` | `#191B1C` | Groups, bars, sheets |
| `field` | `#EFEBE4` | `#26292B` | Quiet fills inside a surface, notices |
| `line` | `#E2DCD2` | `#2D3032` | Separators |
| `outline` | `#847D73` | `#7C7F80` | Edges that identify a control (3:1) |
| `ink` | `#1A1A19` | `#EFEDE8` | Text and icons |
| `inkMuted` | `#5C5852` | `#A8A6A1` | Secondary text |
| `solid` / `onSolid` | `#1A1A19` / `#F7F5F1` | `#E2DFD8` / `#151617` | The one heavy element |
| `accent` | `#D8232A` | `#D8232A` | The way. See the identity |
| `mapLand`, `mapRoad`, `mapEdge`, `mapLane` | | | The road drawing, later the map style |

A **tone** is a soft fill with the colour that stays legible on it. Report categories use
them: traffic amber, accident red, hazard yellow, closure slate. Each also has its own
icon and words, so colour never carries the meaning alone.

## Type

| Style | Size / weight | Face in Arabic | Use |
| --- | --- | --- | --- |
| `displaySmall` | 32 / 700 | Kufam | Page title. Nothing is larger |
| `headlineSmall` | 23 / 700 | Kufam | Sheet title |
| `titleLarge` | 20 / 600 | Kufam | Search on the map, search page |
| `titleMedium` | 17 / 600 | Vazirmatn | Names of stops, input |
| `titleSmall` | 15 / 600 | Vazirmatn | Row titles |
| `bodyLarge` | 16 / 400 | Vazirmatn | Hints, empty stops |
| `bodyMedium` | 15 / 400 | Vazirmatn | Text |
| `bodySmall` | 13 / 400 | Vazirmatn | Row details |
| `labelLarge` | 16 / 600 | Vazirmatn | Buttons |
| `labelMedium` | 14 / 600 | Vazirmatn | Quiet headings above a part |
| `labelSmall` | 12 / 600 | Vazirmatn | Navigation |

Three weights: 400 to read, 600 to find or act on, 700 for titles. Arabic has more line
height and is never letter-spaced, because spacing breaks its joined letters. Phase
numbers are joined to their word, so that no line begins with a lone "02".

## Measures

In `lib/app/theme/darb_tokens.dart`.

| Token | Values |
| --- | --- |
| `DarbSpace` | 4, 8, 12, 16, 24, 32. The margin is 16 |
| `DarbRadius` | 8 tiles, 12 controls, 16 groups, 24 sheets |
| `DarbElevation` | `flat`, `floating` over the map, `sheet` |
| `DarbSize` | Main control 56, others 48. Icons 20 and 24, tiles 44 |
| `DarbMotion` | 140 ms for feedback, 260 ms for what travels, one curve |

Hairlines start where the text starts and stop at the margin. There are no boxes around
things that a hairline can separate.

## Icons

One set, from one hand, on one grid: 29 icons in a 6 KB font of DARB's own. Line icons
by default. Filled ones mark the current section or stand on a tone. Only arrows that
point along the reading direction mirror.

To add one, put its SVG in `tool/icons/` and run `python3 tool/build_icons.py`. Material
icons are not used in DARB's code; a test checks it.

## Layout

**Phones.** The map fills the screen. A sheet lies over it with three positions: lowered
to the search bar, resting, and raised. It follows the finger, and a button on the map
moves it for those who can't drag. Search never leaves the screen.

**From 720 px.** Navigation becomes a rail at the start. The sheet becomes a panel beside
the map.

**Pages** stop at 640 px.

**From 1.4 times the normal text size**, things that stood side by side stack. No word of
DARB's own text is ever cut in the middle.

### Ready for the map

| What Phase 02 needs | Where it is |
| --- | --- |
| A place to draw | `MapSurface`, one method |
| How much is covered, on every frame, without rebuilds | `obscured`, a `ValueListenable<EdgeInsets>` |
| More room for the map | `_restingMap` in `HomeScreen`: one number |
| More controls | The list in `DarbMapControls` |
| First colours for the map style | `mapLand`, `mapRoad`, `mapEdge`, `mapLane` |

## Components

In `lib/shared/widgets/` unless noted.

| Component | Use |
| --- | --- |
| `DarbLogo` | The only way to show the logo |
| `DarbButton.primary` | The one solid button on a screen |
| `DarbButton.secondary`, `.quiet` | Other actions |
| `DarbIconButton`, `DarbMapControls` | Icon actions; controls over the map |
| `DarbRow` | One fact or one thing to open |
| `DarbRows`, `DarbGroup` | Rows with hairlines; the same on a surface |
| `DarbSwitchRow` | A setting that is on or off |
| `DarbEmptyState` | Where content will be. Looks like the row it stands for |
| `DarbNotice` | What isn't available and when it arrives |
| `RouteLine`, `RouteSteps` | The route sign; steps in order |
| `DarbTextField` | Text input |
| `DarbName` | Text a person typed, laid out in its own direction |
| `showDarbSheet`, `showDarbPicker`, `confirmWithSheet` | Sheets; choosing one; asking first |
| `DarbPage`, `DarbSection`, `DarbHeading` | Page; part of a page; its quiet heading |
| `DarbSurface`, `DarbPressable`, `DarbIconTile` | Building blocks |
| `DarbLoading` | Loading |
| `AppearanceChoice` (`lib/app/settings/`) | The theme, as three small pictures |
| `DarbNavigation` (`lib/app/shell/`) | Bar and rail |

## Checked by tests

- Every text pair in the palette, and every visible text against what is really painted
  behind it: WCAG AA.
- No raw colours outside the palette, no red button, no foreign icons.
- One display size, three weights, no spacing in Arabic.
- Touch targets and spoken names on every screen.
- No overflow and no cut word, on ten device and text-size combinations.
