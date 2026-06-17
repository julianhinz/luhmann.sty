# Changelog

All notable changes to **luhmann.sty** are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project loosely adheres to [Semantic Versioning](https://semver.org/).

## [3.1.0] — 2026-06-17

Backlog burn from the v3.0 release-review council. C2 (sato regression)
plus three of the four v3.1-deferred items (I4, I6, I7) landed.

### Fixed
- **C2 — sato regression** (round-2 ground restored):
  - Section divider numeral scaled 180pt → 120pt, bleed offset adjusted
    so visible portion sits at ~40% slide height (was ~65%, "screamy" per
    Vogel).
  - Section title 44pt → 40pt; title anchor moved to (0.28, 30mm).
  - Title-slide subtitle width clamped to 0.62 paperwidth via minipage;
    subtitle font 14pt → 11pt so it fits on one line.
  - Title-slide author/date textblock pushed 0.86 → 0.93 paperheight;
    author and date combined onto one row (author · date).
  - Frame title leading vskip 2mm → 6mm so baseline lands at ~12mm
    (system standard).
- **I4 — slot purity leaks** (Janků): font files were calling `\color{...}`
  in `\heading` overrides. Moved `luhmann-font-park.sty`'s and
  `luhmann-font-studio.sty`'s `\heading` overrides + studio's `\datum` to
  the corresponding inner files. Moved `luhmann-font-classic.sty`'s
  caption styling and `\setbeamersize`/`\beamer@bottommargin` to
  `luhmann-inner-classic.sty`. Font files now pure typography.
- **I6 — footer guard DRY** (Maintainer): added three helpers to
  `luhmann-base.sty`:
  - `\luhmann@progressrule[width]{thickness}` — divide-by-zero-guarded
    progress fill rule.
  - `\luhmann@totalframes` — total-frame count, or `--` if 0.
  - `\luhmann@totalframespad[fallback]` + `\luhmann@framenumberpad` —
    zero-padded counters (used by sato + studio).
  All 7 outer files updated to use the helpers; ~30 lines of duplicated
  `\ifnum\inserttotalframenumber>0` guards removed.
- **I7 — color guard too strict** (Schenk): base.sty now auto-aliases
  `ink60→ink70` and `ink20→ink15` at `\AtBeginDocument` when the wider
  ladder is present. Kim's explicit aliases removed.

### Deferred to v3.2
- **I3 — section divider compositional cohesion**: real design call;
  Marchetti and Vogel disagreed on direction in round-2 review. Needs a
  proper brainstorm.

## [3.0.1] — 2026-06-15

Patch release applying the v3.0 release-review council's same-day verdict
(6 reviewers + 3-member council; see
`reviews/luhmann-sty-v3-release-2026-06-15/` in the research-wiki vault).

### Fixed
- **Park dark `ink60` contrast** — lifted from `RGB(160,150,138)` to
  `RGB(200,188,172)` so body-secondary text passes WCAG 3:1 under typical
  projector gamma (~2.4) in beige conference rooms. Identified by Iyer;
  council voted v3.0.1.
- **F9 anti-pattern survivor in `luhmann-outer-park.sty:72`** — replaced
  `\ifx\insertsection\@empty\else…\fi` with the correct
  `\ifnum\value{section}>0…\fi`. Identified by Schenk.
- **`\empty` vs `\@empty` inconsistency in `luhmann-outer-park.sty:116`** —
  harmonized to `\empty` matching base.sty and the other six outers.
  Identified by Schenk.
- **`tests/texput.log` accidentally committed** — removed. Identified by
  the maintainer reviewer.

### Verified, no fix needed
- **Voss dark hairlines (I8)** — Iyer flagged "thins below projection
  cliff," but reading `luhmann-outer-voss.sty` and `luhmann-inner-voss.sty`
  shows all voss rules are ≥1.6pt (left-rail bar 2pt, progress fill 1.6pt,
  no 0.4pt hairlines anywhere). The flag had no target in the actual code.

### Deferred to v3.1
Council-deferred per the user-context lens:
- **C2 — sato regression** (180pt numeral too dominant, title-slide
  collision): user "won't reach for sato in the next 12 months until it's
  right"; needs a deliberate design call, not release-pressure patch.
- **I3 — section divider compositional cohesion**: real design work.
- **I4 — slot purity leaks** (font files calling `\color`/geometry).
- **I6 — defensive footer code duplicated across themes**: should hoist
  `\ifnum\inserttotalframenumber>0` and zero-pad guards to base.
- **I7 — color-slot guard too strict** (forces kim to ship `ink60`/`ink20`
  aliases for its native `ink70`/`ink40`/`ink15` ladder).

## [3.0] — 2026-06-14

### Added
- **Multi-theme dispatcher** `\usepackage[<theme>,<mode>]{luhmann}` for 7 built-in themes
  (classic, voss, park, kim, castellano, sato, studio) + convention-based custom themes.
- **Metropolis-style modular split**:
  - `luhmann.sty` — dispatcher (~85 lines)
  - `luhmann-base.sty` — shared infrastructure (~190 lines): alert macros, legacy color
    aliases, `\slidelink` + host extraction, `\lastslide` shell, `\trackcaps`, pictograms,
    list macros, `\AtBeginSection` dispatcher hook, `\AtBeginDocument` color-slot guard,
    `\providecommand` fallbacks for `\luhmann@sectiondivider` and `\luhmann@lastslide@template`
  - `luhmann-color-<theme>.sty` — palette (light + dark)
  - `luhmann-font-<theme>.sty` — fonts + size table
  - `luhmann-inner-<theme>.sty` — frametitle, itemize, blocks
  - `luhmann-outer-<theme>.sty` — title page, section divider, footer, lastslide
- 14 example PDFs (7 themes × 2 modes) + 18 gallery PNGs (7 per-theme galleries +
  7 light/dark mode comparisons + 4 7-up cross-theme comparisons) in `docs/`.
- `tests/smoke.tex` + 4 minimal theme stubs — Phase A smoke gate.
- `Makefile` with `examples`, `galleries`, `tests`, `release` targets.
- `\AtBeginDocument` color-slot guard — clean custom-theme error messages.
- `\providecommand` fallbacks for `\luhmann@sectiondivider` and `\luhmann@lastslide@template` —
  custom themes that forget to define them still compile with sensible defaults.

### Changed
- **Public API:** `\usepackage[<theme>,<mode>]{luhmann}` replaces the v3-rc
  `\usepackage{<theme>}` standalone API.
- **Default theme:** `classic` (no theme = classic). Was: no default; v3-rc required
  explicit `\usepackage{<variant>}`.
- **Default mode:** `light` universally. **Voss users must write `[voss,dark]`** for
  the dark identity (v3-rc voss was dark-default; per-theme defaults were rejected to
  keep the dispatcher simple).
- `\centergraphics{file}` replaces the v2 `\renewcommand{\includegraphics}` injection,
  which broke inside `tabular`/`minipage`/TikZ.
- `\flat` math-mode-guarded so amssymb's musical symbol survives.
- All round-2 F1–F10 fixes preserved in the slot files (footer-safe zone, body itemize
  10/13pt, frame-title size + position, fixed 3-row title grid, `\flat` guard,
  `\includegraphics` centering dropped, footer divide-by-zero guarded, `\trackcaps` ported).
- All round-3 title/last-slide overlap fixes preserved (host-only URL caption, safe QR margins).

### Removed
- `variants/` directory (collapsed into the modular split). The 7 standalone variants
  (each ~400–660 lines, ~70% duplicated code) became 28 focused slot files (each
  30–150 lines) sharing `luhmann-base.sty`.
- Top-level `gallery-light.png`, `gallery-dark.png`, `example.svg`, `example-dark.svg`
  (regenerated as per-theme PNGs in `docs/`).
- Standalone v3-rc API (`\usepackage{voss}` etc. — never tagged, no real-world decks
  affected).
- v2's `\renewcommand{\includegraphics}` injection.

### Fixed
- Studio's 13 `\__text_expand_space:w` errors from raw `\MakeUppercase{<Beamer insert>}`
  calls — all routed through base's `\trackcaps` now.
- Footer progress-bar divide-by-zero on first compile (now guarded with
  `\ifnum\inserttotalframenumber>0`).
- Park's `\flat` collision with mathastext — preserved via `\flatarrow` rename pattern
  in `luhmann-font-park.sty`.

## [Unreleased — v3.0-rc]

Multi-theme experimental work. 7 sibling variants in `variants/`, each a
standalone `\usepackage{<variant>}` (a dispatcher `\usepackage[<variant>]{luhmann}`
is planned for v3.0 final). Each variant is light-default with a `[dark]`
option (Voss is the lone dark-default with a `[light]` option). All ship
the same macro surface (`\al/\alg/\alr/\alb`, `\textsb`, `\wideitemize`,
`\dash`, `\subitem`, `\heading`, `\then`, `\so`, `\up`/`\down`/`\flat`,
`\lastslide`, `\slidelink`) and the same legacy color aliases
(`BielefeldGreen`, `BlackGray`, `DarkGray`, `LightGray`).

### Variants
- **`variants/classic.sty`** — evolution of luhmann v1: Source Sans Pro,
  BielefeldGreen, lowercased small-caps, QR title page — sharpened with
  round-2 fixes.
- **`variants/voss.sty`** — Linear/Cursor: dark-default, cobalt accent,
  Inter + Inconsolata, left-rail accent bars, mono footer.
- **`variants/park.sty`** — Anthropic/Claude: warm cream, terra cotta,
  EB Garamond italic, scholarly-journal feel.
- **`variants/kim.sty`** — Stripe/Notion: off-white, Quiet Indigo,
  Source Sans Pro, sentence case, scshape demoted to metadata voice.
- **`variants/castellano.sty`** — Apple/Editorial: off-white, dust blue,
  IBM Plex Sans, generous whitespace, no footer chrome by default.
- **`variants/sato.sty`** — Arc/Raycast: cobalt + faint graph paper,
  cobalt block anchors, italic EB Garamond display, framed QR,
  dot-strip progress, terracotta-only-on-lastslide.
- **`variants/studio.sty`** — Studio: binary off-white + near-black
  palette, alternating-surface section dividers, OpenSans ExtraBold
  display (Barlow substitute), mono three-column footer lockup.
  `[dark]` option flips defaults (replaces the early `darkstudio.sty`).

### Round-2 fixes (universal, applied to all 7 variants)
- F1 Footer-safe zone (Beamer-internal `\beamer@bottommargin` or
  `\addtobeamertemplate` patterns) so body content can't overlap the
  footer.
- F2 Body itemize at `\fontsize{10pt}{13pt}` (down from default).
- F3-F4 Frame title size reduced and leading tightened; baseline ~12-14mm
  from top.
- F5 Title-slide fixed 3-row grid eliminating subtitle/QR/author
  collisions.
- F6 `\flat` guarded with `\ifmmode` so `\amssymb`'s music symbol
  survives (Park uses `\flatarrow` rename instead — mathastext
  collision).
- F7 Dropped `\renewcommand{\includegraphics}` with `\centering`
  injection (broke inside tabular/TikZ). Replaced with opt-in
  `\centergraphics`.
- F8 Footer progress-bar divide-by-zero guarded
  (`\ifnum\inserttotalframenumber>0 … \fi`).
- F9 `\ifx\insertsection\@empty` replaced with `\ifnum\value{section}>0`.
- F10 `\trackcaps` helper ported from sato.sty so
  `\MakeUppercase{<Beamer insert>}` no longer triggers
  `\__text_expand_space:w` errors. Critical for Studio.

### Body content
- New example body at `example-body.tex`: a policy briefing on US
  export controls of frontier AI models and EU policy options
  (matching Julian's research domain).

### Review packets
- `reviews/luhmann-sty-design-2026-06-13/` — round 1 (5 SV-design
  personas: Linear/Cursor, Anthropic/Claude, Stripe/Notion,
  Apple/Editorial, Arc/Raycast) + synthesis.
- `reviews/luhmann-sty-design-2026-06-13/round2/` — round 2 (3 design
  profs: Vogel/typography, Marchetti/editorial, Iyer/UX-projection
  + 3 LaTeX experts: Janků/architecture, Schenk/robustness,
  Tanaka/metrics) + synthesis with the F1-F10 fix list.

### Planned for v3.0 final
- Multi-theme dispatcher: `\usepackage[<variant>,<mode>]{luhmann}`.
- Metropolis-style modular refactor: `luhmann-base.sty` +
  `luhmann-color-<theme>.sty` + `luhmann-font-<theme>.sty` +
  `luhmann-inner-<theme>.sty` + `luhmann-outer-<theme>.sty` per
  Janků's plan. ~70% code duplication across the seven .sty files
  goes away.

---

## [2.0] — 2026-06-13

A full design pass. The style still belongs to the same family as v1
(lowercased small-caps, muted grayscale, BielefeldGreen accent), but every
slide type was revisited and re-typeset.

### Added
- **Dark mode** — package option `\usepackage[dark]{luhmann}` flips the
  palette across the entire deck. TikZ figures using the semantic colors
  (`ink`, `accent`, `ink20`, `ink60`) adapt automatically.
- **Semantic palette** — paired light/dark colors named by role rather
  than appearance (`paper`, `ink`, `ink60`, `ink20`, `accent`, `pos`,
  `neg`, `neu`). `BielefeldGreen`, `BlackGray`, `DarkGray`, `LightGray`
  kept as backwards-compatible aliases for existing decks.
- **Auto section divider slides** — `\section{title}` now emits a full
  divider slide (Roman numeral above, large lowercased title, accent rule).
  Disable with package option `nosectionslide`.
- **Footer with section name + progress bar** — every non-title,
  non-divider, non-`[plain]` slide gets a thin footer showing the current
  section name (left), page count (right), and a progress fill underneath
  a hairline rule. Disable with `nofooter` or `noprogress`.
- **`latexmkrc`** so `latexmk` builds `example.tex` and `example-dark.tex`
  out of the box.
- **GitHub Actions workflow** that compiles both example PDFs on every
  push and pull request.
- **GitHub Actions release workflow** that builds a release bundle
  (`luhmann.zip`) on every `v*` tag and attaches it to the release.
- **`example-dark.tex`** and a shared **`example-body.tex`** so the same
  body renders in both modes.
- This `CHANGELOG.md`.

### Changed
- **Title page** rebuilt: anchored low-left (instead of floating mid-page);
  institute eyebrow line above title; accent rule between title and
  subtitle; subtitle subordinated (smaller, `ink60`); author/date and QR
  code share a baseline at the bottom. QR collapses entirely when
  `\slidelink{}` is not set (no more empty placeholder).
- **Last slide** rewritten as a wordmark: title repeated in `ink60`,
  accent rule, author · date in lowercased small-caps, optional QR
  matching title slide position.
- **Frame titles** — hairline `ink20` rule under every frame title pins
  the head of the slide. Frame-title size bumped to `\Large`.
- **TOC entries** — hairline accent numerals replace the default
  numbered-circle bullets.
- **Alerts** desaturated: `\al` (BielefeldGreen accent), `\alg` (forest),
  `\alr` (oxblood), `\alb` (slate blue) live in the same tonal world as
  the rest of the palette. Interface unchanged.
- **Itemize bullets** — accent en-dash replaces the dim middot.
- **Blocks** — hairline `ink20` style replaces the rounded-shadow look.
- **`example.tex`** rewritten as a richer kitchen-sink deck exercising
  all nine slide types: title, TOC, section divider, itemize, two-column
  text+image, table, TikZ schematic, fullscreen image, last slide.

### Fixed
- Conflicting duplicate `\setbeamertemplate{footline}` calls in the old
  style (one disabling, one enabling).
- Title page silently rendered an empty QR placeholder when
  `\slidelink{}` was not set.

## [1.0] — 2025-04-09

Initial public release. Adapted from
[latex-presentation](https://github.com/pmichaillat/latex-presentation)
by Pierre-Olivier Michaillat.

### Added
- Beamer style with Source Sans Pro text, Source Code Pro monospace,
  Euler math, lowercased small-caps titles, BielefeldGreen accent.
- Title page with QR code support via `\slidelink{}`.
- Alert macros `\al`, `\alg`, `\alr`, `\alb`.
- List environments `wideitemize`, `wideenumerate`, `\dash`, `\subitem`.
- Section macro `\heading`, closing `\lastslide`.
- Pictogram shortcuts `\up`, `\down`, `\flat`, `\then`, `\so`.
- James Bond Q-Branch example deck.
