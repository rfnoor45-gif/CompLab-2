# Master roadmap

One application and one codebase, in eleven phases. A phase starts only after a
person has approved the one before it.

| Phase | Name | Status |
| --- | --- | --- |
| 01 | Foundation and project setup | REDESIGN COMPLETED — AWAITING HUMAN APPROVAL |
| 02 | Map engine and Iraq geographic data | Not started |
| 03 | Search and Iraqi address intelligence | Not started |
| 04 | Routing and navigation engine | Not started |
| 05 | Voice guidance and live navigation | Not started |
| 06 | Backend and user accounts | Not started |
| 07 | Driver reporting and community | Not started |
| 08 | Traffic intelligence engine | Not started |
| 09 | AI assistant and advanced features | Not started |
| 10 | Offline navigation and performance | Not started |
| 11 | Final quality assurance and release | Not started |

## What each phase delivers

**01 Foundation.** Flutter project, design system, navigation shell,
configuration, localisation, first interface.

**02 Map engine.** MapLibre, real geographic data, map interactions and controls,
location permission, GPS position.

**03 Search.** Geographic search, destination discovery, Arabic address
normalisation, landmarks, neighbourhoods, place details.

**04 Routing.** Route calculation and alternatives, navigation sessions,
turn-by-turn instructions, recalculation.

**05 Live navigation.** Arabic voice instructions, navigation camera, speed and
arrival time.

**06 Backend.** Supabase, authentication, profiles, secure APIs, database
schemas, synced settings.

**07 Reporting.** Traffic, accident, hazard and closure reports, confirmation,
moderation.

**08 Traffic.** Anonymous speed aggregation, congestion detection, historical
patterns, traffic-aware routing.

**09 Assistant.** Navigation assistant, contextual route recommendations.

**10 Offline.** Offline maps, offline routing where supported, caching, battery
and performance work.

**11 Release.** End-to-end and field testing, security audit, production
configuration, store releases.

## Where each phase connects

| Phase | Starts from |
| --- | --- |
| 02 | `MapSurface` in `lib/features/map/map_surface.dart`, supplied through `AppDependencies.map` |
| 03 | `SearchScreen`, between the text field and the recent places; `TripDraftController` moves from names to located places |
| 04 | `TripDraftController` and `TripScreen`, below the two stops |
| 05 | The navigation session created in Phase 04 |
| 06 | `AppConfig` for keys, `SettingsController` for sync, the account section of `ProfileScreen` |
| 07 | `ReportsScreen` and `ReportCategory`; the road row on the home sheet |
| 08 | Reports from 07 and routes from 04 |
| 09 | Search, routing and traffic together |
| 10 | The map engine from 02 and the router from 04 |
| 11 | Everything |
