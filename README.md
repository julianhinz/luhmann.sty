# luhmann.sty

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Build](https://github.com/julianhinz/luhmann.sty/actions/workflows/build.yml/badge.svg)](https://github.com/julianhinz/luhmann.sty/actions/workflows/build.yml)
[![Latest release](https://img.shields.io/github/v/release/julianhinz/luhmann.sty?label=release)](https://github.com/julianhinz/luhmann.sty/releases/latest)
[![Open in Overleaf](https://img.shields.io/badge/open-in--overleaf-47A141?logo=overleaf&logoColor=white)](https://www.overleaf.com/docs?snip_uri=https://github.com/julianhinz/luhmann.sty/releases/latest/download/luhmann.zip)

A slim LaTeX **Beamer** theme for academic and professional presentations.
Lowercased small-caps titles, muted grayscale palette with a single
accent, Source Sans Pro + Euler math, half-line spacing. Adapted from
Pierre-Olivier Michaillat's
[latex-presentation](https://github.com/pmichaillat/latex-presentation)
and sharpened for everyday seminar use.

![Light-mode gallery](gallery-light.png)

It ships a **dark mode** as a single package option that flips the
entire palette without per-slide overrides:

![Dark-mode gallery](gallery-dark.png)

---

## Quick start

### Option A — Open in Overleaf

Click the **Open in Overleaf** badge above. It pulls the latest release
bundle (`luhmann.sty` plus the worked examples) into a new Overleaf
project.

### Option B — Local

```bash
git clone https://github.com/julianhinz/luhmann.sty.git
cd luhmann.sty
latexmk            # builds example.pdf and example-dark.pdf
```

To use the style in your own deck, copy `luhmann.sty` next to your
`.tex` file and add:

```latex
\documentclass[aspectratio=169]{beamer}
\usepackage{luhmann}        % or \usepackage[dark]{luhmann}

\title{your title}
\subtitle{your subtitle}
\author{your name}
\institute{your affiliation}
\date{\today}
\slidelink{https://example.com/slides}   % optional QR

\begin{document}
\frame{\titlepage}

\section{Background}
\begin{frame}{first frame}
  \begin{itemize}
  \item here we go
  \end{itemize}
\end{frame}

\lastslide
\end{document}
```

---

## Package options

| Option | Effect |
|---|---|
| `dark` | Flip the entire palette to dark mode. Default is light. |
| `light` | Light mode (the default; pass explicitly to override a global). |
| `nofooter` | Suppress the section + page-number footer on every slide. |
| `noprogress` | Keep the footer but hide the progress-bar fill segment. |
| `nosectionslide` | Don't auto-emit a section divider slide on `\section{...}`. |

Combine freely, e.g. `\usepackage[dark,noprogress]{luhmann}`.

---

## What's in the box

- **Title page** — anchored low-left. Eyebrow institute → title → accent
  rule → subtitle → baseline author · date · optional QR. QR collapses
  entirely if `\slidelink{}` is unset.
- **Auto section dividers** — `\section{title}` emits a full divider
  slide (Roman numeral, large lowercased title, accent rule). Disable
  with `nosectionslide`.
- **Hairline frame titles** — every frame title is lowercased small-caps
  with a thin `ink20` rule underneath, pinning the head of the slide.
- **Footer with progress** — section name (left) + page count (right)
  above a hairline, with an accent-colored progress fill underneath.
- **Wordmark last slide** — `\lastslide` renders a closing card with the
  title repeated in `ink60`, accent rule, author · date, and optional QR
  matching the title slide.
- **Typography** — Source Sans Pro (text), Source Code Pro (mono), Euler
  math via `mathalpha`, `\onehalfspacing`, microtype, no ligatures.

### Semantic colors

The palette is named by role, not by appearance, so the same TikZ code
renders correctly in both modes.

| Color | Light | Dark | Role |
|---|---|---|---|
| `paper` | `#FAF9F6` | `#161618` | Canvas |
| `ink` | `#1C1C1E` | `#E8E6E0` | Primary text |
| `ink60` | `#6E6E73` | `#96948E` | Secondary text |
| `ink20` | `#D2D0CA` | `#464442` | Hairlines, dividers |
| `accent` | `#006633` | `#4EA86C` | Accent (BielefeldGreen default) |
| `pos` | `#2F6D3E` | `#78B482` | Positive alert |
| `neg` | `#9E3434` | `#D26E6E` | Negative alert |
| `neu` | `#2A5482` | `#78A0D2` | Neutral alert |

The legacy names `BielefeldGreen`, `BlackGray`, `DarkGray`, `LightGray`
remain available as aliases for backwards compatibility with existing
decks.

### Macros

| Macro | Purpose |
|---|---|
| `\al{...}` | Accent (BielefeldGreen) inline alert |
| `\alg{...}` | Positive (forest) alert |
| `\alr{...}` | Negative (oxblood) alert |
| `\alb{...}` | Neutral (slate blue) alert |
| `\textsb{...}` | Source Sans Pro semibold |
| `\slidelink{URL}` | Set the QR URL for title + last slide |
| `\lastslide` | Closing wordmark slide |
| `\heading{...}` | Legacy section-heading text (use `\section{}` instead) |
| `wideitemize` | `itemize` with extra `\itemsep` |
| `wideenumerate` | `enumerate` with extra `\itemsep` |
| `\dash` | Right-arrow continuation item inside a list |
| `\subitem` | Tight indented item |
| `\up` `\down` `\flat` | Arrow pictograms (`↑` `↓` `→`) |
| `\then` | `↝` (consequence / "then") |
| `\so` | `⇒` (therefore) |

All four alert macros accept an optional Beamer overlay spec:
`\al<2->{revealed on slide 2}`.

---

## Example

See [`example.tex`](example.tex) (light) and
[`example-dark.tex`](example-dark.tex) (dark) for a fictional **James
Bond Q-Branch briefing** exercising every slide type — title, TOC,
section divider, itemize, two-column text + map, table, TikZ schematic,
fullscreen image, last slide. The body lives in
[`example-body.tex`](example-body.tex) and is shared between the two.

Compile both with:

```bash
latexmk            # default targets: example.tex, example-dark.tex
```

---

## Requirements

A reasonably current TeX distribution (TeX Live 2024 or newer, MacTeX,
MiKTeX). On a minimal install you may need to pull in:

```
tlmgr install sourcesanspro sourcecodepro \
              mnsymbol mathalpha bm mathastext \
              microtype setspace \
              qrcode textpos xparse \
              booktabs multirow caption \
              beamer latexmk
```

All packages are standard CTAN / TeX Live components.

---

## Experimental variants (v3.0-rc)

A multi-theme experimental track lives in [`variants/`](variants/). Seven
sibling Beamer themes — each a complete redesign in a distinct visual
language — were generated from a 5-persona design panel (Linear/Cursor,
Anthropic/Claude, Stripe/Notion, Apple/Editorial, Arc/Raycast) plus a
Studio binary palette and a Classic v1-evolution. Each is loaded
standalone for now:

```latex
\usepackage{classic}     % v1 evolution: BielefeldGreen + Source Sans Pro + scshape
\usepackage{voss}        % Linear/Cursor: dark-default, cobalt, Inter + left rail
\usepackage{park}        % Anthropic/Claude: cream + terra cotta + EB Garamond italic
\usepackage{kim}         % Stripe/Notion: off-white + Quiet Indigo, sentence case
\usepackage{castellano}  % Apple Marketing: dust blue + Plex Sans + no chrome
\usepackage{sato}        % Arc/Raycast: cobalt + graph paper + italic display + dot strip
\usepackage{studio}      % Studio: binary off-white + near-black + alternation rhythm
```

Each variant supports a `[dark]` package option (Voss is dark-default
and exposes `[light]` instead). Each renders the same 11-slide
kitchen-sink example body — currently a policy briefing on US export
controls of frontier AI models and EU policy options. Side-by-side
comparisons live at `variants/compare-titles.png`, `compare-sections.png`,
`compare-content.png`. Per-variant 8-slide galleries at
`variants/gallery-<name>.png`. See [`variants/README.md`](variants/README.md)
for the design rationale per variant.

A multi-theme dispatcher (`\usepackage[<variant>,<mode>]{luhmann}`) and
a metropolis-style modular refactor are planned for v3.0 final. See
[`CHANGELOG.md`](CHANGELOG.md) under `[Unreleased — v3.0-rc]`.

---

## Releases

Tagged releases (`v2.0`, `v2.1`, …) publish a `luhmann.zip` bundle
containing the style file, both example wrappers, the shared body, the
compiled PDFs, the README, and the changelog. This is what the **Open
in Overleaf** badge uses, so it always reflects the latest stable
version. See the [releases page](https://github.com/julianhinz/luhmann.sty/releases)
and [`CHANGELOG.md`](CHANGELOG.md) for what changed.

---

## Citation

```bibtex
@misc{luhmann,
    title  = {luhmann: A LaTeX Beamer theme},
    author = {Hinz, Julian},
    year   = {2025},
    note   = {\url{https://julianhinz.com/luhmann}},
}
```

---

## License

[MIT](LICENSE)

---

## Attribution

Adapted from
[latex-presentation](https://github.com/pmichaillat/latex-presentation)
by Pierre-Olivier Michaillat.
