#!/bin/sh
# Reproduces every computation quoted in the pfold report.
#   sh run.sh          a few minutes (A_3 exhaustive tables to n = 15)
#   sh run.sh --long   adds A_3 at n = 16, 17 (n = 17 needs ~130 MB and several minutes) and one larger periodic replay
# Needs: cc, python3 with numpy, and the exhaustive model-A tables of ../../fold-compress/data (sh ../../fold-compress/run.sh --long).
set -e
cd "$(dirname "$0")"
LONG=""; [ "$1" = "--long" ] && LONG="--long"
THREADS=${THREADS:-8}
mkdir -p data
echo "== exact F of named families, n <= 18 (model A tables) =="
python3 table_exact.py
echo "== Theorem P: periodic words, cyclic phases, replayed (carried) =="
python3 periodic.py $LONG
echo "== exact F of periodic words by period =="
python3 periodic_exact.py
echo "== full-coverage single phases =="
python3 onephase.py 15
echo "== Theorem B: accordion phases and Legendre Toeplitz words =="
python3 accordion.py
echo "== model A_3, exhaustive =="
cc -O2 -o exact_p exact_p.c -lpthread
MAXN=15; [ -n "$LONG" ] && MAXN=17
: > data/exact3.log
n=1
while [ $n -le $MAXN ]; do ./exact_p $n carried data/F3_carried_$n.bin $THREADS 3 >> data/exact3.log; n=$((n+1)); done
./exact_p 11 carried data/check_A.bin $THREADS 2 | python3 -c "
import sys, json
r = json.loads(sys.stdin.read()); ref = [json.loads(l) for l in open('../../fold-compress/data/exact.log')]
m = [x for x in ref if x['n'] == 11 and x['variant'] == 'carried'][0]
assert r['hist'] == m['hist']; print('exact_p with P = 2 reproduces the model-A histogram at n = 11')"
rm -f data/check_A.bin
./exact_p 9 carried data/F5_carried_9.bin $THREADS 5 > /dev/null
echo "== tables: cheapest words, A_3, m-sequences, linear complexity, Sturmian class runs =="
python3 tables.py
