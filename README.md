# paulirain

A "Matrix"-style rain of Pauli letters for LaTeX/TikZ. Columns of `X`, `Y`, `Z` fall down. Each
stream has a dark head and a tail that fades upwards. Some tail letters are drawn as small Bloch
spheres, each showing the axis of its Pauli operator: X orange, Y green, Z blue.
No two spheres touch, not even diagonally.

![The animated Pauli rain](images/paulirain.gif)

The same rain in the look of the film, with green letters and white heads on black
([`examples/paulirain-matrix.tex`](examples/paulirain-matrix.tex)):

![The animated Pauli rain on black](images/paulirain-matrix.gif)

The rain works as a still picture or as a looping animation in the PDF, for example on a beamer
title page. Both GIFs above are made from the package with
[`examples/make-gif.sh`](examples/make-gif.sh).

The animation runs on JavaScript in the PDF, so only some viewers play it:

| PDF viewer | Animation |
|---|---|
| Adobe Acrobat Reader | plays and loops |
| PDF-XChange Editor | plays and loops |
| Foxit PDF Reader | plays and loops |
| Firefox, built-in viewer (version 130 or later) | plays and loops |
| Okular | partly; test before the talk |
| pdfpc | first frame as a still picture |
| Preview (macOS) | first frame as a still picture |
| evince / GNOME Document Viewer | first frame as a still picture |
| Chrome, built-in viewer | first frame as a still picture |

The pattern comes from a fixed seed, so every build draws the same picture. Change `seed` to get
another pattern.

## Installation

The package is the single file `paulirain.sty`. Either copy it next to your document, or make it
visible to every document on the machine by cloning this repository into your TEXMFHOME:

```sh
git clone https://github.com/Flousen/paulirain.git "$(kpsewhich -var-value=TEXMFHOME)/tex/latex/paulirain"
```

`kpsewhich paulirain.sty` then prints the path of the package.

Requirements: TikZ and `tikz-3dplot`, which are both in TeX Live. It works with pdfLaTeX, XeLaTeX
and LuaLaTeX (it uses the expl3 random numbers). Drawing the rain does not fix the random numbers of
the rest of the document: afterwards the generator continues with a seed drawn from the document's
own sequence.

## Usage

```latex
\usepackage{paulirain}

% a picture of its own (a box of the given size)
\paulirainpicture[width=90mm, height=70mm]

% inside an existing tikzpicture: the rain fills width x height, top left corner at (0,0)
\begin{tikzpicture}
  \paulirain[width=12cm, height=4cm, seed=7, spheres=0.35]
\end{tikzpicture}
```

`\paulirainset{keys}` sets keys for all following commands (within the current group), so keys
shared by several commands need to be written only once.

Use `\paulirain` inside a `scope` to place the rain, for example on a beamer title page:

```latex
\begin{scope}[shift={(8cm,-2cm)}]
  \paulirain[width=89.5mm, height=70.5mm]
\end{scope}
```

![A still rain](images/preview.png)

## Examples

The folder [`examples/`](examples/) contains:

