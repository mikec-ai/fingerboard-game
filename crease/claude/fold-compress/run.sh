#!/bin/sh
# Reproduces every computation quoted in the fold-compress report.
#   sh run.sh           default, a few minutes: exact tables n <= 16 (both variants), all tests
#   sh run.sh --long    adds exact tables n = 17, 18 (18 needs ~0.5 GB and several minutes on 14 threads),
#                       the n = 20000 replay of the universal construction, larger separating words,
#                       and the cost-only run of the universal construction up to n = 4e6 (slow, ~10 min)
# Needs: cc, python3 with numpy, node (only for the cross-check against lead/reset-check.mjs).
set -e
cd "$(dirname "$0")"
LONG=""; [ "$1" = "--long" ] && LONG="--long"
THREADS=${THREADS:-8}
mkdir -p data
cc -O2 -o exact exact.c -lpthread
MAXN=16; [ -n "$LONG" ] && MAXN=18
: > data/exact.log
n=1
while [ $n -le $MAXN ]; do
  ./exact $n carried data/F_carried_$n.bin $THREADS >> data/exact.log
  ./exact $n strict  data/F_strict_$n.bin  $THREADS >> data/exact.log
  n=$((n+1))
done
echo "== exact tables written (data/exact.log) =="
echo "== cross-check with the lead reviewer's independent full-line search (uniform word, n <= 11) =="
node ../lead/reset-check.mjs 11 | python3 -c "
import sys, json
mine = {}
for line in open('data/exact.log'):
    r = json.loads(line)
    if r['variant'] == 'carried': mine[r['n']] = r
for line in sys.stdin:
    r = json.loads(line); m = mine[r['n']]
    assert r['optimum'] == m['uniform'] and r['phases'] == m['hingeSequences'], (r, m)
print('uniform optimum and number of legal hinge sequences agree for n = 1..11')
exp = [1,2,3,4,5,6,6,7,8,9,9,10,10]
assert [mine[i+1]['uniform'] for i in range(13)] == exp; print('uniform optima n = 1..13:', exp)
"
echo "== building blocks (Lemmas 1, 3, 4, cups-and-caps) =="
python3 test_lib.py
echo "== universal construction, replayed =="
python3 test_universal.py $LONG
echo "== separating family (Theorem 5) =="
python3 separate.py $LONG
echo "== exhaustive tables against compression measures =="
python3 analyze.py 13
if [ -n "$LONG" ]; then echo "== universal construction, cost only, large n =="; python3 universal_cost.py $LONG; fi
