"""Compare Study 024's executable budget with a two-level endpoint replay.

Run python3 -B crease/tradeoff/compare_lean.py --mathlib /path/to/mathlib4
or pass --built after setting LEAN_PATH to the build containing Budget.olean.
Only Lean invocation is shared with Study 023. No mask solver is imported.
"""

import argparse
from fractions import Fraction
from itertools import combinations, product
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from survival.compare_lean import evaluate

HARNESS = """
import Lean.Data.Json
import Budget
open Crease.Balance

def check (m code : ℕ) (probes : List (ℕ × ℕ)) : List Bool := by
  classical
  let s := Finset.univ.filter (fun i : Fin m => code.testBit i.val)
  if h : 2 ≤ m ∧ 0 < s.card then
    let mask : Mask := ⟨m, s.card, h.1, h.2, (s.orderEmbOfFin rfl).toEmbedding⟩
    exact probes.map fun (p, q) => budget mask p q
  else exact []

#eval do
  let raw ← IO.FS.readFile "cases.json"
  let cases : List (ℕ × ℕ × List (ℕ × ℕ)) ← IO.ofExcept (Lean.Json.parse raw >>= Lean.fromJson?)
  IO.println (Lean.toJson (cases.map fun (m, code, probes) => check m code probes)).compress
"""


def endpoints(m, digits):
    """Scale by m². Only endpoints in distinct final cells are combined.

    In three different root cells, each endpoint can be kept by choosing
    its own later rotations. In a repeated cell, the two chosen endpoints
    must coexist in a *single* rotated child row before choices separate.
    """
    rows = {tuple(sorted((d+s) % m for d in digits)) for s in range(m)}
    # Build lazily after testing the common case of three separate owners.
    for row in rows:
        for i, j, k in combinations(row, 3):
            for x, y, z in product(*[(m*d, m*(d+1)) for d in (i, j, k)]):
                if x < y < z:
                    yield x, y, z

    pairs = {(x, y) for row in rows for i, j in combinations(row, 2)
             for x in (i, i+1) for y in (j, j+1) if x < y}
    for row in rows:
        for i, j in combinations(row, 2):
            a, b = m*i, m*j
            for x, y in pairs:
                for end in (0, m):
                    if a+y < b+end:
                        yield a+x, a+y, b+end
                    if a+end < b+x:
                        yield a+end, b+x, b+y


def threshold(m, digits):
    """Smallest rating R = 1/(2ε) passing every replay, None for exact AP."""
    p = q = 1
    for x, y, z in endpoints(m, digits):
        defect = abs(x+z-2*y)
        if not defect:
            return None
        if (z-x)*q > p*defect:
            p, q = z-x, defect
    return Fraction(p, q)


def masks():
    for m in range(2, 12):
        for code in range(1, 1 << m):
            yield m, tuple(d for d in range(m) if code & (1 << d))
    # Three-owner extrema, including a tie at ε = 1/14 and a fractional R.
    yield 35, (0, 5, 14)
    yield 26, (0, 3, 11)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--mathlib', type=Path, help='built Mathlib 4.19.0 checkout')
    mode.add_argument('--built', action='store_true', help='use current Lean and LEAN_PATH')
    args = parser.parse_args()
    cases, expected = [], []
    finite = ties = accepted = 0
    for m, digits in masks():
        rating = threshold(m, digits)
        probes = {(0, 0), (7, 0), (1, 2), (1, 1), (7, 1), (14, 2), (11, 2), (100, 1)}
        if rating is not None:
            finite += 1
            ties += rating == 7
            accepted += rating <= 7
            p, q = rating.numerator, rating.denominator
            probes.update([(p, q), (2*p-1, 2*q), (2*p+1, 2*q)])
        probes = sorted(probes)
        cases.append((m, sum(1 << d for d in digits), probes))
        expected.append([bool(q and rating is not None and Fraction(p, q) >= rating)
                         for p, q in probes])

    with TemporaryDirectory(prefix='crease-budget-') as tmp:
        work = Path(tmp)
        (work / 'cases.json').write_text(json.dumps([(m, (code, probes)) for m, code, probes in cases]))
        actual = evaluate(work, args.mathlib, harness=HARNESS)
    for (m, code, probes), got, want in zip(cases, actual, expected, strict=True):
        for probe, result, target in zip(probes, got, want, strict=True):
            if result is not target:
                raise SystemExit(f'Base {m} mask {code:b} at {probe} gave {result}, expected {target}')
    print(f'Lean and endpoint replay agree on {sum(map(len, expected)):,} probes across '
          f'{len(cases):,} masks (all through base 11 and two larger triples).')
    print(f'{finite} finite thresholds. At ε = 1/14, {accepted} accepted including {ties} ties.')


if __name__ == '__main__':
    main()