| File | What it shows |
|---|---|
| [`paulirain-demo.tex`](examples/paulirain-demo.tex) | three still variants: the default, another seed with more spheres, and all four Paulis in blue |
| [`paulirain-beamer-demo.tex`](examples/paulirain-beamer-demo.tex) | a two-slide beamer deck with an animated rain on the title page (see [Animation](#animation)) |
| [`paulirain-gif.tex`](examples/paulirain-gif.tex) | every frame of the animation on its own page |
| [`paulirain-matrix.tex`](examples/paulirain-matrix.tex) | the same frames in the look of the film: green on black, white heads |
| [`make-gif.sh`](examples/make-gif.sh) | turns such a file of frames into a GIF and a WebM in `images/` |

Build the two demos in the `examples` folder with

```sh
cd examples
latexmk
```

The `latexmkrc` there makes the examples use the `paulirain.sty` of the repository, so they build
even when the package is not installed. Use `latexmk -lualatex` for LuaLaTeX.

To make the GIF and the WebM again, for example after changing the keys in `paulirain-gif.tex`, run

```sh
examples/make-gif.sh                           # 10 frames per second, 120 dpi
examples/make-gif.sh 12 150                    # 12 frames per second, 150 dpi
examples/make-gif.sh 10 120 paulirain-matrix   # images/paulirain-matrix.gif and .webm
```

A file that contains the line `% make-gif: dark`, like `paulirain-matrix.tex`, gets black padding
and a soft glow around the letters.

It needs `latexmk` (with pdfLaTeX), `pdftoppm` (poppler-utils) and `ffmpeg`.

## Animation

`\paulirainanimation` draws a rain that loops forever. It uses the `animate` package, which you
load yourself:

```latex
\usepackage{animate}
\usepackage{paulirain}
...
\paulirainanimation[width=86mm, height=82mm, fps=10]   % a box of width x height
```

The [viewer table at the top](#paulirain) lists which PDF viewers play the animation.

The animated rain uses its own algorithm, so it does not match the still `\paulirain` with the
same seed. Letters stay in fixed cells, and the streams move down over them one row per frame like
a light. The spheres are part of the rain: each sphere belongs to a stream, sits at a fixed
distance behind its head and falls with it. Like the letters of the stream, it shows the Pauli of
the cell it passes, so its axis changes from frame to frame. All streams fall at the same
speed, so the package checks the no-touch rule once, for the offsets modulo the loop length, and
then no two spheres touch in any frame. After
P = rows + 1 + `max length` frames every stream is back at its start, so the loop has no seam
(29 frames for 70.5 mm height). All other keys work as for `\paulirain`.

| Command / key | Meaning |
|---|---|
| `\paulirainanimation[keys]` | the looping animation, a box of `width` × `height` |
| `\paulirainframe[keys]` | one frame inside a `tikzpicture`, top left corner at (0,0) |
| `frame` (default `0`) | frame number for `\paulirainframe` |
| `fps` (default `10`) | frames per second for `\paulirainanimation` |
| `\paulirainframecount[keys]{\cs}` | defines `\cs` as the number of frames P, e.g. to loop over `\paulirainframe` yourself |

Inside a `remember picture, overlay` tikzpicture (a beamer title page), typeset the animation into a
box first. Otherwise its frames inherit `overlay` and lose their size:

```latex
\newsavebox\rainbox
...
\sbox\rainbox{\paulirainanimation[width=89.5mm, height=70.5mm]}%
\begin{tikzpicture}[remember picture, overlay]
  \node[anchor=north west, inner sep=0] at (...) {\usebox\rainbox};
\end{tikzpicture}
```

`examples/paulirain-beamer-demo.tex` places the animation on its title page this way.

With XeLaTeX, an animation saved into a box like this runs out of TeX memory ("TeX capacity
exceeded"). Use pdfLaTeX or LuaLaTeX for such slides. With XeLaTeX, `\paulirainanimation` works
when it is used directly, not saved into a box.

## Keys

| Key | Default | Meaning |
|---|---|---|
| `seed` | `2026` | seed of the random pattern |
| `width`, `height` | `90mm`, `70mm` | size of the area; content outside is clipped |
| `dx`, `dy` | `4.6mm`, `4.4mm` | column and row pitch |
| `jitter` | `0.3mm` | random horizontal shift of each column |
| `letters` | `XYZ` | letters to draw from, e.g. `IXYZ` (`I` gets a sphere without an axis) |
| `min length`, `max length` | `4`, `11` | letters per stream |
| `double streams` | `0.33` | share of columns with two streams |
| `spheres` | `0.22` | chance that a tail letter becomes a sphere (fewer appear, because spheres may not touch) |
| `sphere scale` | `0.5` | sphere radius = 0.45 cm × scale |
| `sphere min opacity`, `sphere max opacity` | `0.3`, `0.55` | sphere opacity, from the end of the tail to the head |
| `sphere fill` | `black!3` | fill colour of the spheres |
| `sphere line` | `black!55` | outline colour of the spheres; the equator is mixed from `sphere line` and `sphere fill` |
| `color` | `paulirain` | colour of the tail letters |
| `head color` | `paulirain!60!black` | colour of the head letter |
| `font` | `\ttfamily\bfseries` | font of the letters |

## Colours

| Colour | Value | Use |
|---|---|---|
| `paulirain` | RGB 0, 136, 58 (LMU green) | letters |
| `paulirainX` | `#E69F00` (orange) | X axis |
| `paulirainY` | `#009E73` (green) | Y axis |
| `paulirainZ` | `#0072B2` (blue) | Z axis |

To change a colour, redefine it after loading the package, e.g.
`\definecolor{paulirain}{HTML}{0F1987}`.

## How it works

For each column the package picks one or two streams. Each stream has a head row (which may lie
below the area) and a length. Going up from the head, the letters fade linearly. A letter in the
tail becomes a sphere with probability `spheres`, unless a sphere already sits in one of the eight
neighbouring cells. The spheres use the projection `\tdplotsetmaincoords{70}{115}`; the package
sets it only locally, so your own `tikz-3dplot` settings stay unchanged.

## Licence

Copyright © 2026 Florian Krötz.

This work may be distributed and/or modified under the conditions of the
[LaTeX Project Public License](https://www.latex-project.org/lppl/), version 1.3c or (at your
option) any later version; see [`LICENSE`](LICENSE). It has the LPPL maintenance status
"maintained"; the Current Maintainer is Florian Krötz.
