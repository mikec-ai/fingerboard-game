#!/bin/sh
set -eu
unset PYTHONOPTIMIZE
export PYTHONDONTWRITEBYTECODE=1
cd "$(dirname "$0")"
sh check-all.sh
for test in referee.py mixed-check.py cap-test.py cap-ap.py; do
    python3 -B "$test"
done
python3 -B load-check.py --controls-only
if command -v lean >/dev/null && command -v elan >/dev/null && elan toolchain list | grep -Fq 'leanprover/lean4:v4.19.0'; then
    lean +leanprover/lean4:v4.19.0 AllCost.lean
    lean +leanprover/lean4:v4.19.0 AllCostMass.lean
    echo "Lean 4.19.0 conditional cost and search arithmetic passed"
else
    echo "Skipped formal checks. Install Lean 4.19.0 for these proofs."
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 -B frontier.py "$tmp/report.html"
sh pairs/reproduce.sh check "$tmp/pairs"
if [ "${1:-}" = --long ]; then
    python3 -B cap-study.py > "$tmp/cap-results.csv"
    python3 -B load-check.py > "$tmp/load-check.csv"
    python3 -B load-check.py --stack > "$tmp/stack-check.csv"
    for f in cap-results.csv load-check.csv stack-check.csv; do
        cmp "$tmp/$f" "$f"
    done
    echo "Four policies, winning programs and stack alternatives reproduced."
fi
