# luhmann.sty v3.0 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refactor the 7 standalone v3-rc variants (`~/Repositories/luhmann.sty/variants/*.sty`) into a metropolis-style modular package — single dispatcher `luhmann.sty` + shared `luhmann-base.sty` + 28 per-theme slot files. Public API becomes `\usepackage[<theme>,<mode>]{luhmann}` for 7 built-in themes plus convention-based custom themes.

**Architecture:** Three phases. Phase A (sequential, one operator): build `luhmann.sty` dispatcher + `luhmann-base.sty` shared infrastructure + smoke-test stubs, gate on smoke compile. Phase B (7 parallel subagents): each migrates one variant to its 4-file slot split (color/font/inner/outer), parity test against the current `variants/example-<theme>.pdf`. Phase C (sequential, one operator): build automation, README rewrite, CHANGELOG, gallery generation, delete `variants/`, tag v3.0.

**Tech Stack:** LaTeX2e + Beamer + pdflatex. Build via `latexmk`. Galleries via `pdftoppm` + `magick`. GitHub Actions for CI. Git for version control.

**Spec:** `docs/superpowers/specs/2026-06-14-luhmann-v3-architecture-design.md`

---

## File structure

### To create (top-level)

```
luhmann.sty                          # master + dispatcher  (~50 lines)
luhmann-base.sty                     # shared infrastructure  (~250-300 lines)
luhmann-color-{classic,voss,park,kim,castellano,sato,studio}.sty   # 7 × palette (~30-50 lines each)
luhmann-font-{classic,voss,park,kim,castellano,sato,studio}.sty    # 7 × fonts/sizes (~50-80 lines each)
luhmann-inner-{classic,voss,park,kim,castellano,sato,studio}.sty   # 7 × frametitle/itemize/blocks (~70-120 lines each)
luhmann-outer-{classic,voss,park,kim,castellano,sato,studio}.sty   # 7 × title/section/footer/lastslide (~100-150 lines each)
example-{classic,voss,park,kim,castellano,sato,studio}.tex         # 7 × thin wrappers (3 lines each)
example-{classic,voss,park,kim,castellano,sato,studio}-dark.tex    # 7 × dark wrappers (3 lines each)
tests/smoke.tex                      # minimal 3-slide test
tests/luhmann-{color,font,inner,outer}-smoke.sty   # near-empty test stubs
docs/gallery-<theme>.png × 7         # per-theme 8-slide overview
docs/gallery-modes-<theme>.png × 7   # light/dark side-by-side
docs/compare-{titles,sections,content,lastslides}.png   # 4 × 7-up comparisons
Makefile                             # examples, galleries, tests, release
```

### To modify

```
luhmann.sty                          # OVERWRITE — was v2.0 monolith, now v3.0 dispatcher
example.tex                          # OVERWRITE — was v2.0 example, now points to [classic]
example-dark.tex                     # OVERWRITE — points to [classic,dark]
README.md                            # rewrite per spec §README structure
CHANGELOG.md                         # add v3.0 final section
latexmkrc                            # extend default_files
.github/workflows/build.yml          # add `make examples` and `make galleries` steps
.github/workflows/release.yml        # bundle all examples + galleries in luhmann.zip
.gitignore                           # add docs/.tmp/, ignore test build artifacts
```

### To delete

```
variants/                            # entire directory
gallery-light.png                    # top-level v2 gallery
gallery-dark.png                     # top-level v2 gallery
example.svg                          # stale
example-dark.svg                     # stale
```

---

## Phase A: Base + Dispatcher

Sequential — one operator session. Gate: smoke-test compiles cleanly. Must complete before any Phase B agent fires.

### Task 1: Pre-flight — confirm v3-rc baseline is committed

**Files:** none (state check)

- [ ] **Step 1: Verify git status is clean**

Run:
```bash
cd ~/Repositories/luhmann.sty && git status -s
```

Expected: clean working tree, no `M` or `??` entries. If there are uncommitted changes from v3-rc, commit them first — see git history before this plan for what was uncommitted.

- [ ] **Step 2: Verify all 7 variants compile**

Run:
```bash
cd ~/Repositories/luhmann.sty/variants && for v in classic voss park kim castellano sato studio; do
  ls example-$v.pdf example-$v-dark.pdf 2>/dev/null || ls example-$v.pdf example-$v-light.pdf 2>/dev/null
done
```

Expected: 14 PDFs listed (voss uses `-light` suffix instead of `-dark`).

- [ ] **Step 3: Note baseline page-count for parity testing**

Run:
```bash
cd ~/Repositories/luhmann.sty/variants && for v in classic voss park kim castellano sato studio; do
  printf "%-12s: " "$v"; pdfinfo example-$v.pdf 2>/dev/null | grep "Pages:"
done
```

Expected: all 7 report `Pages: 11`. This is the parity baseline for Phase B.

---

### Task 2: Write smoke-test stub files

**Files:**
- Create: `tests/luhmann-color-smoke.sty`
- Create: `tests/luhmann-font-smoke.sty`
- Create: `tests/luhmann-inner-smoke.sty`
- Create: `tests/luhmann-outer-smoke.sty`
- Create: `tests/smoke.tex`

- [ ] **Step 1: Create `tests/` dir**

Run:
```bash
cd ~/Repositories/luhmann.sty && mkdir -p tests
```

- [ ] **Step 2: Write color stub**

Create `tests/luhmann-color-smoke.sty`:
```latex
\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{luhmann-color-smoke}[2026/06/14 v3.0 smoke color stub]
% Minimum slots required by luhmann-base.sty
\definecolor{paper}{RGB}{250,249,246}
\definecolor{ink}{RGB}{28,28,30}
\definecolor{ink60}{RGB}{110,110,115}
\definecolor{ink20}{RGB}{210,208,202}
\definecolor{accent}{RGB}{0,102,51}
\definecolor{pos}{RGB}{47,109,62}
\definecolor{neg}{RGB}{158,52,52}
\definecolor{neu}{RGB}{42,84,130}
% Apply to Beamer canvas
\setbeamercolor{background canvas}{bg=paper}
\setbeamercolor{normal text}{fg=ink, bg=paper}
\setbeamercolor{title}{fg=ink}
\setbeamercolor{frametitle}{fg=ink}
```

- [ ] **Step 3: Write font stub**

Create `tests/luhmann-font-smoke.sty`:
```latex
\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{luhmann-font-smoke}[2026/06/14 v3.0 smoke font stub]
% Minimum: use Beamer defaults; no extra font packages
\setbeamerfont{title}{size=\Large, series=\bfseries}
\setbeamerfont{frametitle}{size=\large, series=\bfseries}
```

- [ ] **Step 4: Write inner stub**

Create `tests/luhmann-inner-smoke.sty`:
```latex
\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{luhmann-inner-smoke}[2026/06/14 v3.0 smoke inner stub]
\setbeamertemplate{itemize item}{\textbullet}
\setbeamertemplate{frametitle}{\vskip2mm\insertframetitle\vskip2mm}
```

- [ ] **Step 5: Write outer stub**

Create `tests/luhmann-outer-smoke.sty`:
```latex
\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{luhmann-outer-smoke}[2026/06/14 v3.0 smoke outer stub]
% Title page: just print title + author centered
\setbeamertemplate{title page}{%
  \vfill\centering
  {\Large\inserttitle\par}\vskip1em
  {\insertauthor\par}
  \vfill
}
% Section divider hook (called by base's \AtBeginSection)
\def\luhmann@sectiondivider{%
  \begin{frame}[plain,noframenumbering]\vfill\centering\Huge\insertsection\vfill\end{frame}
}
% Last slide hook (called by base's \lastslide)
\def\luhmann@lastslide@template{%
  \begin{frame}[plain,noframenumbering]\vfill\centering The End\vfill\end{frame}
}
% No footer for smoke
\setbeamertemplate{footline}{}
```

- [ ] **Step 6: Write smoke test driver**

Create `tests/smoke.tex`:
```latex
\documentclass[aspectratio=169]{beamer}
% Load smoke theme via dispatcher (resolves luhmann-{color,font,inner,outer}-smoke.sty)
\usepackage[smoke]{luhmann}

\title{smoke test}
\author{Test}
\date{}

\begin{document}

\frame{\titlepage}

\section{Test section}

\begin{frame}{frame title test}
  \begin{itemize}
  \item ordinary item
  \item \al{accent works}
  \item \alr{red alert works}
  \item \alg{green alert works}
  \item \alb{blue alert works}
  \end{itemize}
\end{frame}

\lastslide
\end{document}
```

