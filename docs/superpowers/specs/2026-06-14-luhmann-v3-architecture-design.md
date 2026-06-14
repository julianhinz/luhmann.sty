# luhmann.sty v3.0 — multi-theme dispatcher + metropolis-style modular refactor

**Status:** approved design
**Date:** 2026-06-14
**Repo:** `~/Repositories/luhmann.sty/`
**Prior work:** v3-rc with 7 standalone variants in `variants/`. Round-1 + round-2 design reviews in `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/research-wiki/reviews/luhmann-sty-design-2026-06-13/`.

## Purpose

Collapse the 7 standalone variant `.sty` files (`variants/{voss,park,kim,castellano,sato,studio,classic}.sty`, each ~400–660 lines, ~70% duplicated code) into a metropolis-inspired modular package with a single dispatching `luhmann.sty`. Public API becomes `\usepackage[<theme>,<mode>]{luhmann}` for any of the 7 themes plus user-supplied custom themes.

## Decisions made

| Decision | Choice | Rationale |
|---|---|---|
| Backwards compat for `\usepackage{voss}` etc. | **Hard break at v3.0** | v3-rc never tagged; no real-world decks. Clean code wins. |
| Option syntax | **Positional**: `\usepackage[voss,dark,nofooter]{luhmann}` | Matches metropolis. Compact. |
| Theme migration sequencing | **All 7 in parallel** | Existing variants are the implicit interface contract. Risk acceptable. |
| Per-theme file granularity | **Metropolis canon: 4 files** (`luhmann-{color,font,inner,outer}-<theme>.sty`) | Maximum reuse; a custom theme can inherit 3 slots and override 1. |
| Extensibility | **Convention-based** | Any `luhmann-{color,font,inner,outer}-<name>.sty` quadruple on `TEXINPUTS` works. |
| Repo layout | **Flat top-level** | CTAN/Overleaf friendly. metropolis does this. |
| Default theme | `classic` | Sharpest backwards compatibility with v2.0 decks. |
| Default mode | `light` universally | All themes (including voss) default to light. `[voss,dark]` gives voss its intended dark identity. Per-theme mode defaults rejected — adds dispatcher complexity for one variant. Documented prominently in README so voss users know to add `[dark]`. |
| Implementation approach | **Base-first, then 7-parallel migration** | Lowest overhead; existing variants ARE the contract. Phase A builds base+dispatcher sequentially (one focused session); Phase B migrates the 7 themes in parallel. The user's "all 7 in parallel" choice referred to theme migration sequencing, not the base/dispatcher prerequisite. |

## Architecture

### Final file layout

```
~/Repositories/luhmann.sty/
├── luhmann.sty                                  # master + dispatcher
├── luhmann-base.sty                             # shared infrastructure
├── luhmann-color-{classic,voss,park,kim,castellano,sato,studio}.sty   # 7 × palette
├── luhmann-font-{classic,voss,park,kim,castellano,sato,studio}.sty    # 7 × fonts + sizes
├── luhmann-inner-{classic,voss,park,kim,castellano,sato,studio}.sty   # 7 × frametitle, itemize, blocks
├── luhmann-outer-{classic,voss,park,kim,castellano,sato,studio}.sty   # 7 × title page, section, footer, lastslide
│
├── example.tex                                  # canonical = [classic] (default)
├── example-{classic,voss,park,kim,castellano,sato,studio}.tex         # 7 × per-theme wrapper
├── example-{classic,voss,park,kim,castellano,sato,studio}-dark.tex    # 7 × dark mode
├── example-body.tex                             # AI export controls briefing (shared, unchanged)
│
├── example-{classic,voss,park,kim,castellano,sato,studio}.pdf         # 7 × compiled light
├── example-{classic,voss,park,kim,castellano,sato,studio}-dark.pdf    # 7 × compiled dark
│
├── docs/
│   ├── gallery-<theme>.png × 7                  # per-theme 8-slide 4×2 overview
│   ├── gallery-modes-<theme>.png × 7            # light/dark side-by-side per theme
│   ├── compare-titles.png                       # 7-up title slide comparison
│   ├── compare-sections.png                     # 7-up section divider
│   ├── compare-content.png                      # 7-up content slide
│   └── compare-lastslides.png                   # 7-up last slide
│
├── tests/
│   ├── smoke.tex                                # minimal 3-slide test
│   └── luhmann-{color,font,inner,outer}-smoke.sty  # near-empty stubs
│
├── Makefile                                     # examples, galleries, tests, release
├── CHANGELOG.md                                 # v3.0 final notes
├── README.md                                    # rebuilt with theme catalog
├── latexmkrc                                    # builds all examples
└── .github/workflows/
    ├── build.yml                                # compile all + galleries on push/PR
    └── release.yml                              # bundle luhmann.zip on v* tag

deleted: variants/, top-level gallery-light.png + gallery-dark.png, example-dark.svg
```

