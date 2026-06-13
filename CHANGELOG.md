# Changelog

All notable changes to **luhmann.sty** are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project loosely adheres to [Semantic Versioning](https://semver.org/).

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
