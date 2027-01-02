# UI rework report

**PHASE 01 — REDESIGN COMPLETED**
**AWAITING HUMAN APPROVAL**

This replaces the earlier design rework. Nothing from Phase 02 or later was started, and
the eleven-phase roadmap is unchanged.

## What was wrong

The last version put a drawing of a map under everything: coordinates, rings and
distances. They were correct, but they told a driver nothing and looked like a radar. The
rest was a dark background with red buttons, which could have been any app.

## What changed

| Before | Now |
| --- | --- |
| Coordinate grid, rings, distances | One road, drawn large, that can't be taken for a map |
| The placeholder filled the screen | A sheet with search, starting point, recent places and road information leads |
| Red buttons | One solid block of ink per screen. Red is only the way |
| Stock icons | DARB's own set of 29 |
| One Arabic face for everything | Kufic titles, and a reading face for text |
| Mark drawn by each screen | `DarbLogo`, with two forms and written rules |
| Cards of choices | Structured rows with hairlines |

## Screens

Pictures are in `screenshots/`.

**Map.** From most to least important: a search bar that is the heaviest thing on the
screen; the starting point, which says that location isn't available and can be typed; the
trip, once there is a destination; recent places, one tap from being the goal; road
information, which leads to reports. Above it the map area with its three controls.

**Trip.** Two stops joined by the route sign, then one button that always names the next
step, then the place where routes will be listed, then recent places. A tap on one fills
the stop that is asked for next, and a line above them says which.

**Search.** Opens on the stop it is for. If that stop has a name, it is there and
selected: type to replace it, tap to correct it.

**Reports.** Four categories. Each opens to what belongs in it. Below, the three steps of
a report. Sending arrives in Phase 07, and the screen says so first.

**Profile.** Account, appearance as three small pictures, language, privacy, about.

**Start-up, errors, unknown pages and the component gallery** use the same parts.

## Controls and what they do

| Control | Action |
| --- | --- |
| Map options | Changes the appearance; says where the map data stands |
| Show more map / less map | Moves the sheet |
| My location | Shows that location is off, says why, offers to type a starting point |
| Search, starting point, stops | Open search for that stop |
| Plan route | Shows both names in full and says that routes come in Phase 04 |
| Report category | Shows what it covers |
| Road information | Opens reports |

There are no controls without an action.

## Engineering

**Boundaries.** Trip and recent places moved to a new layer, `lib/domain/`, because three
screens had to import from each other to reach them. Now no feature imports another,
except that home shows the map. A test keeps it that way.

**Rebuilding.** Moving the sheet rebuilds neither the map nor the panel: its position is
passed on as a value, and only the map's drawing and the controls' position follow. A test
watches every rebuild while the sheet moves and expects none.

**State.** Still three small `ChangeNotifier`s, each with one owner.

**The map boundary.** `MapSurface` now receives the covered area as a listenable, so that
a real engine can move its camera while the sheet moves.

**Kept as it was.** Start-up, configuration, storage, error handling, routing, settings
and languages.

**Removed.** Everything the redesign replaced. No unused component, string or icon is
left.

## Found while checking, and fixed

| Found | Fix |
| --- | --- |
| Kufam joins لخ so tightly that "map" loses a letter | Its joining rule is left out of DARB's copy |
| Icons stood left of centre | The font builder now writes each icon's side bearing |
| The grabber was too small to tap | It is for dragging; a full-size button does the same |
| English text typed in Arabic had its full stop at the wrong end | The field follows the direction of the text |
| A full name was cut after one line in the trip sheet | No ellipsis where there is no limit |
| At 200 % text, the trip title and "OpenStreetMap" were cut in the middle | Headers and notices stack |
| "02" could stand alone on a line | Joined to its word |
| With the sheet lowered, the road ran into the DARB name | The road keeps clear of the logo. A test checks the pixels |

## The acceptance questions

| Question | Answer |
| --- | --- |
| A recognisable identity? | One road from logo to map, Kufic titles, red only for the way |
| A serious navigation product? | It opens on "where to", over a map area built for a real one |
| Intentional hierarchy? | One solid element per screen; home is in the order the brief asks for |
| Functional rather than decorative? | Every control acts. The one drawing holds the map's place and says so |
| Professional Arabic typography? | Three faces with one job each, checked letter by letter. A native reader should still confirm |
| Consistent? | One set of parts on every screen, in both themes and languages |
| Ready for a real map? | The sheet, the covered area and the controls are in place; see `DESIGN_SYSTEM.md` |
| Sound engineering? | See above and `VALIDATION.md` |

These are my answers. The judgement is yours.

## Limits

See `VALIDATION.md`.
