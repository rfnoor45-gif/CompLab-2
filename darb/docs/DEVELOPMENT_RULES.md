# Development rules

Rules marked **[checked]** are enforced by a test or by the analyser.

## Honesty

1. Build only what the current phase covers.
2. Every control that can be tapped does what it says. Something that isn't
   ready is described in a `DarbNotice` that names its phase. Where people expect a
   control, such as their location, it may explain and offer another way. Remove both
   in the phase that delivers the feature.
3. Never show invented places, routes, reports or traffic as real, including in
   screenshots.

## Architecture

4. Dependencies point one way. **[checked]**
   - `core` imports nothing from the rest of the app.
   - `domain` imports only `core`. `shared` imports no feature.
   - Features don't import each other, except `home` the map. What they share goes to
     `domain`.
   - Nothing imports `lib/dev`, so it never reaches a release build.
   - Features don't import the router, the shell or `AppDependencies`. The router
     passes each screen what it needs.
5. Outside systems (map engine, storage, network) sit behind a small interface
   that DARB owns. Define it when the real implementation arrives, not earlier.
6. State lives in a `ChangeNotifier` with a narrow API. Introduce a state
   management package only when this demonstrably stops being enough.

## Interface

7. Colours come from `DarbColors` roles, icons from `DarbIcons`. No button is red.
   **[checked]** The logo comes from `DarbLogo`, and a screen has one solid element.
8. Spacing, sizes and durations come from `darb_tokens.dart`.
9. Use directional layout (`EdgeInsetsDirectional`, `AlignmentDirectional`,
   `start` and `end`). Never `left` or `right` for anything that should mirror.
10. Every string is in both ARB files. **[checked]** Language names are the
    exception: they are written in their own language.
11. Touch targets are at least 48 px, every control has a spoken name, and text
    meets WCAG AA contrast. **[checked]**
12. Layouts hold from 320 px wide, at double text size and on the worst-case data in
    `lib/dev/sample_places.dart`, and no word is cut in the middle. **[checked]**
    Add a value there when you find one that breaks something.
13. Text that people typed is shown with `DarbName`, and `isolated` inside sentences.
    Animations use `context.motion(...)`, so they respect reduced motion.

## Code

14. `flutter analyze` and `flutter test` pass before every commit.
15. Import Material from `package:material_ui/material_ui.dart`. The copy inside
    the Flutter SDK is deprecated.
16. Failures the person can see are `AppException`s. The class is sealed, so a new
    kind must be explained in the interface before the code compiles.
17. Log through `AppLogger`. Never log places, routes or positions.
18. No secrets in the repository or in `config/*.json`. Those files are compiled
    into the app and can be read by anyone who has it.

## Dependencies

19. Add a package only when writing it ourselves would be worse, and record why in
    the table below.

| Package | Why it is here |
| --- | --- |
| `material_ui` | Flutter's Material library, now published outside the SDK. New Flutter projects depend on it by default. |
| `go_router` | Maintained by the Flutter team. Provides deep links and separate history for each section, which are hard to get right by hand. |
| `shared_preferences` | Maintained by the Flutter team. Stores theme, language and recent names. Hidden behind `KeyValueStore`. |
| `intl` | Required by the localisation code that Flutter generates, and detects the direction of typed names. Its version is chosen by `material_ui`. |
| `flutter_lints` (dev) | Flutter's standard lint set. |
| `shared_preferences_platform_interface` (dev) | Provides the in-memory storage used to test `SharedPreferencesStore`. |

Fonts are bundled rather than downloaded, so text looks right on the first start
without a connection. Kufam, Vazirmatn and Schibsted Grotesk are under the SIL
Open Font Licence; the icon drawings are from Phosphor, under the MIT licence. All licence
texts ship with the app and appear on its licence page.

## Phases

20. A phase ends with its `phases/<nn>-<name>/` documents up to date and the
    status `COMPLETED — AWAITING HUMAN APPROVAL`. The next one waits for approval.
