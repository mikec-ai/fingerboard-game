#!/bin/sh
# Reproduces every computation quoted in the relu report.  About one minute; --long adds the
# all-words comparison for n = 10, 11 (about 15 minutes).
# Needs python3 with numpy and scipy, and ../../fold-compress (foldlib.py and data/F_carried_*.bin).
set -e
cd "$(dirname "$0")"
python3 dictionary.py 1500      # E1  fold <-> network dictionary against the independent fold referee
python3 convex.py 15            # E2/E3  convex targets: depth helps (Yarotsky); exhaustive minima
python3 weighted.py 13          # E4  F, F_P, F_W for M^n, n <= 13, with verified witnesses
python3 weighted.py words 9     # E4b all words n <= 9
python3 bound.py 300            # E5  Theorem P: numbers, and replay of its counting steps
python3 square.py               # E6  square wave in log n units; mass identity
if [ "$1" = "--long" ]; then python3 words_from.py 10; python3 words_from.py 11; fi
