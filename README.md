# EXPLāiN

The Tlatoāni and Mācron explain Artificial Intelligence, from scratch ;)

Live target: **`https://explain.tlatoani.net`**

## What this is

An interactive, playable Flutter Web + Flame presentation where **Tlatoāni** (systems-thinking axolotl) and **Mācron** (curious desktop `āi` robot) walk through AI from first principles:

- **Playable slides (no generic "Next" button):** each concept is something you *use* on the stage to open the portal to the next slide, paired with an accessible **"Watch Tlatoāni try"** assist and full **Hamburger menu** + **`TOPIC > SUBTOPIC > SUBSUBTOPIC`** breadcrumb navigation.
- **Dual-track depth:** lively first-person Tlatoāni & Mācron dialogue on stage, plus **Tlatoāni's Notes** on every page carrying the exact formal math, misconception clarifications, and tracked academic references.

## Stack & Deployment

- **Framework:** Flutter Web + Flame engine (`flame`)
- **Hosting:** Cloudflare Workers Assets (`wrangler.jsonc`) serving `./build/web` on `explain.tlatoani.net`

```bash
flutter build web --release
npx wrangler dev
```

## Project Layout

- `openspec/`: specs describing the experience and curriculum (update specs before code).
- `plan/`: multi-session roadmap of what is left to build.
- `research/`: UX, animation, accessibility, and flow research records cited by the specs.
- `lib/`: Flutter UI shell, `EXPLāiN` logo, Tlatoāni & Mācron vector companions, curriculum data, and Flame interactive visualizers.
