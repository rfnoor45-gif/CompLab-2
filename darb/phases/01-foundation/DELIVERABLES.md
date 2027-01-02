# Phase 01 deliverables

**PHASE 01 — REDESIGN COMPLETED, AWAITING HUMAN APPROVAL**

## What works

| Area | Behaviour |
| --- | --- |
| Start-up | Loading mark, then the app. Storage failure offers a retry; a wrong configuration is explained. |
| Navigation | Four sections, each keeping its place. Bar on phones, rail on wide windows. Back returns to the map before leaving. |
| Map workspace | A sheet that can be lowered and raised, with search, starting point, trip, recent places and road information. Map options and location status. A labelled road drawing behind the `MapSurface` boundary. |
| Search | Takes a typed name as start or destination. Recent names are saved, reusable and removable. |
| Trip | Set, correct, swap and clear both ends. One button names the next step. A place for routes, empty until Phase 04. |
| Reports | Four categories that open to what they cover, and how reporting will work. Nothing can be sent. |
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
| `lib/domain/` | Trip and recent places |
| `lib/core/` | Configuration, errors, logging, storage |
| `lib/features/` | Home, map, search, navigation, reports, profile |
| `lib/shared/widgets/` | Design-system components |
| `lib/dev/` | Worst-case data and the entry point that shows it |
| `test/` | Unit and widget tests |
| `android/`, `ios/` | Icons, launch screens, app names, identifiers |
| `config/` | Development, staging, production |
| `tool/` | Builds launcher icons, the icon font and the title font |
| `docs/` | Vision, roadmap, rules, structure |
| `phases/01-foundation/` | Identity, design system, reports, validation, screenshots |
