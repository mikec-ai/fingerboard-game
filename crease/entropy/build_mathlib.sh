#!/bin/sh
# Build only the packages the proof imports. Use a separate Mathlib checkout.
set -eu
here=$(CDPATH='' cd "$(dirname "$0")" && pwd)
root=${1:?Pass the path to a mathlib4 v4.19.0 Git checkout}
unset LEAN_PATH LEAN_SRC_PATH
cd "$root"
if [ "$(git rev-parse HEAD)" != c44e0c8ee63ca166450922a373c7409c5d26b00b ]; then
  echo "Expected the Mathlib v4.19.0 commit" >&2
  exit 1
fi
git diff --quiet HEAD --
case "$(lean --version)" in
  *"version 4.19.0,"*) ;;
  *) echo "Use Lean 4.19.0" >&2; exit 1 ;;
esac
export LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-3}"
# Lake resolves the transitive closure. No umbrella Mathlib import is needed.
set --
for module in $(awk '$1 == "import" && $2 ~ /^Mathlib[.][A-Za-z0-9_.]+$/ {print $2}' "$here"/mathlib/*.lean | LC_ALL=C sort -u); do
  set -- "$@" "+$module:olean"
done
test "$#" -gt 0
exec lake build "$@"
