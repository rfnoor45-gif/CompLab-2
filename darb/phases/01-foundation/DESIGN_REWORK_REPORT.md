> **Superseded** by `UI_REWORK_REPORT.md`. The design described here was not approved and is
> no longer in the app. Kept as a record.

# Phase 01 design rework report

**PHASE 01 — DESIGN REWORK COMPLETED**
**AWAITING HUMAN APPROVAL**

The interface was redesigned completely. The architecture, the routes, the eleven-phase
roadmap and everything that worked before are kept. Nothing from Phase 02 was started.

## Screens redesigned

| Screen | Before | Now |
| --- | --- | --- |
| Map | Giant "02", mostly empty | Full-screen workspace with a true coordinate grid and distances around Baghdad. Floating search, map controls, docked trip panel with recent places |
| Trip | Two lines under a heading | Two input fields joined by the route sign, swap, one button that always names the next step, recent places |
| Reports | Ruled list | Four categories, each with its own icon, tone and words, and a clear notice |
| Profile | Ruled list | Account card, preferences, privacy, about |
| Search | Underlined field | Field with the typed name as a result to tap, recent places, empty state |
| Navigation | Four bordered columns | Outlined icons that fill when active, and a short red mark that slides |
| Start-up, not found, design gallery | | Same system |

### Map controls

All of them do something real today.

| Control | What it does |
| --- | --- |
| Map options | Changes the appearance, and says where the map data stands |
| Show more map | Moves search and trip off the screen, and back |
| My location | Shows the "location off" sign, explains why, and offers to type a starting point |

There are no zoom or compass buttons, because there is nothing yet for them to act on.

## Components created

`DarbSurface`, `DarbPressable`, `DarbIconTile`, `DarbMapControls`, `DarbGroup`,
`DarbSwitchRow`, `DarbEmptyState`, `DarbName`, `RouteLine`, `MeasuredHeight`,
`ThemeChoice`, `TripPanel`.

Rebuilt: `DarbButton`, `DarbIconButton`, `DarbRow`, `DarbChoice`, `DarbTextField`,
`DarbNotice`, `DarbPage`, `DarbSection`, `showDarbSheet`, `confirmWithSheet`,
`DarbNavigation`.

Removed: the giant numeral, the sign-shaped button border, the ruled panel.

## Design system changes

- **Colour:** charcoal and warm neutrals instead of near-black and white. One red,
  only on small surfaces. Tones for the report categories.
- **Type:** Vazirmatn for Arabic, Figtree for Latin and numerals, chosen by setting
  eight pairs in DARB's own words. Three weights, one display size (30).
- **Tokens:** radius and elevation scales are new; spacing, sizes and motion revised.
- **Icons:** one rounded set, with filled versions for active states.
- **App size:** the two font files are 304 KB together, about half of the previous ones.

The reasoning is in `docs/DESIGN_SYSTEM.md`.

## Interaction improvements

- Press feedback on every button and on the search bar.
- Sections, search, sheets, segments, the navigation mark and the swap control move
  with one curve and two durations.
- Theme changes blend.
- The search keyboard closes when the list is dragged. The map below no longer moves
  when the keyboard opens.
- A recent place on the map becomes the destination with one tap.
- All motion stops when the system asks for less of it.

## One new setting

"Save recent places" can be turned off. It was added because the brief asks for privacy
settings and it is the one choice that has an effect today. The rest of the privacy
section states facts about this version.

## Stress test

The whole app was run on the least convenient data a person in Iraq could really enter.
What broke, and was fixed:

| # | Severity | What happened | Fix |
| --- | --- | --- | --- |
| 1 | Broken | At large text, words in options, rows, hints and stops were cut in the middle | Side-by-side parts stack; hints may take two lines |
| 2 | Broken | Names had no length limit in the field or the storage | 120 letters, in both, never splitting a letter from its marks |
| 3 | Ugly | Two long addresses looked identical when cut at two lines | Three lines, and the full name before a route is planned |
| 4 | Ugly | English names in Arabic had brackets and full stops at the wrong end | `DarbName` lays out each name in its own direction |
| 5 | Ugly | On 320 px the trip button left no room for the destination | Shorter label; screen readers still hear "Open trip" |
| 6 | Ugly | The map canvas was unpainted outside its outer ring | Painted to the edges |
| 7 | Ugly | The map status covered a distance label | The label gives way |

What held: pasted links without spaces, one-character names, vowel marks, Kurdish
letters, empty and single-item lists, plurals in both languages.

To see it: `flutter run -t lib/dev/break_ui.dart`. This is a separate entry point and is
not part of release builds; a test makes sure nothing imports it.

## Tests performed

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues |
| `flutter test` | 94 passed, 0 failed |
| Arabic RTL and English LTR | Every screen, in tests and by eye |
| Dark and light | Every screen, in tests and by eye |
| All navigation destinations | Tested, including back and rotation |
| Layout overflow | None, on six screens with four data sets, on ten device and text-size combinations, in both languages |
| Accessibility | Touch targets, spoken names and contrast of every visible text |
| Android release build | Built |
| Android 11 emulator | Typed a place, saw it as the destination, opened the trip, stopped the app and reopened it: no crash, the place was remembered |

Devices in the layout tests, at their real pixel densities: 320×568, 360×800, 412×915,
480×1040, 800×360 on its side, and a 1280×800 tablet. Text at 100 %, 130 % and 200 %.

## Remaining limitations

1. iOS is configured but has never been built. It needs a Mac with Xcode.
2. Not tried on a physical phone. The emulator had no hardware acceleration and showed
   no on-screen keyboard, so the smoothness of the animations and the fit above a real
   keyboard have not been confirmed.
3. The workspace is not a map. It can't be moved or zoomed until Phase 02.
4. On the map panel, long names take one line. They are shown in full on the trip
   screen.
5. Arabic wording should be reviewed by a native Iraqi reader.
