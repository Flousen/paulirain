#!/usr/bin/env bash
# Renders the frames of an example file (one frame per page) as a GIF and a WebM in images/:
#   paulirain-gif.tex     -> images/paulirain.gif, images/paulirain.webm (the default)
#   paulirain-matrix.tex  -> images/paulirain-matrix.gif, images/paulirain-matrix.webm
# Both GIFs are shown in the README. A file with the line "% make-gif: dark" gets black padding and
# a soft glow around the letters.
#
# Needs: latexmk and pdflatex (TeX Live with tikz and tikz-3dplot), pdftoppm (poppler-utils) and
# ffmpeg (with libvpx-vp9 for the WebM).
#
# Usage:  examples/make-gif.sh [fps] [dpi] [file]
#         defaults: 10 frames per second, 120 dpi, paulirain-gif
set -euo pipefail

fps=${1:-10}
dpi=${2:-120}
src=${3:-paulirain-gif}
src=${src%.tex}
name=${src%-gif}

here=$(cd "$(dirname "$0")" && pwd)
out="$(dirname "$here")/images"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for tool in latexmk pdftoppm ffmpeg; do
  command -v "$tool" >/dev/null || { echo "make-gif.sh: $tool not found" >&2; exit 1; }
done
mkdir -p "$out"
[[ -f "$here/$src.tex" ]] || { echo "make-gif.sh: $here/$src.tex not found" >&2; exit 1; }

pad=white
glow=null
if grep -q '^% make-gif: dark' "$here/$src.tex"; then
  pad=black
  # add a blurred copy of each frame on top of it (screen blend), so the bright letters glow
  glow="split[g0][g1];[g1]gblur=sigma=6[g2];[g0][g2]blend=all_mode=screen:all_opacity=0.8"
fi

echo "Typesetting the frames ..."
# latexmkrc in this folder makes ../paulirain.sty visible
(cd "$here" && latexmk -interaction=nonstopmode -halt-on-error -outdir="$tmp" \
  "$src.tex" >"$tmp/latexmk.out" 2>&1) || {
  echo "make-gif.sh: latexmk failed, see the log:" >&2
  tail -n 30 "$tmp/latexmk.out" "$tmp/$src.log" >&2 2>/dev/null || true
  exit 1
}

echo "Rendering the frames at $dpi dpi ..."
pdftoppm -r "$dpi" -png "$tmp/$src.pdf" "$tmp/frame"
frames=("$tmp"/frame-*.png)
echo "${#frames[@]} frames"

# pdftoppm pads the page numbers (frame-01.png ...), so the glob is in frame order
input=(-loglevel error -y -framerate "$fps" -pattern_type glob -i "$tmp/frame-*.png")
echo "Writing $out/$name.gif ..."
ffmpeg "${input[@]}" \
  -vf "$glow,split[a][b];[a]palettegen=reserve_transparent=0:stats_mode=full[p];[b][p]paletteuse=dither=none" \
  -loop 0 "$out/$name.gif"

echo "Writing $out/$name.webm ..."
ffmpeg "${input[@]}" \
  -vf "$glow,pad=ceil(iw/2)*2:ceil(ih/2)*2:color=$pad,format=yuv420p" \
  -c:v libvpx-vp9 -b:v 0 -crf 30 -row-mt 1 "$out/$name.webm"

ls -l "$out/$name.gif" "$out/$name.webm"
