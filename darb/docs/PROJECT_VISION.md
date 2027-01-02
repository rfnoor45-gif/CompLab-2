# Project vision

DARB (درب, "the way") is an independent navigation platform designed for Iraq.

## Why

Global navigation apps treat Iraq as one more region. Driving here depends on
things they handle poorly: addresses given by landmark and neighbourhood,
closures that appear without notice, and Arabic place names spelled in several
ways. DARB starts from those.

## What it will do

- Accurate maps of Iraq from OpenStreetMap data.
- Search that understands how Iraqis describe places.
- Routing with Arabic and English voice guidance.
- Live traffic and road reports from drivers.
- Useful behaviour when the connection drops.

## Scope

| | |
| --- | --- |
| Coverage | All of Iraq |
| Pilot | Baghdad |
| Platforms | Android and iOS |
| Languages | Arabic (default) and English |
| Reference device | A mid-range Android phone |

Kurdish is not in the current scope. The localisation setup can take it, but it
needs its own font check and translation.

## Principles

1. **Honest.** The app never suggests it can do something it can't. Missing data
   is shown as missing.
2. **Glanceable.** It is used in a moving car: few things on screen, large
   targets, one clear way forward.
3. **Private.** Places and positions are personal. They stay on the device unless
   a feature needs them elsewhere and the person has agreed.
4. **Independent.** Open data and replaceable components, so no single supplier
   decides what DARB can be.

## Technology

Flutter and Dart, MapLibre, OpenStreetMap, Supabase with PostgreSQL and PostGIS,
and the Valhalla routing engine. Each arrives in the phase that needs it.
