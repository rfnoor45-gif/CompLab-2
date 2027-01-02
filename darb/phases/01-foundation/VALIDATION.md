# Phase 01 validation

**PHASE 01 — DESIGN REWORK COMPLETED, AWAITING HUMAN APPROVAL**

Toolchain: Flutter 3.50.4, Dart 3.14.4, Android SDK 36, on Linux.

## Results

| Check | Result |
| --- | --- |
| `flutter analyze` (strict casts, inference and raw types) | No issues |
| `flutter test` | 93 passed, 0 failed |
| Android debug build (arm64) | Built |
| Android release build (arm64 and x64) | Built, 37.4 MB for both architectures together |
| Release build on an Android 11 emulator | Launched; no crash |
| iOS build | **Not run.** It needs a Mac with Xcode |
| Physical phone | **Not run** |

On the emulator, the redesigned production build was installed over the earlier one and
kept its settings. A place was typed, became the destination, and was still among the
recent places after the app was stopped and reopened. The emulator ran without hardware
acceleration and showed no on-screen keyboard, so it says nothing about speed or about
the layout above a keyboard.

All screens were also reviewed by eye in a temporary browser build, in both
languages and themes, in phone, landscape and tablet sizes.

## Acceptance criteria

| # | Criterion | Result | Evidence |
| --- | --- | --- | --- |
| 1 | Project builds | Android yes, iOS not verified | Builds above |
| 2 | Application launches | Android yes, iOS not verified | Emulator run |
| 3 | Main interface works | Yes | `trip_flow_test`, `shell_test` |
| 4 | Dark and light themes | Yes | `settings_test`, emulator |
| 5 | Arabic RTL | Yes | `settings_test`, `layout_test`, emulator |
| 6 | English LTR | Yes | `settings_test`, `layout_test`, emulator |
| 7 | Main navigation | Yes | `shell_test`, emulator |
| 8 | Reusable components | Yes | `lib/shared/widgets`, component gallery |
| 9 | Ready for Phase 02 | Yes | `MapSurface`, see `docs/PROJECT_STRUCTURE.md` |
| 10 | Tests pass | Yes | Results above |
| 11 | Documentation complete | Yes | `docs/`, this folder |
| 12 | Nothing future is shown as finished | Yes | Notices on every affected screen |

## What the tests cover

- **Logic:** configuration, settings, recent names, trip draft, storage across
  launches, failed writes, device-language fallback.
- **Project rules:** layer imports, raw colours, matching translations.
- **Palette:** WCAG AA contrast for every text pair.
- **Shell:** sections, kept state, back behaviour, rail, rotation, unknown
  addresses, production without developer tools, and the right phase named on every
  unfinished screen.
- **Start-up:** loading, failure, retry, wrong configuration, reduced motion.
- **Map controls:** expanding and restoring, appearance, location status.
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
6. Flutter prints a harmless warning about a missing CupertinoIcons font while
   building. DARB doesn't use those icons.
7. Arabic wording should be reviewed by a native Iraqi reader.

## Repeat it

```sh
cd darb
flutter pub get
flutter analyze
flutter test
flutter build apk --release --dart-define-from-file=config/production.json
```
