# EXPLāiN — Core Experience & Interactive Curriculum Spec

## Purpose

EXPLāiN (`explain.tlatoani.net`) is an interactive, playable web presentation in Flutter + Flame where Tlatoāni (axolotl systems thinker) and Mācron (tiny desktop `āi` robot) teach Artificial Intelligence from first principles — from linear algebra and vector arrows through neural networks, relational projections, unit-sphere steering, Markov token prediction, slow-vs-fast weights, and Lamport clocks.

## Requirements

### Requirement: Brand Identity, Dark-by-Default Theme & Dual-Surface System

The app SHALL default to a calm **Dark Workshop Theme** (`#0F1D1C` canvas, `#152927` cards, `#ECE6D6` warm parchment ink, `#62D6D1` cyan accents) and SHALL provide a prominent Light/Dark Theme toggle switching cleanly to `macron.dev`'s Warm Paper Theme (`#F7F3E9`, ink `#173F3D`, teal `#276D69`, coral `#AE4B40`). In both themes, interactive Flame stages SHALL use `#102B2E` ("Inside Mācron's Screen") and the header SHALL render the `EXPLāiN` wordmark embedding Mācron's canonical `āi` geometry (`favicon.svg` + `#62D6D1` cyan orb).

Every page SHALL display a subtle permanent bottom-right watermark reading `"EXPLāiN by Tlatoāni"` where `"Tlatoāni"` links directly to `https://www.linkedin.com/in/luisdanielrangeltovar/`.

#### Scenario: Opening EXPLāiN in default dark mode and toggling light mode

- **WHEN** the user opens EXPLāiN on desktop or mobile web
- **THEN** the Dark Workshop theme is active by default, the `EXPL[āi]N` wordmark renders with high contrast, the bottom-right `"EXPLāiN by Tlatoāni"` watermark link is visible, and tapping the Theme toggle switches smoothly between Dark and Warm Paper Light modes

---

### Requirement: Animated Clickable Tlatoāni & Mācron Hint Companions

The overarching narrative of EXPLāiN SHALL follow **Mācron asking Tlatoāni to explain how Artificial Intelligence works**, with Tlatoāni guiding gently and playfully. Both Tlatoāni and Mācron SHALL remain present on every page with gentle, subtle idle animations (disabled under Reduced Motion per `research:accessibility/wcag-2-3-3-animation-from-interactions`).

Clicking either Tlatoāni or Mācron SHALL cycle friendly, welcoming, zero-shame first-person hints, playful observations, or guiding questions tailored to the current slide (e.g., `"Look! Numbers!"`, `"Wait — are those neurons?"`, `"I think those represent prompts!"`), nudging any reader whose next interaction isn't immediately obvious.

#### Scenario: Clicking Mācron or Tlatoāni for a friendly nudge

- **WHEN** a reader taps Tlatoāni or Mācron on any slide
- **THEN** a warm, playful first-person hint bubble updates immediately without shaming the reader, offering concrete guidance for the current concept interaction

---

### Requirement: Global Breadcrumb & Hamburger Navigation

The app SHALL provide a persistent top navigation bar containing:
1. A top-left Hamburger menu button opening the full hierarchical curriculum tree (`TOPIC > SUBTOPIC > SUBSUBTOPIC`) with completion status and unconditional jump access to any slide.
2. A live breadcrumb indicator (`TOPIC > SUBTOPIC > SUBSUBTOPIC`) showing current position and allowing quick jumps across topics and slides.
3. A toggle for **Tlatoāni's Notes** and a **Reduced Motion** accessibility control.

As per `research:interaction/fitts-law-1954`, interactive buttons and drag handles SHALL provide generous hit targets (`>= 44×44` logical px).

#### Scenario: Jumping between sections freely

- **WHEN** the user opens the top-left Hamburger menu and selects any chapter or slide
- **THEN** the view switches immediately to that slide, updates the top `TOPIC > SUBTOPIC > SUBSUBTOPIC` breadcrumb, and loads that slide's Flame stage, dialogue, and Tlatoāni's Notes

---

### Requirement: Playable-Slide "Concept-as-Portal" Progression

Playable slides SHALL NOT rely on a generic detached "Next" button for their primary forward flow. Instead, each playable slide SHALL require using the slide's concept on the interactive Flame stage to satisfy a clear micro-goal; once solved, the solved mathematical artifact itself SHALL transform into the clickable/keyboard-activatable portal to the next slide.

