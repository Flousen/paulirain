#!/usr/bin/env bash
# Renders the animated rain of paulirain-gif.tex as images/paulirain.gif and images/paulirain.webm
# (the GIF is the one shown in the README).
#
# Needs: latexmk and pdflatex (TeX Live with tikz and tikz-3dplot), pdftoppm (poppler-utils) and
# ffmpeg (with libvpx-vp9 for the WebM).
#
# Usage:  examples/make-gif.sh [fps] [dpi]      defaults: 10 frames per second, 120 dpi
set -euo pipefail

fps=${1:-10}
dpi=${2:-120}

here=$(cd "$(dirname "$0")" && pwd)
out="$(dirname "$here")/images"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for tool in latexmk pdftoppm ffmpeg; do
  command -v "$tool" >/dev/null || { echo "make-gif.sh: $tool not found" >&2; exit 1; }
done
mkdir -p "$out"

echo "Typesetting the frames ..."
# latexmkrc in this folder makes ../paulirain.sty visible
(cd "$here" && latexmk -interaction=nonstopmode -halt-on-error -outdir="$tmp" \
  paulirain-gif.tex >"$tmp/latexmk.out" 2>&1) || {
  echo "make-gif.sh: latexmk failed, see the log:" >&2
  tail -n 30 "$tmp/latexmk.out" "$tmp/paulirain-gif.log" >&2 2>/dev/null || true
  exit 1
}

echo "Rendering the frames at $dpi dpi ..."
pdftoppm -r "$dpi" -png "$tmp/paulirain-gif.pdf" "$tmp/frame"
frames=("$tmp"/frame-*.png)
echo "${#frames[@]} frames"

# pdftoppm pads the page numbers (frame-01.png ...), so the glob is in frame order
input=(-loglevel error -y -framerate "$fps" -pattern_type glob -i "$tmp/frame-*.png")
echo "Writing $out/paulirain.gif ..."
ffmpeg "${input[@]}" \
  -vf "split[a][b];[a]palettegen=reserve_transparent=0:stats_mode=full[p];[b][p]paletteuse=dither=none" \
  -loop 0 "$out/paulirain.gif"

echo "Writing $out/paulirain.webm ..."
ffmpeg "${input[@]}" \
  -vf "pad=ceil(iw/2)*2:ceil(ih/2)*2:color=white,format=yuv420p" \
  -c:v libvpx-vp9 -b:v 0 -crf 30 -row-mt 1 "$out/paulirain.webm"

ls -l "$out/paulirain.gif" "$out/paulirain.webm"
