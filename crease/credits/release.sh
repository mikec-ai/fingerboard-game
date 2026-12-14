#!/bin/sh
# Package and recheck an exported Git snapshot, independent of the working tree.
set -eu
cd "$(dirname "$0")/../.."
dest=${1:-/workspace}
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
name=Crease-019
kit=$tmp/$name
mkdir -p "$kit/crease/signals" "$tmp/tex"
pin=345f0e377b729ca39ffd2ac99aefe4f2331d1237
git rev-parse HEAD >"$kit/REVISION"
printf '%s\n' "$pin" >>"$kit/REVISION"
git archive HEAD -- crease/credits crease/referee/Mass.lean crease/referee/credit.py \
    crease/reset/Geometry.lean crease/reset/Counts.lean crease/reset/Potential.lean \
    crease/reset/Scores.lean crease/reset/Full.lean >"$tmp/src.tar"
tar -C "$kit" -xf "$tmp/src.tar"
git show "$pin:crease/signals/AllPacket.lean" >"$kit/crease/signals/AllPacket.lean"
cp "$kit/crease/credits/Witness.html" "$kit/"
export SOURCE_DATE_EPOCH=$(git show -s --format=%ct HEAD)
(
  cd "$kit/crease/credits"
  for pass in 1 2; do
    pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$tmp/tex" Result.tex >"$tmp/latex.log" || { tail -30 "$tmp/latex.log"; exit 1; }
  done
  cp "$tmp/tex/Result.pdf" "$kit/"
  python3 -B verify.py --output "$kit/reports"
)
cat >"$kit/START.md" <<'DOC'
# Crease 019
Read Result.pdf and open Witness.html in a browser. For the exact theorem see
crease/credits/Sharp.lean. Read crease/credits/README.md for the model and checks.

With Python 3.9+ and Lean 4.19.0 on PATH run
    python3 -B crease/credits/verify.py --output /tmp/crease-reports
Compare with reports/audit.json. The source and all proof dependencies are here.
REVISION lists the source commit and the commit for the pinned geometric primitive.
DOC
(cd "$kit" && find . -type f ! -name SHA256SUMS -print0 | LC_ALL=C sort -z | xargs -0 sha256sum >SHA256SUMS)
(cd "$tmp" && zip -Xqr "$name-bundle.zip" "$name")
mkdir "$tmp/test"
unzip -q "$tmp/$name-bundle.zip" -d "$tmp/test"
(cd "$tmp/test/$name" && sha256sum --quiet -c SHA256SUMS)
mkdir -p "$dest/$name"
cp "$kit/Result.pdf" "$kit/Witness.html" "$kit/reports/audit.json" "$dest/$name/"
cp "$tmp/$name-bundle.zip" "$dest/"
sha256sum "$dest/$name-bundle.zip" "$dest/$name/Result.pdf" "$dest/$name/Witness.html"
