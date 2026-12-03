# EXPLāiN

**Tlatoāni and Mācron explain Artificial Intelligence from scratch** through playable math concepts, conversational storytelling, and interactive Flame visualizers — hosted at `explain.tlatoani.net`.

## Audience & Dual-Track Depth

- **Primary readers:** Technically curious people with little-to-no formal CS or ML background and basic science intuition.
- **Secondary readers:** Engineers and mathematicians who want the exact formal foundations, primary academic citations, and misconception boundaries to click together — served cleanly via **Tlatoāni's Notes** on every page without cluttering the visual canvas.

## Stack & Hosting

- **App:** Flutter Web + Flame engine (`flame ^1.38.2`), zero external WebGL wrappers (pure deterministic 2D/3D custom Canvas rendering for crisp DPR and instant interactivity).
- **Hosting:** Cloudflare Workers Assets (`wrangler.jsonc`) serving `./build/web` as a single-page application on custom domain `explain.tlatoani.net`, auto-deployed on push to `main`.
- **Visual Identity:** Derived from `macron.dev` and the Tlatoāni + Mācron Character Canon — warm paper outer shell (`#F7F3E9`, ink `#173F3D`, teal `#276D69`, coral `#AE4B40`) paired with dark "Inside Mācron's Screen" Flame stages (`#102B2E`, cyan vectors `#62D6D1`, axolotl pink `#F39A9A`).
- **Wordmark:** `EXPLāiN`, embedding Mācron's canonical `āi` glyph geometry (`favicon.svg` + `#62D6D1` cyan orb) inside a punchy high-contrast pill between bold uppercase `EXPL` and `N`.