- [ ] **Step 7: Commit stubs**

```bash
cd ~/Repositories/luhmann.sty && \
  git add tests/ && \
  git commit -m "test: smoke-test stubs for v3 dispatcher"
```

---

### Task 3: Write the dispatcher `luhmann.sty`

**Files:**
- Create: `luhmann.sty.new` (write to .new first; rename in Task 5 after base exists)

- [ ] **Step 1: Write dispatcher to a `.new` file (don't overwrite v2.0 yet)**

Create `luhmann.sty.new`:
```latex
% luhmann.sty — v3.0 multi-theme dispatcher
% Loads luhmann-base.sty + four per-theme slots:
%   luhmann-color-<theme>.sty   palette
%   luhmann-font-<theme>.sty    fonts + sizes
%   luhmann-inner-<theme>.sty   frametitle, itemize, blocks
%   luhmann-outer-<theme>.sty   title page, section divider, footer, lastslide
%
% Usage:
%   \usepackage[voss,dark]{luhmann}
%   \usepackage[kim]{luhmann}                 (light is default)
%   \usepackage{luhmann}                      (classic is default theme)
%   \usepackage[mytheme]{luhmann}             (custom theme via convention)
%
% Engine: pdflatex (some themes also work under xelatex/lualatex with font swaps)

\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{luhmann}[2026/06/14 v3.0 Julian's multi-theme Beamer system]

% ---- Internal state ----------------------------------------------------

\def\luhmann@theme{classic}        % default theme
\def\luhmann@mode{light}            % default mode

\newif\if@luhmann@footer            \@luhmann@footertrue
\newif\if@luhmann@progress          \@luhmann@progresstrue
\newif\if@luhmann@sectionslide      \@luhmann@sectionslidetrue
\newif\if@luhmann@chrome            \@luhmann@chromefalse
\newif\ifluhmann@dark               \luhmann@darkfalse

\newif\if@luhmann@modeset           \@luhmann@modesetfalse
\def\luhmann@modes@seen{}

% ---- Known theme options (positional) ----------------------------------

\DeclareOption{classic}   {\def\luhmann@theme{classic}}
\DeclareOption{voss}      {\def\luhmann@theme{voss}}
\DeclareOption{park}      {\def\luhmann@theme{park}}
\DeclareOption{kim}       {\def\luhmann@theme{kim}}
\DeclareOption{castellano}{\def\luhmann@theme{castellano}}
\DeclareOption{sato}      {\def\luhmann@theme{sato}}
\DeclareOption{studio}    {\def\luhmann@theme{studio}}

% ---- Mode options ------------------------------------------------------

\DeclareOption{light}{%
  \def\luhmann@mode{light}\luhmann@darkfalse
  \edef\luhmann@modes@seen{\luhmann@modes@seen,light}%
  \@luhmann@modesettrue
}
\DeclareOption{dark}{%
  \def\luhmann@mode{dark}\luhmann@darktrue
  \edef\luhmann@modes@seen{\luhmann@modes@seen,dark}%
  \@luhmann@modesettrue
}

% ---- Knob options ------------------------------------------------------

\DeclareOption{nofooter}      {\@luhmann@footerfalse}
\DeclareOption{noprogress}    {\@luhmann@progressfalse}
\DeclareOption{nosectionslide}{\@luhmann@sectionslidefalse}
\DeclareOption{chrome}        {\@luhmann@chrometrue}

% ---- Unknown option = custom theme name (convention-based) -------------

\DeclareOption*{\def\luhmann@theme{\CurrentOption}}

\ProcessOptions\relax

% ---- Mode-collision warning --------------------------------------------

% \luhmann@modes@seen accumulates a comma-separated list of every mode
% option seen during \ProcessOptions. If more than one shows up, warn.
\def\luhmann@check@conflict#1,#2,#3\@nil{%
  \def\luhmann@tmp{#2}%
  \ifx\luhmann@tmp\empty\else
    \PackageWarning{luhmann}{Conflicting modes in options — using `\luhmann@mode'}%
  \fi
}
\expandafter\luhmann@check@conflict\luhmann@modes@seen,,,\@nil

% ---- Cascade load ------------------------------------------------------

\RequirePackage{luhmann-base}
\RequirePackage{luhmann-color-\luhmann@theme}
\RequirePackage{luhmann-font-\luhmann@theme}
\RequirePackage{luhmann-inner-\luhmann@theme}
\RequirePackage{luhmann-outer-\luhmann@theme}

\endinput
```

- [ ] **Step 2: Sanity-check dispatcher syntax**

The dispatcher loads `luhmann-base.sty` which doesn't exist yet. Defer compile to Task 5.

- [ ] **Step 3: Commit the new dispatcher (still as `.new`)**

```bash
cd ~/Repositories/luhmann.sty && \
  git add luhmann.sty.new && \
  git commit -m "feat: v3.0 dispatcher (luhmann.sty.new)"
```

---

### Task 4: Write `luhmann-base.sty` shared infrastructure

**Files:**
- Create: `luhmann-base.sty`
- Reference: `variants/classic.sty` (the cleanest standalone — extract shared bits from it)

- [ ] **Step 1: Read variants/classic.sty for reference**

Use it as the structural template for what goes into base — anything theme-agnostic gets extracted.

- [ ] **Step 2: Write luhmann-base.sty**

Create `luhmann-base.sty`:
```latex
% luhmann-base.sty — v3.0 shared infrastructure
% Theme-agnostic: alert macros, legacy aliases, slidelink, lastslide shell,
% pictograms, list macros, \AtBeginSection dispatcher hook, color-slot
% guards, robust math/footer guards.
%
% Loaded by luhmann.sty after option processing; consumed by all four
% per-theme slot files (color/font/inner/outer).

\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{luhmann-base}[2026/06/14 v3.0 shared infrastructure]

% ---- Package loads (theme-agnostic) -----------------------------------

\RequirePackage[dvipsnames]{xcolor}
\RequirePackage{xparse}
\RequirePackage{xstring}              % for host-extraction in \slidelink
\RequirePackage{qrcode}
\RequirePackage[absolute,overlay]{textpos}
\RequirePackage{MnSymbol}
\RequirePackage[cal=euler,bb=fourier]{mathalpha}
\newcommand{\hmmax}{0}
\newcommand{\bmmax}{0}
\RequirePackage{bm}
\RequirePackage[italic,eulergreek,nolessnomore,noparenthesis,noplusnominus,noequal,nohbar]{mathastext}
\MTsetmathskips{y}{2mu}{0mu}
\MTsetmathskips{j}{2mu}{0mu}

\RequirePackage{microtype}
\RequirePackage[onehalfspacing]{setspace}
\RequirePackage{booktabs}
\RequirePackage{multirow}
\RequirePackage{caption}

% Disable ligatures globally (scoped re-enable possible)
\DisableLigatures[f]{encoding = *, family = * }

% ---- Beamer base ------------------------------------------------------

\usetheme{Boadilla}
\usecolortheme[]{seagull}        % overridden by luhmann-color-<theme>.sty
\setbeamercovered{transparent}
\setbeamertemplate{navigation symbols}{}

% ---- Legacy color aliases ---------------------------------------------

\definecolor{BielefeldGreen}{RGB}{0,102,51}   % constant, theme-agnostic

% Aliases that themes resolve via \colorlet after their palette loads.
% Themes MUST run: \colorlet{BlackGray}{ink}\colorlet{DarkGray}{ink60}\colorlet{LightGray}{ink20}
% in their luhmann-color-<theme>.sty.

% ---- \slidelink + host extraction -------------------------------------

