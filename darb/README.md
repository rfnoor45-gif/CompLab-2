# DARB · درب

An independent navigation platform for Iraq, built with Flutter for Android and
iOS, in Arabic and English.

**Status:** PHASE 01 — REDESIGN COMPLETED, AWAITING HUMAN APPROVAL.
There is no map, search, routing or reporting yet, and the app says so wherever
one of them will appear.

## Run it

Needs Flutter 3.50 or newer (stable) and an Android device, an emulator, or a
Mac with Xcode for iOS.

```sh
cd darb
flutter pub get
flutter run --dart-define-from-file=config/development.json
```

| Task | Command |
| --- | --- |
| Analyse | `flutter analyze` |
| Test | `flutter test` |
| Android release build | `flutter build apk --release --dart-define-from-file=config/production.json` |
| iOS release build (Mac) | `flutter build ipa --release --dart-define-from-file=config/production.json` |
| Run on worst-case data | `flutter run -t lib/dev/break_ui.dart` |
| Regenerate translations | `flutter gen-l10n` |
| Regenerate launcher icons | `python3 tool/generate_brand_assets.py` (needs Pillow) |
| Add an interface icon | SVG into `tool/icons/`, then `python3 tool/build_icons.py` (needs fontTools) |

## Read next

- [Project vision](docs/PROJECT_VISION.md)
- [Master roadmap](docs/MASTER_ROADMAP.md)
- [Project structure](docs/PROJECT_STRUCTURE.md)
- [Identity](phases/01-foundation/DESIGN_IDENTITY.md) and [design system](phases/01-foundation/DESIGN_SYSTEM.md)
- [Development rules](docs/DEVELOPMENT_RULES.md)
- [Phase 01 plan, deliverables and validation](phases/01-foundation/)
- [Phase 01 UI rework report](phases/01-foundation/UI_REWORK_REPORT.md), with [screenshots](phases/01-foundation/screenshots/)
