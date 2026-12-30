#!/bin/bash
# Draws the outline pages (outlines.py) and turns them into PNG pictures, with tools that every Mac has.
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: $0 OUTPUT_FOLDER" >&2; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"; out=$(cd "$1" && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
python3 "$here/outlines.py" "$work"
for svg in "$work"/*.svg; do
	name=$(basename "$svg" .svg)
	height=$(sed -n '1s/.*viewBox="0 0 1080 \([0-9]*\)".*/\1/p' "$svg")
	# Quick Look cuts a page to a square, so make the page square first and cut the picture back afterwards
	sed -i '' "1s/width=\"1080\" height=\"$height\" viewBox=\"0 0 1080 $height\"/width=\"$height\" height=\"$height\" viewBox=\"0 0 $height $height\"/" "$svg"
	qlmanage -t -s $((height * 3 / 2)) -o "$work" "$svg" >/dev/null 2>&1
	sips -c $((height * 3 / 2)) 1620 --cropOffset 0 1 "$work/$name.svg.png" --out "$out/$name.png" >/dev/null
done
