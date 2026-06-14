# luhmann.sty

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Build](https://github.com/julianhinz/luhmann.sty/actions/workflows/build.yml/badge.svg)](https://github.com/julianhinz/luhmann.sty/actions/workflows/build.yml)
[![Latest release](https://img.shields.io/github/v/release/julianhinz/luhmann.sty?label=release)](https://github.com/julianhinz/luhmann.sty/releases/latest)
[![Open in Overleaf](https://img.shields.io/badge/open-in--overleaf-47A141?logo=overleaf&logoColor=white)](https://www.overleaf.com/docs?snip_uri=https://github.com/julianhinz/luhmann.sty/releases/latest/download/luhmann.zip)

A multi-theme LaTeX Beamer system. Seven sibling themes, each a complete
visual identity, loaded via one package option. Designed for academic
talks, policy briefings, and seminars where the deck should feel like a
single coherent object.

![Theme catalog — all 7 title slides](docs/compare-titles.png)

---

## Quick start

```latex
\documentclass[aspectratio=169]{beamer}
\usepackage[voss,dark]{luhmann}      % theme + optional mode

\title{your title}
\subtitle{your subtitle}
\author{your name}
\institute{your institution}
\date{\today}
\slidelink{https://example.com/slides}   % optional QR

\begin{document}
\frame{\titlepage}

\section{Background}
\begin{frame}{your first frame}
  \begin{itemize}
  \item ordinary item
  \item \al{accented} statement
  \item \alr{warning}, \alg{good news}, \alb{neutral note}
  \end{itemize}
\end{frame}

\lastslide
\end{document}
```

`\usepackage{luhmann}` with no theme defaults to **classic**.
`\usepackage[voss]{luhmann}` loads any other theme.
Append `dark` for the dark palette of that theme.

---

## The seven themes

| Theme | Identity | Accent | Best for |
|---|---|---|---|
| **classic** | v1 evolution — Source Sans Pro + lowercased small-caps + BielefeldGreen | `#006633` | Conservative default, drop-in replacement for v1/v2 |
| **voss** | Linear/Cursor — dark-default, Inter + Inconsolata, left-rail accent block | cobalt `#2454D4` | Modern technical talks |
| **park** | Anthropic/Claude — warm cream, EB Garamond italic display | terra cotta `#B25638` | Scholarly seminars, restrained quarterlies |
| **kim** | Stripe/Notion — sentence case, scshape demoted to metadata, Source Sans Pro | quiet indigo `#2D3773` | Institutional briefings (Bundesbank, Commission) |
| **castellano** | Apple/Editorial — generous whitespace, IBM Plex Sans, no chrome | dust blue `#4A6076` | Invited public lectures |
| **sato** | Arc/Raycast — graph paper substrate, 180pt section numerals, italic display | cobalt `#1E3FB0` + terracotta | Thought-leader policy talks |
| **studio** | Studio binary palette — alternating-surface section dividers, mono lockup | off-white ↔ near-black | Big conferences, magazine-cover energy |

### Comparison galleries

**Section dividers:**

![Section dividers](docs/compare-sections.png)

**Content slides (`the state of play`):**

![Content slides](docs/compare-content.png)

**Last slides:**

![Last slides](docs/compare-lastslides.png)

### Per-theme galleries

Each theme rendered across 8 representative slide types (title, section
divider, itemize content, two-column with image, table, schematic,
fullscreen, last slide). Click the file links to open the full 16:9
image.

- [classic](docs/gallery-classic.png) · [voss](docs/gallery-voss.png) · [park](docs/gallery-park.png) · [kim](docs/gallery-kim.png)
- [castellano](docs/gallery-castellano.png) · [sato](docs/gallery-sato.png) · [studio](docs/gallery-studio.png)

### Light + dark side-by-side

Each theme has both modes. Example (classic):

![Classic light + dark](docs/gallery-modes-classic.png)

Modes per theme: [classic](docs/gallery-modes-classic.png) · [voss](docs/gallery-modes-voss.png) · [park](docs/gallery-modes-park.png) · [kim](docs/gallery-modes-kim.png) · [castellano](docs/gallery-modes-castellano.png) · [sato](docs/gallery-modes-sato.png) · [studio](docs/gallery-modes-studio.png)

---

## Package options

| Option | Effect |
|---|---|
| `<theme>` | Theme name (`classic`, `voss`, `park`, `kim`, `castellano`, `sato`, `studio`). Default: `classic`. |
| `dark` | Flip the palette to dark mode. Default: `light`. |
| `light` | Light mode (the default; pass explicitly to override). |
| `nofooter` | Suppress the footer entirely. |
| `noprogress` | Keep the footer but hide the progress fill. |
| `nosectionslide` | Don't auto-emit a section divider on `\section{…}`. |
| `chrome` | castellano-only — restore section + progress footer (off by default in castellano). |

Combine freely, e.g. `\usepackage[sato,dark,nofooter]{luhmann}`.

Unknown theme names are treated as **custom themes** (see below).

---

## Macros

| Macro | Purpose |
|---|---|
| `\al{…}` | Accent inline alert |
| `\alg{…}` | Positive alert |
| `\alr{…}` | Negative alert |
| `\alb{…}` | Neutral alert |
| `\textsb{…}` | Semibold (uses theme's font) |
| `\slidelink{URL}` | QR URL for title + last slide |
| `\lastslide` | Closing wordmark slide |
| `\heading{…}` | Theme-specific large heading (overridable) |
| `\centergraphics[opts]{file}` | Centered `\includegraphics` wrapper |
| `\trackcaps{\insert…}` | `\MakeUppercase`-safe wrapper for Beamer inserts |
| `wideitemize` / `wideenumerate` | List with extra `\itemsep` |
| `\dash` | Right-arrow continuation item |
| `\subitem` | Tight indented item |
| `\up` `\down` `\then` `\so` | Arrow pictograms (`↑` `↓` `↝` `⇒`) |

All four alert macros accept an optional Beamer overlay spec:
`\al<2->{revealed on slide 2}`.

---

## Custom themes

Any theme name not in the built-in list is treated as a custom theme.
Provide four files anywhere on your `TEXINPUTS`:

```
luhmann-color-mytheme.sty    palette + Beamer color slots
luhmann-font-mytheme.sty     font packages + Beamer font slots
luhmann-inner-mytheme.sty    frametitle + itemize + blocks templates
luhmann-outer-mytheme.sty    title page + section divider + footer + lastslide
```

Each color file MUST define `paper`, `ink`, `ink60`, `ink20`, `accent`,
`pos`, `neg`, `neu` — `luhmann.sty` checks these at `\begin{document}`
and reports a clear error if any are missing.

**Inheritance:** a custom theme can reuse three slots from an existing
theme by `\RequirePackage`-ing them. Example — keep kim's layout but
swap in a terra-cotta palette:

```latex
% luhmann-color-mycustom.sty
\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{luhmann-color-mycustom}[2026/06/14]
\definecolor{paper}{RGB}{250,249,246}
\definecolor{ink}{RGB}{28,28,30}
% … rest of palette with terra cotta accent …
\colorlet{BlackGray}{ink}\colorlet{DarkGray}{ink60}\colorlet{LightGray}{ink20}
\setbeamercolor{background canvas}{bg=paper}
\setbeamercolor{normal text}{fg=ink, bg=paper}
% (Beamer color slots …)
```

Then create `luhmann-font-mycustom.sty`, `luhmann-inner-mycustom.sty`,
`luhmann-outer-mycustom.sty` that each `\RequirePackage` the kim slot
they want to inherit. Load with `\usepackage[mycustom]{luhmann}`.

---

## Examples

Seven kitchen-sink decks (one per theme) live at
[`example-<theme>.tex`](.) and `example-<theme>-dark.tex`. The shared
body is [`example-body.tex`](example-body.tex) — a policy briefing on
US export controls of frontier AI models and EU policy options.

Compile any of them with `latexmk`:

```bash
make examples   # build all 14 PDFs (7 themes × 2 modes)
make galleries  # regenerate the gallery PNGs
make tests      # run the smoke test
make release    # assemble luhmann.zip
```

Or just `latexmk -pdf example-voss.tex` for a single theme.

---

## Requirements

A reasonably current TeX distribution (TeX Live 2024 or newer, MacTeX,
MiKTeX). Themes load different fonts; on a minimal install you may need:

```
tlmgr install sourcesanspro sourcecodepro inter ebgaramond \
              inconsolata plex-sans plex-mono opensans \
              mnsymbol mathalpha bm mathastext microtype \
              qrcode textpos xparse xstring \
              booktabs multirow caption \
              beamer latexmk
```

All packages are standard CTAN / TeX Live components.

---

## Architecture

`luhmann.sty` is a thin dispatcher (~85 lines). It parses options and
loads:

1. `luhmann-base.sty` — shared infrastructure: alert macros, `\trackcaps`,
   `\slidelink`, `\lastslide` shell, `\AtBeginSection` hook, pictograms,
   list macros, color-slot guard.
2. `luhmann-color-<theme>.sty` — palette (light + dark via `\ifluhmann@dark`).
3. `luhmann-font-<theme>.sty` — font packages + size table.
4. `luhmann-inner-<theme>.sty` — frametitle, itemize, blocks.
5. `luhmann-outer-<theme>.sty` — title page, section divider, footer, lastslide.

Each theme is ~5-10× smaller than its v3-rc standalone predecessor;
~70% code duplication across themes was eliminated by the round-2
modular refactor. See
[`CHANGELOG.md`](CHANGELOG.md) for the full v3.0 story.

---

## Releases

Tagged releases (`v3.0`, `v3.1`, …) publish a `luhmann.zip` bundle
containing all `.sty` files, the 14 example PDFs, galleries, and the
README + CHANGELOG. The **Open in Overleaf** badge always points at the
latest stable bundle.

---

## Citation

```bibtex
@misc{luhmann,
    title  = {luhmann: A multi-theme LaTeX Beamer system},
    author = {Hinz, Julian},
    year   = {2026},
    note   = {\url{https://julianhinz.com/luhmann}},
}
```

---

## License

[MIT](LICENSE)

---

## Attribution

Originally adapted from
[latex-presentation](https://github.com/pmichaillat/latex-presentation)
by Pierre-Olivier Michaillat (now the `classic` theme). The v3.0
multi-theme system grew out of two design-review rounds in mid-2026
(5 SV-design personas, then 3 design professors + 3 LaTeX experts).
