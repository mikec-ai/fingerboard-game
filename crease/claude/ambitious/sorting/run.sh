#!/bin/sh
# Replays every computation quoted in the sorting-network track.  About 3 minutes on a laptop.
set -e
cd "$(dirname "$0")"
B=$(mktemp -d)
NP=${NP:-8}
cc -O2 -o "$B/shuffle_min" shuffle_min.c
cc -O2 -o "$B/psmeasure" psmeasure.c
cc -O2 -o "$B/shuffle_bfs" shuffle_bfs.c
echo "== 1. abstract round games (fold game = Potential.Phase, merge game, (cap,lam) game)"
python3 game.py
echo "== 2. minimum depth of shuffle-based sorting networks, exhaustive"
"$B/shuffle_min" 1 1 1 1
"$B/shuffle_min" 2 2 1 $NP
"$B/shuffle_min" 2 3 2 $NP | tee "$B/w4"
"$B/shuffle_min" 3 6 4 $NP
"$B/shuffle_min" 3 7 4 $NP | tee "$B/w8"
echo "== 2b. cross-check without the level-1 reduction and without the last-level criterion (plain BFS, depth <= 4)"
"$B/shuffle_bfs" 2 4
"$B/shuffle_bfs" 3 4
echo "== 3. Plaxton-Suel special-set size A_t along the witnesses (and independent check on all n! inputs)"
"$B/psmeasure" profile 2 $(sed -n 's/^WITNESS.*: //p' "$B/w4")
"$B/psmeasure" profile 3 $(sed -n 's/^WITNESS.*: //p' "$B/w8")
echo "== 4. one shuffle block: is A >= n/2 forced?  (n = 4: yes.  n = 8: NO, minimum is 3)"
"$B/psmeasure" block 2
"$B/psmeasure" block 3
"$B/psmeasure" profile 3 ++++ -+-+ +000
rm -rf "$B"
