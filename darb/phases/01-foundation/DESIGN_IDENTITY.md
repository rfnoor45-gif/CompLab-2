# DARB identity

**PHASE 01 — REDESIGN COMPLETED**
**AWAITING HUMAN APPROVAL**

This is what makes DARB recognisable. How it is built is in `DESIGN_SYSTEM.md`.

## The idea

*Darb* means the way. The identity is one road, seen at every size:

- as a letter, in the logo;
- as a line between two stops, in every trip;
- at architectural scale, where the map will be.

It always ends in the same red block. Everything else is paper and ink, so that the
road is what people remember.

## Character

| DARB is | So it |
| --- | --- |
| Confident | Puts one heavy element on a screen, and only one |
| Precise | Lines everything up on one margin and uses one grid of icons |
| Modern | Uses flat surfaces, and motion only where something moves |
| Trustworthy | Says what it doesn't know yet, and when it will |
| Iraqi | Is set in Kufic and written in Arabic first. It uses no ornament, flags or monuments |

## Logo

The mark is the letter **د** drawn as a road that bends. Its last stretch is red and
stands apart: you are nearly there.

There are two forms, and one component that draws them: `DarbLogo`.

| Form | Use |
| --- | --- |
| **Lockup**: mark and name | Where DARB introduces itself: the top of the map on phones, About in Profile |
| **Mark** alone | Where the name is already present or there is no room: tablet rail, licence page, app icon, launch and loading |

Rules:

- The name is in the language of the interface: **درب** in Kufam, **DARB** in Schibsted
  Grotesk, both bold. Never both at once.
- The mark is at least 20 px high. Below that the gap before the red closes.
- Keep a clear space of a third of its height on all sides.
- It stands on page, surface or map land. On a photograph or a colour, use the app
  icon.
- The ink part follows the theme. The red never changes.
- It is a letter. Never mirror it in English, tilt it, outline it, fill it or animate
  it, except for the loading mark, which draws the road from start to end.
- It appears once on a screen. On tablets the mark in the rail is that once; the lockup in
  About is the exception.

The app icon is the mark on graphite, `#111213`, in both themes.

## Red

DARB red is `#D8232A`. It means **the way**, and it is used for four things:

1. the end of the road in the logo;
2. the destination;
3. the section you are in;
4. the text cursor, where you are writing.

It is not a button, a heading, a background or an error. A test fails if a button
turns red. (Accidents have a tone of their own among the report categories.) Because it is rare, it can be found at a glance, and that matters most when
it marks a destination on a real map.

## Paper and ink

**By day**, warm white, the colour of good map paper. **At night**, graphite. Surfaces
rise by getting lighter, and nothing is pure white, because it would dazzle.

The next step on every screen is a solid block of ink: search on the map, the next step
on a trip. It is black by day and bone by night.

## Lettering

| Face | Sets | Why |
| --- | --- | --- |
| **Kufam** | Arabic titles | A contemporary Kufic. The script took its name from Kufa, in Iraq. Flat and steady, like a road sign |
| **Vazirmatn** | All other Arabic | Open and even at small sizes, where reading comes first |
| **Schibsted Grotesk** | Latin and every numeral | Drawn for news: firm in headlines, clear in text |

Kufam is for titles only. One of its joining rules makes the word for "map" lose a
letter; DARB's copy of the font leaves that rule out (`tool/build_title_font.sh`).

## The road where the map will be

Until Phase 02 there is no map, and nothing pretends to be one. In its place is a single
road, drawn large, taking the same bend as the logo. It has no places, coordinates,
distances or position, it is captioned *Arrives in Phase 02*, and the map options say
in words that it is an illustration.

It uses the four colours the map style will start from: land, road, kerb and lane. When
the map arrives the drawing goes, and the colours stay.

## Voice

Arabic first, written as Arabic and not translated word for word. Short, calm and
exact. Standard names for standard actions. Every word and number on screen is true.

When something isn't ready, say so in this order: what is missing, then when it comes.
*"No routes yet. Phase 04 lists them here with time and distance."*
