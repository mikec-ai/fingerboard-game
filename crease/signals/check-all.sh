#!/bin/sh
set -eu
unset PYTHONOPTIMIZE
export PYTHONDONTWRITEBYTECODE=1
cd "$(dirname "$0")"
python3 -B all-check.py
python3 -B all-audit.py
python3 -B codec-test.py
if command -v lean >/dev/null && command -v elan >/dev/null && elan toolchain list | grep -Fq 'leanprover/lean4:v4.19.0'; then
    lean +leanprover/lean4:v4.19.0 AllPacket.lean
    echo "Local packet geometry compiled with Lean 4.19.0"
else
    echo "Skipped formal check. Run lean +leanprover/lean4:v4.19.0 AllPacket.lean with the matching toolchain."
fi
if [ "${1:-}" = --long ]; then
    tmp=$(mktemp -d)
    trap 'rm -f "$tmp/folds.csv" "$tmp/sizes.csv" "$tmp/delta.csv"; rmdir "$tmp"' EXIT
    python3 -B all-census.py > "$tmp/folds.csv"
    cmp "$tmp/folds.csv" all-census.csv
    echo "All four costs and independent replays match the 26 saved inputs."
    if [ -n "${2:-}" ]; then
        python3 -B all-bench.py "$2" > "$tmp/sizes.csv"
        python3 -B all-controls.py "$2" > "$tmp/delta.csv"
        cmp "$tmp/sizes.csv" all-bench.csv
        cmp "$tmp/delta.csv" all-delta.csv
        echo "Recorded archives match, including negative controls."
    fi
fi
