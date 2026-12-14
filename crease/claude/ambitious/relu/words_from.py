"""Runs weighted.all_words for one n (heavy for n >= 10)."""
import sys, weighted
n = int(sys.argv[1]); gP, gW, gPW, ex, exPW = weighted.all_words(n)
print(f'n={n} words={2 ** (n - 1)} F_P<F: {gP}  F_W<F: {gW}  F_W<F_P: {gPW}  first F_P<F example (word,F,F_P,F_W): {ex}  first F_W<F_P example: {exPW}')