\def\insertslidelink{}
\def\luhmann@hostvalue{}
\newcommand{\luhmann@compute@host}[1]{%
  \StrBehind{#1//}{//}[\luhmann@tmp]%
  \StrBefore{\luhmann@tmp/}{/}[\luhmann@hostvalue]%
}
\newcommand{\slidelink}[1]{%
  \def\insertslidelink{#1}%
  \luhmann@compute@host{#1}%
}

% ---- QR slot helper (consumed by outer templates) ---------------------

% Outer files can call \luhmann@qrslot to drop a QR + host caption.
% Empty if \slidelink was never called.
\newcommand{\luhmann@qrslot}{%
  \ifx\insertslidelink\empty\else
    \vbox{%
      \hbox{\qrcode[height=1.4cm]{\insertslidelink}}%
      \vskip1mm
      {\tiny\color{ink60}\luhmann@hostvalue}%
    }%
  \fi
}

% ---- Alert macros ------------------------------------------------------

% Color names resolved at render time from luhmann-color-<theme>.sty.
\NewDocumentCommand{\al}{o g}{%
  \IfNoValueTF{#1}{\textcolor{accent}{#2}}{\textcolor<#1>{accent}{#2}}%
}
\NewDocumentCommand{\alg}{o g}{%
  \IfNoValueTF{#1}{\textcolor{pos}{#2}}{\textcolor<#1>{pos}{#2}}%
}
\NewDocumentCommand{\alr}{o g}{%
  \IfNoValueTF{#1}{\textcolor{neg}{#2}}{\textcolor<#1>{neg}{#2}}%
}
\NewDocumentCommand{\alb}{o g}{%
  \IfNoValueTF{#1}{\textcolor{neu}{#2}}{\textcolor<#1>{neu}{#2}}%
}

% ---- \trackcaps (\MakeUppercase-safe wrapper for Beamer inserts) ------

% Routes a Beamer insert (\insertauthor, \insertinstitute, \insertsection, etc.)
% through \MakeUppercase without tripping the expl3 \__text_expand_space:w
% clash. Strategy: swap each insert for its \beamer@short* counterpart and
% gobble any \inst/\and/\thanks before \MakeUppercase fires.
% Usage: \trackcaps{\insertauthor}
\makeatletter
\newcommand{\trackcaps}[1]{%
  \begingroup
    \def\inst##1{}\def\and{ }\def\thanks##1{}%
    \let\insertauthor\beamer@shortauthor
    \let\insertinstitute\beamer@shortinstitute
    \let\inserttitle\beamer@shorttitle
    \MakeUppercase{#1}%
  \endgroup
}
\makeatother

% ---- \centergraphics (F7 — replaces v2.0's \renewcommand{\includegraphics}) -

\let\luhmann@origincludegraphics\includegraphics
\newcommand{\centergraphics}[2][]{\begin{center}\luhmann@origincludegraphics[#1]{#2}\end{center}}

% ---- \flat math-mode guard (F6) ---------------------------------------

\let\luhmann@origflat\flat
\renewcommand{\flat}{\ifmmode\luhmann@origflat\else\textrightarrow\,\fi}

% ---- Pictograms -------------------------------------------------------

\newcommand{\up}{\textuparrow\,}
\newcommand{\down}{\textdownarrow\,}
\newcommand{\then}{$\rightsquigarrow\,$}
\newcommand{\so}{{$\Rightarrow\,$}}

% ---- List macros ------------------------------------------------------

\newenvironment{wideitemize}{\itemize\addtolength{\itemsep}{0.5em}}{\enditemize}
\newenvironment{wideenumerate}{\enumerate\addtolength{\itemsep}{0.5em}}{\endenumerate}
\newcommand{\dash}{\setlength\itemindent{15pt}\item[\color{accent}$\rightarrow$]\setlength\itemindent{0pt}}
\newcommand{\subitem}{%
  \setlength{\itemsep}{0pt}%
  \setlength{\parsep}{0pt}%
  \setlength{\topsep}{0pt}%
  \setlength\itemindent{15pt}%
  \item
  \setlength\itemindent{0pt}%
}

% ---- \heading{...} shell (theme overrides) ----------------------------

\providecommand{\heading}[1]{{\Huge\bfseries #1}}

% ---- \textsb (semibold) shell — themes redefine per font choice -------

\providecommand{\textsb}[1]{\textbf{#1}}

% ---- Section divider dispatcher hook (F9) -----------------------------

% Outer file defines \luhmann@sectiondivider; if it doesn't, use a fallback.
\providecommand{\luhmann@sectiondivider}{%
  {\setbeamertemplate{footline}{}%
   \begin{frame}[plain,noframenumbering]
     \vfill\centering{\Huge\insertsection}\vfill
   \end{frame}}%
}

\AtBeginDocument{%
  \if@luhmann@sectionslide
    \AtBeginSection[]{\luhmann@sectiondivider}%
  \fi
}

% ---- \lastslide dispatcher hook ---------------------------------------

\providecommand{\luhmann@lastslide@template}{%
  {\setbeamertemplate{footline}{}%
   \begin{frame}[plain,noframenumbering]
     \vfill\centering\inserttitle\par\vskip1em\insertauthor\vfill
   \end{frame}}%
}
\newcommand{\lastslide}{\luhmann@lastslide@template}

% ---- Color-slot guard (custom-theme safety) ---------------------------

\AtBeginDocument{%
  \@for\luhmann@col:={paper,ink,ink60,ink20,accent,pos,neg,neu}\do{%
    \@ifundefined{\string\color@\luhmann@col}{%
      \PackageError{luhmann}%
        {Color `\luhmann@col' not defined by theme `\luhmann@theme'}%
        {Every theme's luhmann-color-<theme>.sty must define paper, ink, ink60, ink20, accent, pos, neg, neu. See README §custom-themes.}%
    }{}%
  }%
}

\endinput
```

- [ ] **Step 3: Commit base**

```bash
cd ~/Repositories/luhmann.sty && \
  git add luhmann-base.sty && \
  git commit -m "feat: luhmann-base.sty shared infrastructure"
```

---

### Task 5: Activate the dispatcher + smoke compile

**Files:**
- Modify: `luhmann.sty` (overwrite v2.0 with `luhmann.sty.new`)
- Delete: `luhmann.sty.new`
- Modify: `tests/` (TEXINPUTS resolution)

- [ ] **Step 1: Move the new dispatcher into place**

```bash
cd ~/Repositories/luhmann.sty && \
  mv luhmann.sty.new luhmann.sty
```

This overwrites the v2.0 monolith. `git status` will show one modification (the deleted `.new`, replaced `luhmann.sty`).

- [ ] **Step 2: Compile the smoke test**

The smoke test's `tests/luhmann-{color,font,inner,outer}-smoke.sty` aren't on the default TeX path — they live in `tests/`. The dispatcher tries to load them via `\RequirePackage{luhmann-color-smoke}` which expects them on `TEXINPUTS`.

Two ways to resolve:
1. Set `TEXINPUTS` for this compile only.
2. Run from `tests/` with `\input{../luhmann-base.sty}` — but that breaks the dispatcher.

Use #1:
```bash
cd ~/Repositories/luhmann.sty && \
  TEXINPUTS=".:./tests:" latexmk -pdf -interaction=nonstopmode tests/smoke.tex
```

Expected: `Output written on tests/smoke.pdf (3 pages, ...)`. No `! LaTeX Error` lines in `tests/smoke.log`.

- [ ] **Step 3: Verify page count + alert colors render**

Run:
```bash
cd ~/Repositories/luhmann.sty && \
  pdfinfo tests/smoke.pdf | grep "Pages:" && \
  pdftoppm -r 100 -png tests/smoke.pdf tests/smoke-page && \
  ls tests/smoke-page-*.png
```

Expected: `Pages: 3` and three PNG files. Visually inspect `tests/smoke-page-2.png` (frame title test): bullets should render, `accent works` should be green, `red alert works` red, `green alert works` forest, `blue alert works` slate.

- [ ] **Step 4: Verify error guard on missing color**

Test that the AtBeginDocument color-slot guard works. Modify `tests/luhmann-color-smoke.sty` temporarily — comment out `\definecolor{accent}{...}`. Recompile:

```bash
cd ~/Repositories/luhmann.sty && \
  sed -i.bak 's/^\\definecolor{accent}/% \\definecolor{accent}/' tests/luhmann-color-smoke.sty && \
  TEXINPUTS=".:./tests:" latexmk -pdf -interaction=nonstopmode tests/smoke.tex 2>&1 | grep "Color `accent'"
```

Expected output line: `Package luhmann Error: Color `accent' not defined by theme `smoke'.`

Restore the file:
```bash
mv tests/luhmann-color-smoke.sty.bak tests/luhmann-color-smoke.sty
```

- [ ] **Step 5: Commit Phase A**

Clean up temp files:
```bash
cd ~/Repositories/luhmann.sty && \
  rm -f tests/smoke-page-*.png tests/smoke.pdf tests/smoke.aux tests/smoke.log tests/smoke.nav tests/smoke.out tests/smoke.snm tests/smoke.toc tests/smoke.fls tests/smoke.fdb_latexmk
```

Then commit:
```bash
cd ~/Repositories/luhmann.sty && \
  git add luhmann.sty && \
  git commit -m "feat: activate v3.0 dispatcher; smoke test passes"
```

**Gate:** Phase A complete. Phase B can begin. If any of Steps 2–4 failed, fix luhmann-base.sty before continuing.

---

## Phase B: Per-theme migration (7 parallel subagents)

7 independent migrations. Each agent gets one theme and produces 4 slot files. Each can be dispatched as a fresh subagent — they share no state, only read the same reference files.

### Common Phase B brief (every theme task includes this preamble)

Every Phase B task uses the same brief. Substituting `<theme>` and the source variant path:

> **Migrate `variants/<theme>.sty` (standalone) into 4 slot files:**
> - `luhmann-color-<theme>.sty` (palette, ~30-50 lines)
> - `luhmann-font-<theme>.sty` (fonts + size table, ~50-80 lines)
> - `luhmann-inner-<theme>.sty` (frametitle + itemize + blocks, ~70-120 lines)
> - `luhmann-outer-<theme>.sty` (title page + section divider + footer + lastslide, ~100-150 lines)
>
> All four files go at the top of `~/Repositories/luhmann.sty/`.
>
> **Read first:**
> - `~/Repositories/luhmann.sty/docs/superpowers/specs/2026-06-14-luhmann-v3-architecture-design.md` (full design)
> - `~/Repositories/luhmann.sty/luhmann-base.sty` (what's already shared — DON'T duplicate)
> - `~/Repositories/luhmann.sty/variants/<theme>.sty` (the source to split)
> - `~/Repositories/luhmann.sty/variants/example-<theme>.pdf` (parity baseline)
>
> **Mode handling:** the dispatcher provides `\ifluhmann@dark` (true when `[dark]` was passed). Branch your `luhmann-color-<theme>.sty` on it for the dark palette. If your theme was previously dark-default (voss), your light palette goes in the `\else` branch.
>
> **Hooks to honor:**
> - Section divider — define `\def\luhmann@sectiondivider{...}` in your outer file. base.sty's `\AtBeginSection[]` calls it.
> - Last slide — define `\def\luhmann@lastslide@template{...}` in your outer file. base.sty's `\lastslide` calls it.
> - QR slot — define a theme-local `\luhmann@qrslot` override if your title page wants different styling than the base default. Otherwise base.sty's default (QR + host caption) is used.
>
> **Things ALREADY in base.sty — do NOT redefine:**
> - `\al/\alg/\alr/\alb` (already provided; just ensure your color file defines the color names they reference)
> - `\trackcaps`, `\slidelink`, `\centergraphics`, `\flat`, pictograms, list macros (`\wideitemize`, `\dash`, `\subitem`)
> - `\heading{...}` (you may override in your inner file if needed)
> - `\textsb{...}` (override in your font file if your fonts have a semibold series)
> - Legacy color aliases — `BielefeldGreen` constant is defined. Your color file should `\colorlet{BlackGray}{ink}\colorlet{DarkGray}{ink60}\colorlet{LightGray}{ink20}` for back-compat.
>
> **Example wrappers:** create `example-<theme>.tex` and `example-<theme>-dark.tex` at the top of the repo:
> ```latex
> \documentclass[aspectratio=169]{beamer}
> \usepackage[<theme>]{luhmann}        % or [<theme>,dark]
> \input{example-body}
> ```
>
> **Parity test:** your migration is "done" when:
> 1. `latexmk -pdf -interaction=nonstopmode example-<theme>.tex` succeeds, producing `example-<theme>.pdf` (11 pages, no errors)
> 2. `latexmk -pdf -interaction=nonstopmode example-<theme>-dark.tex` succeeds, producing `example-<theme>-dark.pdf` (11 pages, no errors)
> 3. Per-page pixel diff vs `variants/example-<theme>.pdf`:
>    ```bash
>    pdftoppm -r 100 -png example-<theme>.pdf /tmp/new-<theme>
>    pdftoppm -r 100 -png variants/example-<theme>.pdf /tmp/old-<theme>
>    for i in 01 02 03 04 05 06 07 08 09 10 11; do
>      magick compare -metric AE -fuzz 5% /tmp/old-<theme>-$i.png /tmp/new-<theme>-$i.png /tmp/diff-<theme>-$i.png 2>&1 | head -1
>    done
>    ```
>    Each page's AE count must be ≤ 3% of total pixels (page is ~838×472 ≈ 395k px at 100 dpi → ≤12k AE pixels allowed).
> 4. Visual sanity check: read each diff PNG; areas of difference should be confined to expected refactor side effects (font-shape substitution, micro-spacing). No structural layout differences.
>
> **Budget:** 3 iterations. If the parity test still fails after 3 tries, return the AE counts per page + a brief description of what diverged + the four file paths so the operator can decide.
>
> **DO NOT:**
> - Modify `luhmann-base.sty`
> - Modify `luhmann.sty`
> - Modify any other theme's files
> - Modify `example-body.tex`
> - Touch `variants/`
> - Add packages to base — if your theme needs `inter` or `ebgaramond`, load it in your font file.

---

### Task 6: Migrate **classic**

Apply the common Phase B brief with `<theme>` = `classic`.

**Source:** `variants/classic.sty` (510 lines, after round-3 title fixes)

**Theme identity to preserve:**
- Source Sans Pro body + Source Code Pro mono + Euler math
- BielefeldGreen accent
- Lowercased small-caps title/subtitle/frame title/section title (via `\MakeLowercase`)
- QR title page with host-only caption
- v1 evolution — closest to original luhmann

**Notable details from variants/classic.sty:**
- Title slide: textblock-based 3-row grid (institute eyebrow → title+rule+subtitle → author/date + QR)
- Section divider: Roman numeral eyebrow in accent + 36pt scshape bold lowercased title + 4cm accent rule
- Footer: hairline `ink20` + 1.5pt accent progress fill + section/page row
- Last slide: centered wordmark — title in `ink60\scshape` + 8mm accent rule + author·date + QR

- [ ] **Step 1: Read variant + run parity baseline**

```bash
cd ~/Repositories/luhmann.sty && \
  pdfinfo variants/example-classic.pdf | grep Pages:
```

Expected: `Pages: 11`. Note for diff later.

- [ ] **Step 2: Write the four slot files**

Apply the Phase B brief. Slot ownership:
- `luhmann-color-classic.sty`: palette light + dark (see `variants/classic.sty` color section)
- `luhmann-font-classic.sty`: `\usepackage{sourcesanspro}`, `\usepackage{sourcecodepro}`, all `\setbeamerfont{...}` calls for title/subtitle/frametitle/itemize/footline/etc. + `\textsb` semibold mapping
- `luhmann-inner-classic.sty`: frametitle template (lowercased small-caps + hairline rule), itemize bullets (accent en-dash), blocks
- `luhmann-outer-classic.sty`: title page template (3-row grid, host-only QR), `\luhmann@sectiondivider` (Roman numeral + section title + rule), footline (with `\ifnum\inserttotalframenumber>0` guard), `\luhmann@lastslide@template` (wordmark)

- [ ] **Step 3: Write example wrappers**

Create `example-classic.tex`:
```latex
\documentclass[aspectratio=169]{beamer}
\usepackage[classic]{luhmann}
\input{example-body}
```

Create `example-classic-dark.tex`:
```latex
\documentclass[aspectratio=169]{beamer}
\usepackage[classic,dark]{luhmann}
\input{example-body}
```

- [ ] **Step 4: Compile + parity**

```bash
cd ~/Repositories/luhmann.sty && \
  latexmk -pdf -interaction=nonstopmode example-classic.tex && \
  latexmk -pdf -interaction=nonstopmode example-classic-dark.tex && \
  pdfinfo example-classic.pdf | grep Pages: && \
  pdfinfo example-classic-dark.pdf | grep Pages:
```

Expected: both `Pages: 11`, no errors.

Then run per-page diff (see Phase B brief). Iterate up to 3 times.

- [ ] **Step 5: Commit**

```bash
cd ~/Repositories/luhmann.sty && \
  git add luhmann-color-classic.sty luhmann-font-classic.sty luhmann-inner-classic.sty luhmann-outer-classic.sty \
          example-classic.tex example-classic-dark.tex \
          example-classic.pdf example-classic-dark.pdf && \
  git commit -m "feat: migrate classic to slot split"
```

---

### Task 7: Migrate **voss**

Apply the common Phase B brief with `<theme>` = `voss`.

**Source:** `variants/voss.sty` (479 lines)

**Theme identity to preserve:**
- Inter body + Inconsolata mono + Euler math
- Cobalt accent (`#5E94FF` dark / `#2454D4` light)
- Left-rail accent block (replaces frame-title hairline)
- Mono Inconsolata author/date on title slide
- Dark mode is voss's design intent — but per the dispatcher's universal default-light decision, users invoke `[voss,dark]` explicitly. `[voss]` alone gives voss-light.

**Specific notes:**
- The `\voss@compute@host` from round-3 fixes is now provided by base.sty — remove from your color/inner/outer files.
- Left-rail bar is rendered in the inner file's frametitle template (`\rule{2pt}{6mm}` in accent).
- Footer is mono Inconsolata (font file sets `\setbeamerfont{footline}{family=...}`).

- [ ] **Step 1: Read + baseline**

```bash
cd ~/Repositories/luhmann.sty && \
  pdfinfo variants/example-voss.pdf | grep Pages:
```

- [ ] **Step 2: Write four slot files** (per Phase B brief).

- [ ] **Step 3: Example wrappers**

`example-voss.tex`:
```latex
\documentclass[aspectratio=169]{beamer}
\usepackage[voss]{luhmann}
\input{example-body}
```

`example-voss-dark.tex`:
```latex
\documentclass[aspectratio=169]{beamer}
\usepackage[voss,dark]{luhmann}
\input{example-body}
```

(Note: the v3-rc variant used `example-voss-light.tex` because voss was dark-default. In v3.0 the convention flips — `example-voss.tex` is light, `example-voss-dark.tex` is the dark intent. Parity test compares the new dark variant against `variants/example-voss.pdf`, which was the old dark default.)

- [ ] **Step 4: Compile + parity**

```bash
cd ~/Repositories/luhmann.sty && \
  latexmk -pdf -interaction=nonstopmode example-voss.tex && \
  latexmk -pdf -interaction=nonstopmode example-voss-dark.tex && \
  pdfinfo example-voss-dark.pdf | grep Pages:
```

Parity compare `example-voss-dark.pdf` against `variants/example-voss.pdf` (the old dark-default baseline).

- [ ] **Step 5: Commit**

```bash
cd ~/Repositories/luhmann.sty && \
  git add luhmann-color-voss.sty luhmann-font-voss.sty luhmann-inner-voss.sty luhmann-outer-voss.sty \
          example-voss.tex example-voss-dark.tex \
          example-voss.pdf example-voss-dark.pdf && \
  git commit -m "feat: migrate voss to slot split"
```

---

### Task 8: Migrate **park**

Apply the common Phase B brief with `<theme>` = `park`.

**Source:** `variants/park.sty` (412 lines — cleanest variant)

**Theme identity to preserve:**
- EB Garamond body (`\usepackage{ebgaramond}`) + Inconsolata mono + Euler math
- Terra cotta accent (`#B25638`)
- Italic Garamond title slide + section divider title (no scshape, no bold)
- Tinted-paper blocks (`paper2` color, not tinted-ink)
- Roman numeral section eyebrow
- 8mm flush-left accent rule (NOT full-width)
- `\flatarrow` rename pattern (NOT `\ifmmode` guard — mathastext collision; the round-2 fix)

**Specific notes:**
- `\textsb` maps to EB Garamond semibold (`\fontseries{sb}\selectfont` resolves via `\usepackage{ebgaramond}`).
- Park's `\flat` collision: base.sty does the `\ifmmode` guard, but park needs to expose `\flatarrow` as the text arrow (since mathastext re-checks `\flat`). In your `luhmann-font-park.sty`, after font loads, redefine: `\renewcommand{\flat}{\luhmann@origflat}\newcommand{\flatarrow}{\textrightarrow\,}`.
- The Roman numeral eyebrow on section divider is bumped to `\fontsize{16pt}{18pt}\scshape\bfseries` (round-2 fix).

- [ ] **Step 1-5: same shape as Task 6 / 7**

`example-park.tex`:
```latex
\documentclass[aspectratio=169]{beamer}
\usepackage[park]{luhmann}
\input{example-body}
```

`example-park-dark.tex`:
```latex
\documentclass[aspectratio=169]{beamer}
\usepackage[park,dark]{luhmann}
\input{example-body}
```

Compile, parity test, commit. Commit message: `feat: migrate park to slot split`.

---

### Task 9: Migrate **kim**

Apply the common Phase B brief with `<theme>` = `kim`.

**Source:** `variants/kim.sty` (499 lines)

**Theme identity to preserve:**
- Source Sans Pro body + Source Code Pro mono + Euler math (same as classic)
- Quiet Indigo accent (`#2D3773`)
- Sentence case throughout (NOT lowercased)
- scshape demoted to metadata voice only (eyebrows, page numbers, last-slide signature)
- Widened gray ladder: `ink70`/`ink40`/`ink15` (rename from `ink60`/`ink20`)
- 4-step ladder: `ink`/`ink70`/`ink40`/`ink15` — but `ink60` and `ink20` must also be defined for the AtBeginDocument color guard

**Critical mapping note:** the color-slot guard checks for `paper`/`ink`/`ink60`/`ink20`/`accent`/`pos`/`neg`/`neu`. Kim's wider ladder uses `ink70`/`ink40`/`ink15` instead. Your `luhmann-color-kim.sty` MUST also `\colorlet{ink60}{ink70}` and `\colorlet{ink20}{ink15}` so the guard passes AND legacy aliases (`DarkGray`/`LightGray`) work.

**Specific notes:**
- Footer hairline 0.3pt `ink15`; progress fill 2pt accent inset 8mm both sides.
- Frame title: 14pt bold sentence case, no scshape, no rule, 12pt air below.
- `\appendix` swatch loss bug fix from round 2: track `\@kim@insection` boolean.

- [ ] **Step 1-5:** apply per Phase B brief. Commit: `feat: migrate kim to slot split`.

---

### Task 10: Migrate **castellano**

Apply the common Phase B brief with `<theme>` = `castellano`.

**Source:** `variants/castellano.sty` (498 lines)

**Theme identity to preserve:**
- IBM Plex Sans body + IBM Plex Mono mono + Euler math
- Dust blue / iron accent (`#4A6076`)
- Generous whitespace, no footer chrome by default (page number only)
- `[chrome]` option restores section + progress footer
- Sentence case throughout
- 14mm L/R margins (wider than other themes)
- Title slide: textblock-based 3-row grid (eyebrow @ 12mm, title @ 24mm top-anchored, subtitle @ 65mm bottom-anchored, author + QR @ 78mm)

**Specific notes:**
- `\textsb` maps to Plex Sans medium/semibold weight: `\fontseries{sb}\selectfont` resolves via `\usepackage[semibold]{plex-sans}`.
- Title slide is the most overhead-grid-driven of all themes. Use textpos with bottom-right `[1,1]` anchor for QR to avoid clipping.
- The `[chrome]` flag must be honored by the outer file's footline template — check `\if@luhmann@chrome`.

- [ ] **Step 1-5:** apply. Commit: `feat: migrate castellano to slot split`.

---

### Task 11: Migrate **sato**

Apply the common Phase B brief with `<theme>` = `sato`.

**Source:** `variants/sato.sty` (663 lines — largest variant)

**Theme identity to preserve:**
- Inter body + EB Garamond italic display (title/section/last only) + Inconsolata mono + Euler math
- Cobalt accent (`#1E3FB0` light / `#6C8EF8` dark)
- Terracotta `accent2` (`#D65C36`) — used ONCE per deck, on last slide rule
- Faint graph paper substrate on title + section dividers (`paper2` grid)
- Cobalt block top-left on title + frame titles
- 180pt cobalt section numeral bleeding off bottom-left of section dividers (DELIBERATE)
- Framed QR (1pt cobalt frame)
- Dot-strip progress (NOT bar)
- `\trackcaps` was pioneered here — already moved to base.sty

**Specific notes:**
- `\sato@compute@host` from round-3 — now `\luhmann@compute@host` lives in base; remove the sato-local version.
- Sato's `\luhmann@qrslot` override: framed QR (cobalt 1pt rule around it). Outer file must redefine.
- Dot-strip footer: uses `\count` registers + `\numexpr` math for performance (the round-2 fix). Outer file owns this.
- Section divider title bumped to 44pt (round-2 fix).
- 180pt numeral uses `\fontfamily{zi4}\fontseries{b}` (Inconsolata bold) — must be available.

- [ ] **Step 1-5:** apply. Commit: `feat: migrate sato to slot split`.

---

### Task 12: Migrate **studio**

Apply the common Phase B brief with `<theme>` = `studio`.

**Source:** `variants/studio.sty` (531 lines)

**Theme identity to preserve:**
- Binary palette: off-white `#F5F2EC` ↔ near-black `#1C1C1C`
- OpenSans ExtraBold display (Barlow substitute) + IBM Plex Mono metadata
- Type-as-graphic-mass uppercase display
- Alternating-surface section dividers (light → dark or dark → light, flip)
- Mono three-column footer lockup (institute · date | subtitle | author with hairline above)
- `[dark]` flips defaults (the former `darkstudio.sty` interpretation)

**Specific notes:**
- The mono three-column footer is studio's signature — outer file owns this composition.
- `\studio@compute@host` from round-3 — now provided by base. Remove.
- `\trackcaps` is critical for studio (had the 13 `\__text_expand_space:w` bugs in round 1). Base provides it; outer file calls it on every `\insertauthor`/`\insertsection`/`\insertinstitute` reference.
- Section divider flips background canvas via `\setbeamercolor{background canvas}{bg=ink}` inside the `\luhmann@sectiondivider` template (then text color flips to `paper`).

- [ ] **Step 1-5:** apply. Commit: `feat: migrate studio to slot split`.

---

## Phase C: Integration + cleanup

Sequential — one operator session. All Phase B tasks must be complete first.

### Task 13: Build automation (Makefile)

**Files:**
- Modify: `Makefile` (create if absent)
- Modify: `latexmkrc`

- [ ] **Step 1: Create / overwrite Makefile**

```make
# luhmann.sty Makefile
# Build all examples, generate galleries, run tests, prepare release.

themes := classic voss park kim castellano sato studio

.PHONY: all examples galleries tests release clean

all: examples galleries

# ---- Examples ---------------------------------------------------------

examples: $(foreach t,$(themes),example-$(t).pdf example-$(t)-dark.pdf)

example-%.pdf: example-%.tex example-body.tex luhmann.sty luhmann-base.sty \
               luhmann-color-%.sty luhmann-font-%.sty luhmann-inner-%.sty luhmann-outer-%.sty
	latexmk -pdf -interaction=nonstopmode $<

# ---- Galleries --------------------------------------------------------

galleries: $(foreach t,$(themes),docs/gallery-$(t).png docs/gallery-modes-$(t).png) \
           docs/compare-titles.png docs/compare-sections.png \
           docs/compare-content.png docs/compare-lastslides.png

docs/gallery-%.png: example-%.pdf
	@mkdir -p docs/.tmp
	pdftoppm -r 100 -png $< docs/.tmp/$*
	magick montage docs/.tmp/$*-01.png docs/.tmp/$*-03.png docs/.tmp/$*-04.png \
	  docs/.tmp/$*-05.png docs/.tmp/$*-06.png docs/.tmp/$*-07.png \
	  docs/.tmp/$*-09.png docs/.tmp/$*-11.png \
	  -tile 4x2 -geometry 720x405+10+10 -background "#202024" $@

docs/gallery-modes-%.png: example-%.pdf example-%-dark.pdf
	@mkdir -p docs/.tmp
	pdftoppm -r 100 -png example-$*.pdf docs/.tmp/$*-light
	pdftoppm -r 100 -png example-$*-dark.pdf docs/.tmp/$*-dark
	magick montage docs/.tmp/$*-light-01.png docs/.tmp/$*-dark-01.png \
	  -tile 2x1 -geometry 800x450+10+10 -background "#202024" $@

docs/compare-titles.png: $(foreach t,$(themes),example-$(t).pdf)
	@mkdir -p docs/.tmp
	$(foreach t,$(themes),pdftoppm -r 150 -png -f 1 -l 1 example-$(t).pdf docs/.tmp/$(t)-title;)
	magick montage $(foreach t,$(themes),docs/.tmp/$(t)-title-1.png) \
	  -tile 4x2 -geometry 800x450+10+10 -background "#1a1a1c" $@

docs/compare-sections.png: $(foreach t,$(themes),example-$(t).pdf)
	@mkdir -p docs/.tmp
	$(foreach t,$(themes),pdftoppm -r 150 -png -f 3 -l 3 example-$(t).pdf docs/.tmp/$(t)-section;)
	magick montage $(foreach t,$(themes),docs/.tmp/$(t)-section-3.png) \
	  -tile 4x2 -geometry 800x450+10+10 -background "#1a1a1c" $@

docs/compare-content.png: $(foreach t,$(themes),example-$(t).pdf)
	@mkdir -p docs/.tmp
	$(foreach t,$(themes),pdftoppm -r 150 -png -f 4 -l 4 example-$(t).pdf docs/.tmp/$(t)-content;)
	magick montage $(foreach t,$(themes),docs/.tmp/$(t)-content-4.png) \
	  -tile 4x2 -geometry 800x450+10+10 -background "#1a1a1c" $@

docs/compare-lastslides.png: $(foreach t,$(themes),example-$(t).pdf)
	@mkdir -p docs/.tmp
	$(foreach t,$(themes),pdftoppm -r 150 -png -f 11 -l 11 example-$(t).pdf docs/.tmp/$(t)-last;)
	magick montage $(foreach t,$(themes),docs/.tmp/$(t)-last-11.png) \
	  -tile 4x2 -geometry 800x450+10+10 -background "#1a1a1c" $@

# ---- Tests ------------------------------------------------------------

tests: tests/smoke.pdf
tests/smoke.pdf: tests/smoke.tex tests/luhmann-color-smoke.sty tests/luhmann-font-smoke.sty \
                 tests/luhmann-inner-smoke.sty tests/luhmann-outer-smoke.sty \
                 luhmann.sty luhmann-base.sty
	TEXINPUTS=".:./tests:" latexmk -pdf -interaction=nonstopmode tests/smoke.tex

# ---- Release ----------------------------------------------------------

release: all
	mkdir -p luhmann
	cp luhmann.sty luhmann-base.sty \
	   luhmann-color-*.sty luhmann-font-*.sty luhmann-inner-*.sty luhmann-outer-*.sty \
	   example-*.tex example-body.tex example-*.pdf \
	   README.md CHANGELOG.md latexmkrc \
	   luhmann/
	cp -r docs luhmann/docs
	zip -r luhmann.zip luhmann
	rm -rf luhmann

# ---- Clean ------------------------------------------------------------

clean:
	latexmk -C
	rm -rf docs/.tmp luhmann luhmann.zip
	rm -f tests/smoke.{aux,fls,fdb_latexmk,log,nav,out,snm,toc,pdf}
```

- [ ] **Step 2: Update latexmkrc**

Overwrite `latexmkrc`:
```perl
$pdf_mode = 1;
$clean_ext = 'synctex.gz nav snm';
@default_files = ('example-classic.tex', 'example-voss.tex', 'example-park.tex',
                  'example-kim.tex', 'example-castellano.tex', 'example-sato.tex',
                  'example-studio.tex');
```

- [ ] **Step 3: Run `make examples` to verify all 14 PDFs build**

```bash
cd ~/Repositories/luhmann.sty && \
  make clean && \
  make examples 2>&1 | tail -20
```

Expected: 14 PDFs produced (7 themes × 2 modes). Each `Output written on example-<theme>{,-dark}.pdf (11 pages, ...)`.

- [ ] **Step 4: Run `make galleries` to verify all PNGs build**

```bash
cd ~/Repositories/luhmann.sty && \
  make galleries 2>&1 | tail -10 && \
  ls docs/gallery-*.png docs/compare-*.png
```

Expected: 7 `gallery-*.png` + 7 `gallery-modes-*.png` + 4 `compare-*.png` = 18 PNGs.

- [ ] **Step 5: Commit**

```bash
cd ~/Repositories/luhmann.sty && \
  git add Makefile latexmkrc docs/gallery-*.png docs/gallery-modes-*.png docs/compare-*.png && \
  git commit -m "build: Makefile + galleries for v3.0"
```

---

### Task 14: Update README

**Files:**
- Modify: `README.md`

- [ ] **Step 1: Overwrite README with the v3.0 structure**

Use the existing `~/Repositories/luhmann.sty/README.md` v2.0 content as a starting template. Replace per spec §README structure:

1. **Header** — keep badges; replace hero image. Replace `![Light-mode gallery](gallery-light.png)` (now deleted) with `![Theme catalog](docs/compare-titles.png)`.
2. **Quick start section** — replace v2.0 snippet with:
   ````markdown
   ```latex
   \documentclass[aspectratio=169]{beamer}
   \usepackage[voss,dark]{luhmann}   % theme + optional mode
   \title{your title}
   \author{your name}
   \date{\today}
   \slidelink{https://example.com/slides}
   \begin{document}
   \frame{\titlepage}
   \section{Your section}
   \begin{frame}{your first frame}
     ...
   \end{frame}
   \lastslide
   \end{document}
   ```
   ````
3. **Theme catalog** — replace the v2.0 "What's in the box" with a per-theme catalog. Each theme gets a heading, a one-paragraph description, and an embedded gallery image. Use the existing `variants/README.md` (Section "The seven") as the source — adapt to v3.0 API.
4. **Mode toggle demo** — new section: embed `docs/gallery-modes-classic.png` showing light + dark.
5. **Comparison grids** — embed `docs/compare-sections.png`, `docs/compare-content.png`, `docs/compare-lastslides.png`.
6. **Options table** — list `dark`/`light`/`nofooter`/`noprogress`/`nosectionslide`/`chrome` with effects.
7. **Custom themes** — new section explaining convention-based extensibility (4-tuple, inheritance pattern).
8. **Macro reference** — unchanged from v2.0 (just verify `\trackcaps` is added).
9. **Requirements** — list font packages needed: `sourcesanspro`, `sourcecodepro`, `inter`, `ebgaramond`, `inconsolata`, `plex-sans`, `plex-mono`, `opensans`.
10. **Releases + citation + license** — unchanged.

Critical: remove the v3-rc "Experimental variants" section (it described `\usepackage{voss}` standalone API, now obsolete).

- [ ] **Step 2: Verify README renders correctly**

Open in any markdown previewer — all image references resolve (`docs/compare-titles.png`, etc.), all links work.

- [ ] **Step 3: Delete stale top-level gallery PNGs + SVGs**

```bash
cd ~/Repositories/luhmann.sty && \
  rm -f gallery-light.png gallery-dark.png example.svg example-dark.svg && \
  git rm --cached gallery-light.png gallery-dark.png example.svg example-dark.svg 2>/dev/null || true
```

- [ ] **Step 4: Commit README rewrite**

```bash
cd ~/Repositories/luhmann.sty && \
  git add README.md && \
  git commit -m "docs: rewrite README for v3.0 multi-theme system"
```

---

### Task 15: Update CHANGELOG + bump versions

**Files:**
- Modify: `CHANGELOG.md`
- Modify: `luhmann.sty` (version string at top — already `v3.0`)
- Modify: `luhmann-base.sty` (already `v3.0`)
- Modify: all 28 per-theme `.sty` files (verify `v3.0` version strings)

- [ ] **Step 1: Move v3-rc entries into a final v3.0 section in CHANGELOG**

Edit `CHANGELOG.md`. The existing `[Unreleased — v3.0-rc]` section becomes `[3.0] — 2026-06-14`. Add a new top section above it:

```markdown
## [3.0] — 2026-06-14

### Added
- Multi-theme dispatcher: `\usepackage[<theme>,<mode>]{luhmann}` for 7 built-in themes
  (classic, voss, park, kim, castellano, sato, studio) + convention-based custom themes.
- Metropolis-style modular split:
  - `luhmann.sty` — dispatcher
  - `luhmann-base.sty` — shared infrastructure (alert macros, legacy aliases, slidelink, lastslide shell, \trackcaps, pictograms, list macros, AtBeginSection dispatcher, color-slot guard)
  - `luhmann-color-<theme>.sty` — palette (light + dark)
  - `luhmann-font-<theme>.sty` — fonts + size table
  - `luhmann-inner-<theme>.sty` — frametitle, itemize, blocks
  - `luhmann-outer-<theme>.sty` — title page, section divider, footer, lastslide
- 14 example PDFs (7 themes × 2 modes) + comparison galleries shipped in release bundle.
- `tests/smoke.tex` smoke test for the dispatcher.
- `Makefile` with `examples`, `galleries`, `tests`, `release` targets.
- `\AtBeginDocument` color-slot guard for clean custom-theme error messages.
- `\providecommand` fallbacks for `\luhmann@sectiondivider` and `\luhmann@lastslide@template`.

### Changed
- **Public API:** `\usepackage[<theme>,<mode>]{luhmann}` replaces the v3-rc `\usepackage{<theme>}` standalone API.
- **Default theme:** `classic` (was no default — v3-rc required explicit `\usepackage{<theme>}`).
- **Default mode:** `light` universally. Voss users must write `[voss,dark]` for its design-intent dark identity.

### Removed
- `variants/` directory (collapsed into the modular split).
- Top-level `gallery-light.png`, `gallery-dark.png`, `example.svg`, `example-dark.svg` (regenerated as per-theme PNGs in `docs/`).
- Standalone v3-rc API (`\usepackage{voss}` etc. — never tagged, no real-world decks affected).

### Fixed
- All round-2 F1–F10 fixes preserved in the slot files (footer-safe zone, body itemize sizing, frame-title position, fixed 3-row title grid, `\flat` math guard, `\renewcommand{\includegraphics}` dropped, footer divide-by-zero guarded, `\trackcaps` ported).
- All round-3 title/last-slide overlap fixes preserved (host-only URL caption, safe QR margins).

## [Unreleased — v3.0-rc]

(Moved to [3.0] above. This section retained for historical reference of the rc work in `variants/`, now deleted.)
```

- [ ] **Step 2: Verify version strings**

```bash
cd ~/Repositories/luhmann.sty && \
  grep "ProvidesPackage" luhmann.sty luhmann-base.sty luhmann-*-*.sty
```

Expected: all show `[2026/06/14 v3.0 ...]`. Any older version string → edit it.

- [ ] **Step 3: Commit**

```bash
cd ~/Repositories/luhmann.sty && \
  git add CHANGELOG.md && \
  git commit -m "docs: CHANGELOG v3.0 final"
```

---

### Task 16: Delete `variants/`

**Files:**
- Delete: `variants/` (entire directory)

- [ ] **Step 1: Verify all migrations succeeded**

```bash
cd ~/Repositories/luhmann.sty && \
  ls example-classic.pdf example-voss.pdf example-park.pdf example-kim.pdf \
     example-castellano.pdf example-sato.pdf example-studio.pdf \
     example-classic-dark.pdf example-voss-dark.pdf example-park-dark.pdf example-kim-dark.pdf \
     example-castellano-dark.pdf example-sato-dark.pdf example-studio-dark.pdf
```

Expected: 14 files listed. If any missing, do NOT delete variants/.

- [ ] **Step 2: Delete variants/**

```bash
cd ~/Repositories/luhmann.sty && \
  git rm -rf variants/
```

- [ ] **Step 3: Commit**

```bash
cd ~/Repositories/luhmann.sty && \
  git commit -m "chore: delete variants/ — collapsed into slot split"
```

---

### Task 17: CI workflow update

**Files:**
- Modify: `.github/workflows/build.yml`
- Modify: `.github/workflows/release.yml`

- [ ] **Step 1: Update build.yml**

Replace or extend `.github/workflows/build.yml`:
```yaml
name: build
on:
  push:
    branches: [main]
  pull_request:
    branches: [main]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Compile all 14 example PDFs
        uses: xu-cheng/latex-action@v3
        with:
          root_file: |
            example-classic.tex
            example-classic-dark.tex
            example-voss.tex
            example-voss-dark.tex
            example-park.tex
            example-park-dark.tex
            example-kim.tex
            example-kim-dark.tex
            example-castellano.tex
            example-castellano-dark.tex
            example-sato.tex
            example-sato-dark.tex
            example-studio.tex
            example-studio-dark.tex
          work_in_root_file_dir: true
      - name: Verify all 14 PDFs produced
        run: |
          for t in classic voss park kim castellano sato studio; do
            test -f example-$t.pdf || exit 1
            test -f example-$t-dark.pdf || exit 1
          done
      - name: Upload PDFs
        uses: actions/upload-artifact@v4
        with:
          name: example-pdfs
          path: example-*.pdf
          if-no-files-found: error
```

- [ ] **Step 2: Update release.yml**

Replace or extend `.github/workflows/release.yml`:
```yaml
name: release
on:
  push:
    tags: ['v*']
permissions:
  contents: write
jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Compile all examples
        uses: xu-cheng/latex-action@v3
        with:
          root_file: |
            example-classic.tex
            example-classic-dark.tex
            example-voss.tex
            example-voss-dark.tex
            example-park.tex
            example-park-dark.tex
            example-kim.tex
            example-kim-dark.tex
            example-castellano.tex
            example-castellano-dark.tex
            example-sato.tex
            example-sato-dark.tex
            example-studio.tex
            example-studio-dark.tex
          work_in_root_file_dir: true
      - name: Install ImageMagick + Poppler for galleries
        run: sudo apt-get install -y imagemagick poppler-utils
      - name: Generate galleries
        run: make galleries
      - name: Assemble release bundle
        run: make release
      - name: Create GitHub release
        uses: softprops/action-gh-release@v2
        with:
          files: |
            luhmann.zip
            luhmann.sty
            luhmann-base.sty
            example-classic.pdf
          generate_release_notes: true
```

- [ ] **Step 3: Commit**

```bash
cd ~/Repositories/luhmann.sty && \
  git add .github/workflows/ && \
  git commit -m "ci: update workflows for v3.0 multi-theme builds"
```

---

### Task 18: Final smoke + parity sweep + tag v3.0

**Files:** none (verification + tag)

- [ ] **Step 1: Run full clean build**

```bash
cd ~/Repositories/luhmann.sty && \
  make clean && \
  make all 2>&1 | tee /tmp/v3-build.log | tail -30
```

Expected: all 14 PDFs build, all 18 galleries generate. No `^!` errors. Tail shows successful generation.

- [ ] **Step 2: Verify no LaTeX errors in any log**

```bash
cd ~/Repositories/luhmann.sty && \
  grep -l "^!" *.log
```

Expected: empty output. If any log shows `^!`, identify the file and fix.

- [ ] **Step 3: Run the extensibility smoke test**

Manually verify convention-based extensibility:

```bash
cd ~/Repositories/luhmann.sty && \
  cat > /tmp/luhmann-color-extdemo.sty <<'EOF'
\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{luhmann-color-extdemo}[2026/06/14 ext demo]
\definecolor{paper}{RGB}{250,249,246}
\definecolor{ink}{RGB}{28,28,30}
\definecolor{ink60}{RGB}{110,110,115}
\definecolor{ink20}{RGB}{210,208,202}
\definecolor{accent}{RGB}{200,80,40}    % terra cotta
\definecolor{pos}{RGB}{47,109,62}
\definecolor{neg}{RGB}{158,52,52}
\definecolor{neu}{RGB}{42,84,130}
\colorlet{BlackGray}{ink}\colorlet{DarkGray}{ink60}\colorlet{LightGray}{ink20}
\setbeamercolor{background canvas}{bg=paper}
\setbeamercolor{normal text}{fg=ink, bg=paper}
EOF
ln -s "$PWD/luhmann-font-kim.sty" /tmp/luhmann-font-extdemo.sty
ln -s "$PWD/luhmann-inner-kim.sty" /tmp/luhmann-inner-extdemo.sty
ln -s "$PWD/luhmann-outer-kim.sty" /tmp/luhmann-outer-extdemo.sty

cat > /tmp/ext-test.tex <<'EOF'
\documentclass[aspectratio=169]{beamer}
\usepackage[extdemo]{luhmann}
\input{example-body}
EOF

cd /tmp && \
  TEXINPUTS=".:$HOME/Repositories/luhmann.sty:" \
  latexmk -pdf -interaction=nonstopmode ext-test.tex 2>&1 | grep -E "Output written|^!" | tail -3
```

Expected: `Output written on ext-test.pdf (11 pages, ...)`. The deck renders with kim's font/inner/outer but with terra cotta accent (from extdemo's color file). Confirms convention-based extensibility works.

Clean up:
```bash
rm -f /tmp/luhmann-{color,font,inner,outer}-extdemo.sty /tmp/ext-test.{tex,pdf,aux,log,nav,out,snm,toc,fls,fdb_latexmk}
```

- [ ] **Step 4: Final commit (if any cleanup edits happened)**

```bash
cd ~/Repositories/luhmann.sty && \
  git status -s
```

If clean, skip to Step 5. If anything is staged, commit:
```bash
git commit -m "chore: v3.0 final polish"
```

- [ ] **Step 5: Tag v3.0**

```bash
cd ~/Repositories/luhmann.sty && \
  git tag -a v3.0 -m "v3.0 — multi-theme system + metropolis-style modular refactor"
```

- [ ] **Step 6: Push tag + main**

```bash
cd ~/Repositories/luhmann.sty && \
  git push origin main && \
  git push origin v3.0
```

(GitHub Actions release workflow fires on the tag push, builds the bundle, creates the release.)

- [ ] **Step 7: Update research-wiki infrastructure page**

Edit `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/research-wiki/projects/infrastructure/luhmann.md`. In the "Current state" section, replace the v3.0-rc text with:

```markdown
**v3.0 shipped 2026-06-14** as the multi-theme system + metropolis-style modular refactor. 7 built-in themes (classic, voss, park, kim, castellano, sato, studio) loaded via `\usepackage[<theme>,<mode>]{luhmann}`. Convention-based custom themes via 4-tuple `luhmann-{color,font,inner,outer}-<name>.sty`. ~70% code duplication eliminated. All round-2 F1–F10 fixes + round-3 title/last-slide fixes preserved. See [[reviews/luhmann-sty-design-2026-06-13/round2/synthesis]] for the round-2 work and `~/Repositories/luhmann.sty/docs/superpowers/specs/2026-06-14-luhmann-v3-architecture-design.md` for the v3 design.
```

In the "Recent activity" section, add a new bullet at the top:
```markdown
- **2026-06-14** — v3.0 tagged. Multi-theme dispatcher + metropolis-style modular refactor landed. 30 .sty files total (master + base + 4 × 7 themes). Convention-based custom-theme extensibility. 14 example PDFs + 18 gallery PNGs shipped. variants/ deleted.
```

**Gate:** Phase C complete. v3.0 released.

---

## Spec coverage check

| Spec requirement | Implemented in |
|---|---|
| Master dispatcher with positional options | Task 3 |
| Hard break from v3-rc standalone API | Task 16 (variants/ deleted) |
| Default theme = classic | Task 3 (`\def\luhmann@theme{classic}`) |
| Default mode = light universally | Task 3 |
| 4-file per-theme split | Tasks 6–12 (one per theme) |
| Convention-based custom themes | Task 3 (`\DeclareOption*`) + Task 18 ext smoke test |
| `luhmann-base.sty` shared infra | Task 4 |
| `\AtBeginDocument` color-slot guard | Task 4 (in base) |
| `\providecommand` fallbacks for hooks | Task 4 (in base) |
| Smoke test (Phase A gate) | Task 5 |
| Parity test per theme | Tasks 6–12 (each task's Step 4) |
| 14 example PDFs | Tasks 6–12 (each produces 2) |
| Galleries + comparisons | Task 13 (Makefile + galleries) |
| README rewrite | Task 14 |
| CHANGELOG | Task 15 |
| variants/ deletion | Task 16 |
| CI integration | Task 17 |
| Final tag v3.0 | Task 18 |
| Research-wiki infra page update | Task 18 Step 7 |

All spec requirements have an implementing task.

---

## Self-review notes

- **No placeholders:** scanned for TBD/TODO/FIXME — none present.
- **Type/name consistency:** `\luhmann@sectiondivider` and `\luhmann@lastslide@template` referenced in Task 4 (base.sty) and required to be defined by every outer file (Tasks 6–12). `\luhmann@hostvalue` defined in Task 4, consumed by base's default `\luhmann@qrslot`. `\luhmann@compute@host` in base — Phase B tasks remove per-theme duplicates (`\voss@compute@host`, `\sato@compute@host`, etc.). All consistent.
- **Phase A gate is enforced:** Phase B brief explicitly says "Phase A must complete first." Phase C tasks reference Phase B PDFs.
- **3-iteration budget on parity test** prevents runaway agent loops.
