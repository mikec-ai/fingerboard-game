"""Study 023. Compare Lean's executable decision with an independent endpoint oracle.

Run python3 -B crease/survival/compare_lean.py --mathlib /path/to/mathlib4
or pass --built with lean and the freshly compiled modules already on the paths.
This runtime comparison complements the separate kernel replay in balance/verify.py.
"""

import argparse
from itertools import combinations, product
import json
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

SOURCE = Path(__file__).resolve().parents[1] / 'balance'
HARNESS = """
import Lean.Data.Json
import Decision
import Gain
open Crease.Balance

def check (m code : ℕ) : Bool := by
  classical
  let s := Finset.univ.filter (fun i : Fin m => code.testBit i.val)
  if h : 2 ≤ m ∧ 0 < s.card then
    exact accepts ⟨m, s.card, h.1, h.2, (s.orderEmbOfFin rfl).toEmbedding⟩
  else exact false

def rows := ((List.range 16).drop 2).map fun m =>
  (m, ((List.range (2 ^ m)).drop 1).filter fun n => check m n)

def gainDigits := (List.finRange gainMask.K).map fun i => (gainMask.digit i).val
#eval IO.println (Lean.toJson (rows, (gainMask.M, gainDigits), accepts gainMask)).compress
"""


def rotations(m, digits):
    return {tuple(sorted((d+s) % m for d in digits)) for s in range(m)}


def has_endpoints(m, shifts):
    """Can we retain three equally spaced endpoints on the root grid?"""
    both = any(0 in row and m-1 in row for row in shifts)
    for row in shifts:
        points = sorted(set(row) | {d+1 for d in row})
        for x, y in combinations(points, 2):
            z = 2*y - x
            if z not in points:
                continue
            # Assign each endpoint to an incident occupied cell. Each
            # assignment with a repeat needs both extremes in one shift.
            choices = [[d for d in row if d <= p <= d+1] for p in (x, y, z)]
            if any(both or len(set(owners)) == 3 for owners in product(*choices)):
                return True
    return False


def expected(m):
    # The set of rotations is unchanged on a rotational orbit. Restore all
    # labels before comparing with the Lean output, including small orbits.
    seen, accepted = set(), set()
    for code in range(1, 1 << m):
        if code in seen:
            continue
        shifts = rotations(m, [d for d in range(m) if code & (1 << d)])
        orbit = {sum(1 << d for d in row) for row in shifts}
        seen.update(orbit)
        if not has_endpoints(m, shifts):
            accepted.update(orbit)
    return sorted(accepted)


def evaluate(work, mathlib, *, harness=HARNESS):
    """Compile local imports from the harness or use an existing Lean build."""
    env = os.environ.copy()
    lean = 'lean'
    if mathlib is not None:
        root = mathlib.resolve()
        for key in ('LEAN_PATH', 'LEAN_SRC_PATH', 'LEAN_SYSROOT'):
            env.pop(key, None)

        def lake(*args):
            return subprocess.check_output(['lake', 'env', *args], cwd=root, env=env,
                                           text=True).strip()

        lean = Path(lake('lean', '--print-prefix')) / 'bin' / 'lean'
        paths = lake('printenv', 'LEAN_PATH').split(os.pathsep)
        env['LEAN_PATH'] = os.pathsep.join([str(work), *(str((root/p).resolve()) for p in paths if p)])

    def run(*args, source=None):
        proc = subprocess.run([lean, '-j2', *args], cwd=work, env=env, input=source,
                              text=True, stdout=subprocess.PIPE)
        if proc.returncode:
            raise SystemExit(f'Lean failed on {args}\n{proc.stdout}')
        return proc.stdout

    if mathlib is not None:
        def build(name):
            output = work / (name + '.olean')
            src = SOURCE / (name + '.lean')
            if output.exists() or not src.is_file():
                return
            text = src.read_text()
            for dep in re.findall(r'(?m)^import (\w+)$', text):
                build(dep)
            (work / src.name).write_text(text)
            run('-o', output.name, src.name)

        for name in re.findall(r'(?m)^import (\w+)$', harness):
            build(name)
    return json.loads(run('--stdin', source=harness))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--mathlib', type=Path, help='built Mathlib 4.19.0 checkout')
    mode.add_argument('--built', action='store_true', help='use current Lean and LEAN_PATH')
    args = parser.parse_args()
    with TemporaryDirectory(prefix='crease-endpoints-') as tmp:
        rows, ((base, digits), gain) = evaluate(Path(tmp), args.mathlib)
    if [m for m, _ in rows] != list(range(2, 16)):
        raise SystemExit('Unexpected base coverage')
    total = safe = 0
    for m, found in rows:
        wanted = expected(m)
        if found != wanted:
            differing = sorted(set(found) ^ set(wanted))
            raise SystemExit(f'Base {m} differs at {differing[:5]} or in result ordering')
        safe += len(found)
        total += (1 << m)-1
    if not gain or has_endpoints(base, rotations(base, digits)):
        raise SystemExit('Failed gainMask replay')
    print(f'Lean and endpoint oracle agree on {total:,} masks through base 15, {safe} accepted.')
    print(f'Both accept gainMask at base {base} with digits {digits}.')


if __name__ == '__main__':
    main()
