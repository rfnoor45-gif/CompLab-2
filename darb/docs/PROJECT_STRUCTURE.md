# Project structure

DARB lives in `darb/`. The rest of the repository is CompLab, a separate project
that DARB neither uses nor changes.

```
darb/
├── android/, ios/            Platform projects
├── assets/fonts/             Bundled typefaces and their licences
├── config/                   One set of build values per environment
├── docs/                     This documentation
├── phases/                   Plan, deliverables and validation per phase
├── tool/                     Developer scripts
├── test/
│   ├── support/              Test harness
│   ├── unit/                 Logic, palette, project rules
│   └── widget/               Shell, settings, trip flow, startup, layouts
└── lib/
    ├── main.dart
    ├── dev/                  Second entry point with worst-case data. Never released
    ├── app/                  What makes the parts one application
    │   ├── bootstrap.dart    Process setup and error handlers
    │   ├── startup.dart      Loading, failure and retry
    │   ├── app.dart          MaterialApp: theme, language, router
    │   ├── dependencies.dart Everything that lives as long as the app
    │   ├── router/           Addresses and the screens behind them
    │   ├── shell/            Navigation bar and rail
    │   ├── settings/         Theme, language and privacy choices
    │   ├── theme/            Palette, type, tokens, icons, ThemeData
    │   └── localization/     ARB files, generated code, language fallback
    ├── core/                 No interface, no DARB features
    │   ├── config/           AppConfig
    │   ├── constants/        AppInfo
    │   ├── errors/           AppException
    │   ├── services/         AppLogger, KeyValueStore
    │   └── utilities/        Text clean-up
    ├── domain/               Trip and recent places: state that several screens share
    ├── features/
    │   ├── home/             The sheet over the map, and the map's controls
    │   ├── map/              MapSurface boundary and its placeholder
    │   ├── search/           Search screen
    │   ├── navigation/       Trip screen
    │   ├── reports/          Report categories and how reporting will work
    │   └── profile/          Settings, component gallery
    └── shared/widgets/       Design-system components
```

## Differences from the suggested structure

- `app/settings/` and `app/shell/` were added. Theme and language shape the whole
  app, so they don't belong to the profile screen that happens to edit them.
- `domain/` was added in place of `shared/models/`. It holds what the app is about, with
  no interface. Phase 03 adds the located place here.

## How it starts

1. `bootstrap` installs the error handlers and draws behind the system bars.
2. `DarbStartup` shows the loading mark while `AppDependencies.load` reads the
   configuration and opens storage. If that fails it explains why and, where it
   could help, offers another try.
3. `DarbApp` builds the theme, language and router.

## How parts depend on each other

```
app  ──►  features  ──►  shared/widgets  ──►  app/theme, app/localization
  │          ├──────────►  domain
  └──────────┴──────────►  core  ◄── domain (core depends on nothing)
```

`app/theme` and `app/localization` are leaves that any interface code may use. The
router is the only place that knows both the features and the app's state. It hands
every screen its data and callbacks through the constructor, so any screen can be
built alone in a test.

No feature imports another, with one exception: `home` shows the map. What screens share
is in `domain`. Tests check all of this.

## The map boundary

`MapSurface` has one method:

```dart
Widget build(
  BuildContext context, {
  required ValueListenable<EdgeInsets> obscured,
});
```

Phase 02 implements it with MapLibre and passes it to `AppDependencies` in place of
`PendingMapSurface`. `obscured` tells the engine which part is covered by interface,
so attribution and the camera's point of interest stay visible. It changes on every frame
while the home sheet moves, without rebuilding the map. Camera control,
markers and gestures are not defined yet, on purpose: they should follow the real
engine rather than a guess about it.

## Configuration

`config/<environment>.json` is passed with `--dart-define-from-file` and read once,
in `AppConfig`. An unknown `DARB_ENV` stops the app at launch with an explanation.
Without a file the app runs as `development`.
