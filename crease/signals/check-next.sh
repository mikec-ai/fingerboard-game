#!/bin/sh
set -eu
unset PYTHONOPTIMIZE
export PYTHONDONTWRITEBYTECODE=1
cd "$(dirname "$0")"
for f in challenge.py entropy-test.py entropy-tiles-test.py challenge-tiles.py strictfit-check.py inverse.py cadence/check.py; do
    python3 -B "$f"
done
if [ "${1:-}" = --long ]; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    python3 -B strictfit-check.py --full > "$tmp/full"
    python3 -B strictfit-check.py --stacks > "$tmp/stack"
    cmp "$tmp/full" strictfit.csv
    cmp "$tmp/stack" strictfit-stacks.csv
    sh pairs/reproduce.sh check "$tmp/legacy"
    echo "All new and earlier benchmark tables reproduced from plans or stored scores."
fi
