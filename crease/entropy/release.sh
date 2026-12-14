#!/bin/sh
# Verify the exported Git snapshot in isolation and package source plus evidence.
set -eu
mathlib=$(cd "${1:?Pass a built Mathlib v4.19.0 checkout}" && pwd)
dest=${2:-/workspace}
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
name=Crease-020
kit=$tmp/$name
mkdir -p "$kit/crease/signals" "$tmp/tex"
pin=345f0e377b729ca39ffd2ac99aefe4f2331d1237
rev=$(git rev-parse HEAD)
printf '%s\n' "$rev" "$pin" >"$kit/REVISION"
git archive "$rev" -- crease/entropy crease/credits/verify.py 'crease/credits/*.lean' \
  crease/credits/README.md crease/referee/Mass.lean crease/reset/Geometry.lean \
  crease/reset/Counts.lean crease/reset/Potential.lean crease/reset/Scores.lean \
  crease/reset/Full.lean >"$tmp/src.tar"
tar -C "$kit" -xf "$tmp/src.tar"
git show "$pin:crease/signals/AllPacket.lean" >"$kit/crease/signals/AllPacket.lean"
export SOURCE_DATE_EPOCH=$(git show -s --format=%ct "$rev")
(
  cd "$kit/crease/entropy"
  for pass in 1 2; do
    pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$tmp/tex" Result.tex \
      >"$tmp/latex.log" || { tail -30 "$tmp/latex.log"; exit 1; }
  done
  cp "$tmp/tex/Result.pdf" "$kit/"
  python3 -B check.py >"$kit/controls.txt"
  cat "$kit/controls.txt"
  python3 -B verify.py --mathlib "$mathlib" --output "$kit/reports" \
    --require Crease.Entropy.source_law --require Crease.Entropy.block_entropy_limit \
    --require Crease.Entropy.entropy_rate --require Crease.Entropy.entropy_rate_bits \
    --require Crease.Entropy.almost_lower --require Crease.Entropy.almost_upper \
    --require Crease.Entropy.sliding --require Crease.Entropy.count_cheap \
    --require Crease.Entropy.Independent.primitive --require Crease.Entropy.turns_le_iff_legal \
    --require Crease.Entropy.Alternating.zero_limit --require Crease.Entropy.Alternating.stride_two \
    --require Crease.Entropy.strict_lower --require Crease.Entropy.fair_limit \
    --require Crease.Entropy.Referee.expanded
  # Review from source. The compiled objects are platform-specific and unnecessary.
  rm "$kit"/reports/*.olean
)
cat >"$kit/START.md" <<'DOC'
# Crease 020

Read Result.pdf for a two-page overview. Start at crease/entropy/mathlib/Statement20.lean
for the precise claim, and crease/entropy/README.md for the model and reproduction steps.
REVISION lists the study commit and the pinned commit for the geometric primitive.
All local Lean source is included. Lean 4.19.0, Mathlib v4.19.0 and Python 3.9+ are external.

From this directory, after building the pinned Mathlib checkout, run

    python3 -B crease/entropy/check.py
    python3 -B crease/entropy/verify.py --mathlib /path/to/mathlib4 --output /tmp/crease020 \
      --require Crease.Entropy.source_law

Use a fresh output path. Compare the module hashes, axiom sets and counts in
reports/audit.json. The release also requests named proof checkpoints listed there.
Run `sha256sum -c SHA256SUMS` from this directory to check the archive contents.
DOC
(cd "$kit" && find . -type f ! -name SHA256SUMS -print0 | LC_ALL=C sort -z | xargs -0 sha256sum >SHA256SUMS)
(cd "$tmp" && zip -Xqr "$name-bundle.zip" "$name")
mkdir "$tmp/test"
unzip -q "$tmp/$name-bundle.zip" -d "$tmp/test"
(cd "$tmp/test/$name" && sha256sum --quiet -c SHA256SUMS)
mkdir -p "$dest/$name"
cp "$kit/Result.pdf" "$kit/reports/audit.json" "$kit/controls.txt" "$dest/$name/"
cp "$tmp/$name-bundle.zip" "$dest/"
sha256sum "$dest/$name-bundle.zip" "$dest/$name/Result.pdf"
