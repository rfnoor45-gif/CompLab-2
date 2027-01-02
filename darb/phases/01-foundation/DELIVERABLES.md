# Phase 01 deliverables

**PHASE 01 — DESIGN REWORK COMPLETED, AWAITING HUMAN APPROVAL**

## What works

| Area | Behaviour |
| --- | --- |
| Start-up | Loading mark, then the app. Storage failure offers a retry; a wrong configuration is explained. |
| Navigation | Four sections, each keeping its place. Bar on phones, rail on wide windows. Back returns to the map before leaving. |
| Map workspace | Search, map options, expanding, location status, trip panel with recent places, and a labelled coordinate canvas behind the `MapSurface` boundary. |
| Search | Takes a typed name as start or destination. Recent names are saved, reusable and removable. |
| Trip | Set, swap and clear both ends. One button names the next step and says that routes come in Phase 04. |
| Reports | Describes the planned categories. Nothing can be tapped. |
| Profile | Theme, language, saving and clearing of recent places, version, licences. |
| Design system | Component gallery in non-production builds. |
| Theme | Light, dark, or as the device. Saved. |
| Language | Arabic, English, or as the device. Saved. Mirrors at once. |

## What doesn't exist yet

No map, location, place search, routing, voice, accounts, reports or traffic. Each
is named on the screen where it will appear.

## Files

| Path | Content |
| --- | --- |
| `lib/app/` | Composition, router, shell, theme, localisation, settings |
| `lib/core/` | Configuration, errors, logging, storage |
| `lib/features/` | Home, map, search, navigation, reports, profile |
| `lib/shared/widgets/` | Design-system components |
| `lib/dev/` | Worst-case data and the entry point that shows it |
| `test/` | Unit and widget tests |
| `android/`, `ios/` | Icons, launch screens, app names, identifiers |
| `config/` | Development, staging, production |
| `tool/generate_brand_assets.py` | Renders icons and launch images |
| `docs/` | Vision, roadmap, rules, design system, structure |