To keep the experience non-trapping and accessible:
- As per `research:psychology/flow-nakamura-csikszentmihalyi-2014` and `research:games/gameflow-sweetser-wyeth-2005`, micro-goals SHALL pair immediate feedback (`<= 100 ms` onset per `research:interaction/response-time-limits-nielsen-1993` and `research:animation/animation-for-attention-harley-2014`) with clear visual state shifts (`research:perception/change-blindness-gradual-simons-2000`).
- Every playable slide SHALL offer a subtle **"Watch Tlatoāni try"** demonstration assist that illustrates the concept live and opens the portal without trapping skimmers or assistive-tech users.
- Every drag interaction SHALL provide single-tap/stepper/keyboard equivalents.
- As per `research:accessibility/wcag-2-3-3-animation-from-interactions`, motion animations triggered by interactions SHALL respect `MediaQuery.disableAnimations` and the in-app Reduced Motion toggle.

#### Scenario: Solving a playable slide opens its concept portal

- **WHEN** the learner manipulates a vector arrow, basis knob, SQL plane filter, or concept dial until the micro-goal is satisfied
- **THEN** the stage confirms completion within `100 ms`, Mācron and Tlatoāni react in dialogue, and the solved artifact illuminates as the interactive portal advancing to the next slide

---

### Requirement: Dual-Track Explanations & Tlatoāni's Notes with Tracked References

Every page SHALL combine:
1. Reader-friendly first-person **Tlatoāni & Mācron dialogue** and tactile interactive manipulation on the main view (minimal formula clutter).
2. A **Tlatoāni's Notes** panel accessible from every page containing rigorous mathematical formulations, explicit misconception clarifications (e.g., frozen slow weights vs. transient fast-weight KV-cache steering; linear collapse without ReLU; SQL 3D planes vs. high-D hypersphere geometry; scalar Lamport vs. Vector clocks), and verified primary academic references.

#### Scenario: Opening Tlatoāni's Notes on any page

- **WHEN** the reader opens **Tlatoāni's Notes** on any slide
- **THEN** the panel displays that slide's exact mathematical equations, misconception clarifications, and tracked external references (author, year, title, venue/identifier)

---

### Requirement: First Playable Flame Visualizers

The initial build SHALL ship interactive Flame visualizers for:
1. **Pretty Vector Arrows (`[arrow, arrow, ...]`)**: Distinctly styled vector arrows (thickness, solid/dashed/dotted shafts, color, custom arrowheads) supporting scalar stretching, tip-to-tail chaining with magnetic snap and live `[arrow₁, arrow₂]` array sync, and 2-knob linear combination / basis span exploration (including collinear span collapse).
2. **SQL Planes / 3D Inner-Join Visualizer**: Pure-Dart 3D-projected orbital Flame canvas with pre-split Z-sorted tile quads demonstrating Table A (Plane A), perpendicular Table B (Plane B), Cartesian Product extrusion (`A × B`), `INNER JOIN` intersection collapse, and `WHERE` slicing plane filtering.
3. **Unit Sphere (`r = 1`) + Concept Dials Preview (Tlatoāni's Astrolabe)**: Interactive 3D unit sphere with horizon-locked zoom (~1/3 globe curvature preserved), great-circle query arrow trail, and abstract concept dials steering between concept neighborhoods and illustrating empty-intersection hallucinations.

#### Scenario: Executing the SQL Planes pipeline

- **WHEN** the learner steps through `FROM critters` -> `+ snacks` -> `CROSS JOIN` -> `INNER JOIN` -> `WHERE spicy = false` on the 3D SQL Planes stage
- **THEN** the canvas animates 12 Cartesian pair tiles collapsing to 3 matching intersection tiles and then 2 glowing surviving `WHERE` tiles, which elevate into the portal to the next slide

---

### Requirement: Cloudflare Auto-Deploy Wiring

The repository SHALL include a valid `wrangler.jsonc` configured for Cloudflare Workers Assets serving `./build/web` with `single-page-application` routing and custom domain route `explain.tlatoani.net`.

#### Scenario: Deploying via Cloudflare Git integration

- **WHEN** changes are pushed to `main` and Cloudflare builds `flutter build web --release`
- **THEN** `wrangler.jsonc` serves the compiled Flutter web bundle at `explain.tlatoani.net` with SPA fallback routing
