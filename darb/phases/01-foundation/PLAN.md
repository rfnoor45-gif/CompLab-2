# Phase 01 plan: foundation

**Goal.** A working DARB application that later phases extend instead of replace.

## In scope

1. Flutter project for Android and iOS, in its own `darb/` directory.
2. Design system: palette, type, tokens, components, light and dark.
3. Application shell: start-up, configuration, errors, loading, routing, settings.
4. Arabic (RTL) and English (LTR) throughout.
5. First interface: map workspace, search, trip, reports, profile and settings.
6. Documentation and tests.

## Out of scope

Anything that needs a map engine, a location, a network or an account. Where the
interface meets one of these, it says what is missing and which phase brings it.

## Decisions

| Decision | Reason |
| --- | --- |
| `darb/` inside the existing repository | The repository already holds CompLab. Its files stay untouched. |
| Application ID `iq.darb.app` | The template's `iq.darb.darb` reads badly, and the ID can't change after the first store release. |
| `ChangeNotifier`, no state package | Three small pieces of state. A package would add concepts without removing any. |
| Dependencies passed by constructor from the router | Screens have no hidden inputs and can be tested alone. |
| `material_ui` | The Material library inside the Flutter SDK is deprecated as of this Flutter version. |
| Arabic when the device uses neither language | DARB is for Iraq first. |
| Trip ends are plain typed names | That is all the app can truthfully know before Phase 03. |
| `MapSurface` has a single method | Phase 02 should shape camera and marker APIs around the real engine. |
| No zoom or compass buttons | They would have nothing to act on. |
| The location button explains itself | The brief asks for it. It shows that location is off, says why and offers to type a starting point. |
| A sheet over the map, resting high | Finding a destination comes first, and there is no map to look at yet. Phase 02 lowers one number. See `UI_REWORK_REPORT.md`. |
| An own icon font | Stock icons look like every other app. 29 icons in 6 KB, built by a script from open drawings. |
| A `domain` layer | Three screens imported from each other to reach the trip and recent places. |
