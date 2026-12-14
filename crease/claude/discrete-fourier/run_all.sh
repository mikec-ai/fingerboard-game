#!/bin/sh
# Runs every check; total time well under 5 minutes (about 25 s on the machine used). Output: results.txt
cd "$(dirname "$0")/tests" || exit 1
: > ../results.txt
for t in t1_defs t2_family t3_irrational t4_fpt t5_singer t6_primes t7_L2g t8_cruz t9_ruzsa_distinct; do
  python3 $t.py >> ../results.txt 2>&1 || { echo "FAILED: $t" >> ../results.txt; echo "FAILED: $t"; exit 1; }
done
echo "ALL CHECKS PASSED" >> ../results.txt
cat ../results.txt
