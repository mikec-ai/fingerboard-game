#!/bin/sh
# Reproduces every computation quoted in the circuits report.  About 1-2 minutes.
#   sh run.sh          default
#   sh run.sh --long   adds n = 10^6 in the relaxed game
# Needs python3 with numpy and the exhaustive tables in ../../fold-compress/data (sh ../../fold-compress/run.sh --long).
set -e
cd "$(dirname "$0")"
echo "== E1 fold complexity = minimum fold-network size (all words, n <= 12, both tip rules) =="
python3 equiv.py 12
echo "== E2 window lemma (single chain) and failure of the additive Nechiporuk form =="
python3 windows.py 12
echo "== E3 relaxed game: barrier for potential arguments =="
python3 relaxed.py $1
echo "== E4 explicit words and doubling in the exhaustive tables =="
python3 explicit.py
echo "== E5 mass production by reflection (Lemma U) =="
python3 uhlig.py
