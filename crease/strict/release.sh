#!/bin/sh
# Seal a committed revision. All paper, compiler and replay checks run
# against a fresh checkout of that revision or the unpacked archive.
set -eu
cd "$(dirname "$0")/../.."
root=$PWD
out=${1:-/workspace}
mkdir -p "$out"
out=$(cd "$out" && pwd)
name=Crease-017
tmp=$(mktemp -d)
cleanup() {
  rm -rf "$tmp"
}
trap cleanup EXIT
kit="$tmp/$name"
mkdir -p "$kit" "$tmp/tex" "$tmp/check"
git rev-parse HEAD >"$kit/REVISION"
git archive --format=tar HEAD -- crease/strict crease/universal crease/transfer crease/construction 'crease/reset/*.lean' >"$tmp/src.tar"
tar -C "$kit" -xf "$tmp/src.tar"
export PYTHONDONTWRITEBYTECODE=1
paper(){
  cd "$kit/crease/$1"
  mkdir "$tmp/tex/$3"
  for run in 1 2; do
    pdflatex -halt-on-error -output-directory "$tmp/tex/$3" "$2.tex" >"$tmp/pdf.log" ||
      { tail -50 "$tmp/pdf.log"; exit 1; }
  done
  grep 'Output written' "$tmp/pdf.log"
  if grep -E 'Overfull|undefined references|multiply defined' "$tmp/pdf.log"; then exit 1; fi
  cp "$tmp/tex/$3/$2.pdf" "$kit/$3.pdf"
  if [ -n "${4:-}" ]; then
    test "$(pdfinfo "$kit/$3.pdf" | awk '/^Pages:/ {print $2}')" = "$4"
  fi
}
paper universal note Study-016 25
paper strict note Proof 11
paper strict supplement Supplement 13
node golden/build.mjs "$kit/Golden.html"
node demo/build.mjs "$kit/Backwards.html"
node bench.mjs >"$kit/Counts.csv"
node support-bench.mjs >"$kit/Support.csv"
printf '%s\n' 'Start with Golden.html offline. Change the final gap by one.' \
  'Proof.pdf gives the main result on pages 1–6. Supplement.pdf contains secondary results.' \
  'Run sh crease/strict/verify.sh and see crease/strict/README.md for full instructions.' \
  'The previous study is included for the formal classification and context.' >"$kit/START.txt"
cd "$kit"
find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum >SHA256SUMS
cd "$tmp"
zip -q -r "$name-bundle.zip" "$name"
unzip -q "$name-bundle.zip" -d check
cd "check/$name"
sha256sum -c SHA256SUMS --quiet
cd crease/strict
node demo/build.mjs "$tmp/d.html"
cmp "$tmp/d.html" ../../Backwards.html
node golden/build.mjs "$tmp/g.html"
cmp "$tmp/g.html" ../../Golden.html
# Resolve Playwright from the checkout, exercise only extracted HTML.
cmp demo/check.mjs "$root/crease/strict/demo/check.mjs"
cmp golden/check.mjs "$root/crease/strict/golden/check.mjs"
node "$root/crease/strict/golden/check.mjs" "$PWD/../../Golden.html"
node "$root/crease/strict/demo/check.mjs" "$PWD/../../Backwards.html"
sh verify.sh
node bench.mjs >"$tmp/counts"
cmp "$tmp/counts" ../../Counts.csv
node support-bench.mjs >"$tmp/support"
cmp "$tmp/support" ../../Support.csv
cd ../..
sha256sum -c SHA256SUMS --quiet
mkdir -p "$out/$name"
cp Proof.pdf Supplement.pdf Golden.html Backwards.html Counts.csv Support.csv "$out/$name/"
cp "$tmp/$name-bundle.zip" "$out/"
echo "Verified $(cat REVISION)"
sha256sum "$out/$name-bundle.zip"