### Dispatcher flow (single load: `\usepackage[voss,dark]{luhmann}`)

1. `luhmann.sty` processes positional options:
   - theme name (`classic`/`voss`/`park`/`kim`/`castellano`/`sato`/`studio` OR a custom name via `\DeclareOption*`)
   - mode (`light`/`dark`)
   - knobs (`nofooter`, `noprogress`, `nosectionslide`, `chrome`)
   Sets `\luhmann@theme`, `\luhmann@mode`, `\if@luhmann@<knob>` flags.
2. `\RequirePackage{luhmann-base}` — shared infrastructure.
3. `\RequirePackage{luhmann-color-\luhmann@theme}` — palette (reads `\ifluhmann@dark`).
4. `\RequirePackage{luhmann-font-\luhmann@theme}` — fonts + Beamer font slots.
5. `\RequirePackage{luhmann-inner-\luhmann@theme}` — frametitle / itemize / blocks.
6. `\RequirePackage{luhmann-outer-\luhmann@theme}` — title page / section divider / footer / lastslide.

### Component ownership

#### `luhmann.sty` — master + dispatcher
**Only** option parsing, theme/mode resolution, ordered `\RequirePackage` cascade. ~50 lines.

#### `luhmann-base.sty` — shared infrastructure (theme-agnostic)
- Beamer base (`\usetheme{Boadilla}`, color theme placeholder)
- Package loads: `xcolor[dvipsnames]`, `xparse`, `qrcode`, `textpos`, `MnSymbol`, `mathalpha[cal=euler,bb=fourier]`, `bm`, `mathastext[…]`, `microtype`, `setspace[onehalfspacing]`, `booktabs`, `multirow`, `caption`, `xstring`
- Alert macros `\al/\alg/\alr/\alb` (forward-reference `accent/pos/neg/neu`)
- `\trackcaps` (\MakeUppercase-safe wrapper for Beamer inserts)
- `\slidelink{<url>}` — computes `\luhmann@hostvalue` via xstring at slidelink time
- `\centergraphics` (F7 replacement)
- `\flat` guard (`\ifmmode \else \textrightarrow\,\fi`)
- List macros: `\wideitemize`, `\wideenumerate`, `\dash`, `\subitem`
- Pictograms: `\up`, `\down`, `\then`, `\so`
- `\heading{…}` shell (theme overrides visual)
- `\AtBeginSection[]` hook → calls `\luhmann@sectiondivider` (guarded by `\if@luhmann@sectionslide`)
- `\lastslide` shell → calls `\luhmann@lastslide@template`
- Legacy color aliases: `BielefeldGreen` constant + `\colorlet` `BlackGray`/`DarkGray`/`LightGray`
- `\AtBeginDocument` color-slot guard (errors if a custom theme's color file misses required slots)
- `\providecommand` fallbacks for `\luhmann@sectiondivider` and `\luhmann@lastslide@template`

Target: ~250–300 lines. Currently lives 7× across variants.

#### `luhmann-color-<theme>.sty` — palette only
Defines (always required): `paper`, `ink`, `ink60`, `ink20`, `accent`, `pos`, `neg`, `neu`.
Optional extras: e.g. `accent2`, `paper2` (sato), `ink70`/`ink40`/`ink15` (kim/castellano).
`\ifluhmann@dark` branch for dark-mode RGBs.
Target: ~30–50 lines per file.

#### `luhmann-font-<theme>.sty` — fonts + size table
Font package loads (Inter / Plex / Garamond / Source Sans / OpenSans). All `\setbeamerfont{…}` calls (title, subtitle, frametitle, normal text, itemize body, footline, etc.). Theme-specific font macros (e.g. sato's `\displayitalic`).
Target: ~50–80 lines.

#### `luhmann-inner-<theme>.sty` — inside the frame
- `\setbeamertemplate{frametitle}{…}`
- `\setbeamertemplate{itemize item/subitem/subsubitem}{…}`
- `\setbeamertemplate{enumerate item/…}{…}`
- `\setbeamertemplate{blocks}{…}`
- Theme-specific frame-title decoration (voss's left-rail bar, sato's cobalt block)
Target: ~70–120 lines.

#### `luhmann-outer-<theme>.sty` — outside the content
- `\setbeamertemplate{title page}{…}` (with host-only QR, fixed-grid composition)
- `\def\luhmann@sectiondivider{…}` (called by base's `\AtBeginSection`)
- `\setbeamertemplate{footline}{…}` (with footer-safe-zone + `\ifnum\inserttotalframenumber>0` guard)
- `\def\luhmann@lastslide@template{…}` (called by base's `\lastslide`)
Target: ~100–150 lines.

## Data flow

### Compile time (option parsing → cascade load)

Standard LaTeX option processing: `\DeclareOption*` accepts unknown names as custom theme names. `\ProcessOptions` runs, then `\RequirePackage` calls happen in order — base → color → font → inner → outer.

### Runtime (per-frame rendering)

Forward references via `\textcolor{accent}{…}` (in base) are safe — Beamer evaluates color names at render time, after color files have loaded.

`\AtBeginSection[]` hook fires on `\section{…}` → calls `\luhmann@sectiondivider` (defined by outer file). Guarded by `\if@luhmann@sectionslide`.

`\lastslide` calls `\luhmann@lastslide@template` (defined by outer file).

### Mode as compile-time switch (not runtime)

`[dark]` is set once at `\usepackage` time and baked into the palette at color-file load. No per-frame `\if@luhmann@dark` checks. Dark mode is a different `luhmann-color-<theme>.sty` codepath, not a runtime toggle.

## Error handling

| Failure | Behavior | Hardening |
|---|---|---|
| Unknown theme name | TeX `! LaTeX Error: File 'luhmann-color-X.sty' not found.` | None — informative as-is |
| `[light,dark]` collision | Last wins, silent | Emit `\PackageWarning` |
| Missing slot file in custom theme | Same package-not-found error per slot | None |
| Required color undefined | Custom error at `\AtBeginDocument` naming the missing slot | **Implement** |
| `\luhmann@sectiondivider` or `\luhmann@lastslide@template` not defined | Sensible default via `\providecommand` | **Implement** |

The `\AtBeginDocument` color-slot guard in `luhmann-base.sty`:

```latex
\AtBeginDocument{%
  \@for\luhmann@col:={paper,ink,ink60,ink20,accent,pos,neg,neu}\do{%
    \@ifundefined{\string\color@\luhmann@col}{%
      \PackageError{luhmann}%
        {Color '\luhmann@col' not defined by theme '\luhmann@theme'}%
        {Every theme's luhmann-color-<theme>.sty must define paper, ink, ink60,
         ink20, accent, pos, neg, neu. See README §custom-themes.}%
    }{}%
  }%
}
```

## Testing

### 5a. Smoke test — base + dispatcher work standalone

`tests/smoke.tex` + `tests/luhmann-{color,font,inner,outer}-smoke.sty` (near-empty stubs).
**Gate:** compiles to ≥3 pages, no errors. Run before the 7 parallel theme migrations begin.

### 5b. Parity test — each theme produces same-or-better output vs current `variants/`

Each migration agent verifies:
1. New `example-<theme>.pdf` builds via `\usepackage[<theme>]{luhmann}` (and `[<theme>,dark]`)
2. Page count = 11
3. Per-page pixel diff via `pdftoppm -r 100 -png` + `magick compare -metric AE -fuzz 5%`; absolute error pixel count ≤3% of total pixels per page vs current `variants/example-<theme>.pdf`
4. Both light and dark variants pass

**Gate:** migration is "done" only when parity passes. Out-of-tolerance pages fail. Agent gets 3 iterations to converge; escalates to user if not.

### 5c. Integration matrix — all 14 example PDFs build clean

```bash
make examples  # builds all 14 PDFs
```

Wrapper script greps every `.log` for `^!` and aborts on any error.

### 5d. CI integration

`.github/workflows/build.yml` extended to:
- `make examples` (compile all 14)
- `make galleries` (generate PNGs)
- Verify all expected PNG files exist
- Attach PDFs + galleries as artifacts on PR; bundle in `luhmann.zip` on `v*` tag

### 5e. Extensibility smoke test (manual, run once before v3.0 tag)

Document procedure in README: write `luhmann-{color,font,inner,outer}-mycustom.sty` 4-tuple that inherits 3 slots from `kim` and overrides only color. Compile `\usepackage[mycustom]{luhmann}` against `example-body.tex`. PDF must reflect custom palette over kim's layout.

## Build automation (Makefile additions)

```make
themes := classic voss park kim castellano sato studio

.PHONY: examples galleries tests release clean

examples: $(foreach t,$(themes),example-$(t).pdf example-$(t)-dark.pdf)

example-%.pdf: example-%.tex example-body.tex luhmann.sty luhmann-base.sty
	latexmk -pdf -interaction=nonstopmode $<

galleries: $(foreach t,$(themes),docs/gallery-$(t).png docs/gallery-modes-$(t).png) \
           docs/compare-titles.png docs/compare-sections.png \
           docs/compare-content.png docs/compare-lastslides.png

docs/gallery-%.png: example-%.pdf
	mkdir -p docs/.tmp
	pdftoppm -r 100 -png $< docs/.tmp/$*
	magick montage docs/.tmp/$*-01.png docs/.tmp/$*-03.png docs/.tmp/$*-04.png \
	  docs/.tmp/$*-05.png docs/.tmp/$*-06.png docs/.tmp/$*-07.png \
	  docs/.tmp/$*-09.png docs/.tmp/$*-11.png \
	  -tile 4x2 -geometry 720x405+10+10 -background "#202024" $@

tests: tests/smoke.pdf
tests/smoke.pdf: tests/smoke.tex tests/luhmann-color-smoke.sty
	cd tests && latexmk -pdf -interaction=nonstopmode smoke.tex

clean:
	latexmk -C
	rm -f docs/.tmp/*
```

## README structure (rebuilt)

1. Hero image: `docs/compare-titles.png` (all 7 title slides at a glance)
2. Quick start — `\usepackage[voss,dark]{luhmann}` + 3-line example
3. Theme catalog — per-theme card with `docs/gallery-<theme>.png` + when-to-use
4. Mode toggle — `docs/gallery-modes-<theme>.png` showing one theme in both modes
5. Comparison grids — sections, content, last slides side by side
6. Options table (`dark`/`light`/`nofooter`/`noprogress`/`nosectionslide`/`chrome`)
7. Custom themes — convention, 4-tuple requirement, inheritance examples
8. Macro reference (alerts, lists, pictograms, helpers)
9. Requirements + installation
10. Releases + citation + license

## CHANGELOG entry (v3.0)

- **Multi-theme dispatcher** `\usepackage[<theme>,<mode>]{luhmann}` for 7 built-in themes + user-supplied custom themes
- **Metropolis-style modular split**: `luhmann-base.sty` + 28 per-theme files (`luhmann-{color,font,inner,outer}-<theme>.sty`)
- **Eliminates ~70% code duplication** (variants/ deleted)
- **Hard break** from v3-rc standalone `\usepackage{voss}` etc. (never tagged, no real-world decks affected)
- **All round-2 fixes preserved** (F1–F10 universal + per-theme specifics from `reviews/luhmann-sty-design-2026-06-13/round2/synthesis.md`)
- **Convention-based custom themes** — drop 4 files on TeX path, your `[mycustom]` works
- **AtBeginDocument color-slot guard** for clean custom-theme error messages
- **14 example PDFs** + comparison galleries shipped with the release

## Migration plan (executable)

### Phase A: base + dispatcher (1 session, no agents)

1. Write `luhmann.sty` dispatcher
2. Write `luhmann-base.sty` by extracting common code from `variants/classic.sty` (cleanest reference)
3. Write smoke-test stubs `tests/luhmann-{color,font,inner,outer}-smoke.sty`
4. Compile `tests/smoke.tex` — gate passes if ≥3 pages, no errors
5. Commit checkpoint

### Phase B: 7 parallel theme migrations

Each agent gets:
- Their `variants/<theme>.sty`
- Goal: produce 4 files (`luhmann-{color,font,inner,outer}-<theme>.sty`) in `~/Repositories/luhmann.sty/`
- Produce example wrapper (`example-<theme>.tex` and `example-<theme>-dark.tex`)
- Verify parity (page count + ≤3% per-page pixel diff vs current `variants/example-<theme>.pdf`)
- 3-iteration budget

Output: 28 per-theme files + 14 example wrappers. All 14 PDFs build clean.

### Phase C: integration + cleanup

1. Write Makefile additions
2. Update `latexmkrc`
3. Rebuild galleries via `make galleries`
4. Rewrite README per structure above
5. Update CHANGELOG with v3.0 final entries
6. Delete `variants/`, top-level stale gallery PNGs
7. Update `.github/workflows/build.yml`
8. Final smoke + parity sweep
9. Tag v3.0
10. Update research-wiki infrastructure page

## Open questions (NONE — all settled in brainstorming)

All design decisions made during brainstorming. Ready for `writing-plans`.
