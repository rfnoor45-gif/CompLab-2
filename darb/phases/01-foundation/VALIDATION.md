# Phase 01 validation

**PHASE 01 — REDESIGN COMPLETED**
**AWAITING HUMAN APPROVAL**

Toolchain: Flutter 3.50.4, Dart 3.14.4, Android SDK 36, on Linux.

## Results

| Check | Result |
| --- | --- |
| `flutter analyze` (strict casts, inference and raw types) | No issues |
| `flutter test` | 112 passed, 0 failed |
| Android release build (arm64 and x64) | Built, 37.7 MB for both architectures together |
| Release build on an Android 11 emulator | Every section opened; no crash, no logged error |
| iOS build | **Not run.** It needs a Mac with Xcode |
| Physical phone | **Not run** |

On the emulator, the final production build ran on cleared data, in English and light: the
sheet was lowered and raised, a place was typed and became the destination, every section
was opened, and the place was still among the recent ones after the app was stopped and
reopened. An earlier build of this redesign did the same in Arabic and dark, over the data
of the previous version, but there only home and search were opened. The emulator had no hardware acceleration and showed no
on-screen keyboard, so it says nothing about speed or about the layout above a keyboard.

All screens were also reviewed by eye in a browser build: both languages and themes,
phones from 320 px, a phone on its side, a tablet, text at 200 %, and worst-case data. The
pictures in `screenshots/` come from that build, with sample places typed in. They are not
photographs of a phone.

## The brief's own list

| To validate | How | Result |
| --- | --- | --- |
| RTL and LTR | Tests in both languages on every screen; by eye | Yes |
| Dark and light | Tests in both themes, including contrast; by eye | Yes |
| Small, standard and large devices | Ten device and text-size combinations | Yes |
| Navigation transitions | Tests of sections, back and reduced motion | Work. Smoothness not measured |
| Interaction consistency | One set of components; gallery | Yes |
| Accessibility | Touch targets, spoken names, contrast, 200 % text | Checked by tests. No screen reader was used |
| Performance | Moving the sheet builds neither map nor panel (test) | Structure yes. Frame times **not measured** |
| Keyboard | Input flow tested; the layout above a real keyboard | Flow yes. Layout **not seen on a device** |

## Acceptance criteria

| # | Criterion | Result | Evidence |
| --- | --- | --- | --- |
| 1 | Project builds | Android yes, iOS not verified | Builds above |
| 2 | Application launches | Android yes, iOS not verified | Emulator run |
| 3 | Main interface works | Yes | `trip_flow_test`, `shell_test` |
| 4 | Dark and light themes | Yes | `settings_test`, `layout_test`, emulator |
| 5 | Arabic RTL | Yes | `settings_test`, `layout_test`, emulator |
| 6 | English LTR | Yes | `settings_test`, `layout_test`, emulator |
| 7 | Main navigation | Yes | `shell_test`, emulator |
| 8 | Reusable components | Yes | `lib/shared/widgets`, component gallery |
| 9 | Ready for Phase 02 | Yes | `MapSurface`, see `docs/PROJECT_STRUCTURE.md` |
| 10 | Tests pass | Yes | Results above |
| 11 | Documentation complete | Yes | `docs/`, this folder |
| 12 | Nothing future is shown as finished | Yes | Notices on every affected screen |

## What the tests cover

- **Logic:** configuration, settings, recent places, trip, storage across launches, failed writes, device-language fallback.
- **Project rules:** layer and feature imports, raw colours, no red button, only DARB's
  icons, matching translations.
- **Palette:** WCAG AA contrast for every text pair.
- **Shell:** sections, kept state, back behaviour, rail, rotation, unknown
  addresses, production without developer tools, and the right phase named on every
  unfinished screen.
- **Start-up:** loading, failure, retry, wrong configuration, reduced motion.
- **Home:** moving the sheet by finger and by button, starting point, trip, recent
  places, road information, map options, location status.
- **Trip and search:** the order in which stops are asked for, correcting a name, swapping
  and clearing.
- **Logo:** nothing of the road is drawn within its clear space, on three phone widths.
- **Sheets:** every sheet on a 320 px phone, in both languages, at normal and double text
  size.
- **Layouts:** every screen in both languages with four data sets, from kind to worst
  case, on ten device and text-size combinations at real pixel densities. Nothing
  overflows and no word is cut.
- **Accessibility:** touch-target size, spoken labels, and the contrast of every
  visible text against what is painted behind it, in both languages and themes.

## Known limitations

1. iOS has been configured but never built. Check it on a Mac before relying on it.
2. The Android release is signed with the debug key. Phase 11 needs a real one.
3. The release app doesn't request internet access yet, because nothing uses it.
   Phase 02 has to add the permission.
4. The app name under the icon is Arabic on Android when the phone is, but always
   "DARB" on iOS. Translating it needs a change to the Xcode project.
5. Typed names have no location, and the trip is forgotten when the app closes.
6. The same place can be both start and destination. Names alone can't tell whether two
   places are the same, so this waits for located places in Phase 03.
7. Flutter prints a harmless warning about a missing CupertinoIcons font while
   building. DARB doesn't use those icons.
8. Arabic wording should be reviewed by a native Iraqi reader.

## Repeat it

```sh
cd darb
flutter pub get
flutter analyze
flutter test
flutter build apk --release --dart-define-from-file=config/production.json
```
