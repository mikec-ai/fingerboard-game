#!/bin/sh
# Recreate the study package from a committed source tree.
set -eu
cd "$(dirname "$0")/../.."
root=$PWD
out=${1:-/workspace}
mkdir -p "$out"
out=$(cd "$out" && pwd)
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
name=Crease-014
kit="$temp/$name"
mkdir -p "$kit" "$temp/tex" "$temp/check"
git rev-parse HEAD >"$kit/REVISION"
git archive --format=tar HEAD -- crease/construction 'crease/reset/*.lean' >"$temp/snapshot.tar"
tar -C "$kit" -xf "$temp/snapshot.tar"
cd "$kit/crease/construction"
cp demo/index.html "$kit/Sixteenth-crease.html"
cp demo/crimp.html "$kit/Two-out-of-four.html"
node counts.mjs >"$kit/Counts.csv"
for run in 1 2; do
  pdflatex -halt-on-error -output-directory "$temp/tex" note.tex >"$temp/pdf.log" ||
    { cat "$temp/pdf.log"; exit 1; }
done
if grep -E 'Overfull|undefined references|Output written' "$temp/pdf.log"; then
  grep -q '12 pages,' "$temp/pdf.log"
  if grep -Eq 'Overfull|undefined references' "$temp/pdf.log"; then exit 1; fi
fi
cp "$temp/tex/note.pdf" "$kit/Proof.pdf"
printf '%s\n' 'Open Proof.pdf or either HTML viewer offline.' \
  'For the full reproduction guide see crease/construction/README.md.' \
  'Run the core suite with sh crease/construction/verify.sh.' >"$kit/START.txt"
cd "$kit"
find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum >SHA256SUMS
cd "$temp"
zip -q -r "$name-bundle.zip" "$name"
unzip -q "$name-bundle.zip" -d check
cd "check/$name"
sha256sum -c SHA256SUMS --quiet
cd crease/construction
PLEAT_LONG=1 sh verify.sh
GRID_WIDE=1 node grid.audit.mjs
node counts.mjs | cmp - ../../Counts.csv
node demo/pack.mjs
cmp demo/index.html ../../Sixteenth-crease.html
cmp demo/crimp.html ../../Two-out-of-four.html
# The clean archive has no npm dependencies. Run the identical browser
# checks from the checkout, where Playwright is installed, on the copies.
for script in check.mjs crimp-check.mjs; do
  cmp "demo/$script" "$root/crease/construction/demo/$script"
done
node "$root/crease/construction/demo/check.mjs" "$PWD/../../Sixteenth-crease.html"
node "$root/crease/construction/demo/crimp-check.mjs" "$PWD/../../Two-out-of-four.html"
cd ../..
sha256sum -c SHA256SUMS --quiet
mkdir -p "$out/$name"
cp Proof.pdf Sixteenth-crease.html Two-out-of-four.html Counts.csv "$out/$name/"
cp "$temp/$name-bundle.zip" "$out/"
echo "Verified $(cat REVISION)"
sha256sum "$out/$name-bundle.zip"
