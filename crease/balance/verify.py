"""Rebuild the Crease Fourier proofs with Lean and Mathlib v4.19.0 and replay local proofs.

Run python3 -B verify.py --mathlib /path/to/mathlib4 --require Namespace.theorem
Repeat --require for additional checkpoints. The pinned external build is trusted.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from graphlib import TopologicalSorter
import json
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

PIN = 'c44e0c8ee63ca166450922a373c7409c5d26b00b'

# Restrict the second kernel environment to actual external imports. Walk
# dependencies of all safe constants, including unprinted and private lemmas.
AUDIT = """
import Lean
import Lean.Replay
open Lean
run_cmd do
  let env ← getEnv
  let modules : List String := @MODULES@
  let required : List String := @REQUIRED@
  let mut deps : Array Name := #[`Init]
  let mut facts : Std.HashMap Name ConstantInfo := {}
  let mut names : Array Name := #[]
  let mut proofs : Array String := #[]
  let mut seen := 0
  for (m, data) in env.header.moduleNames.zip env.header.moduleData do
    unless modules.contains m.toString do continue
    seen := seen + 1
    for imp in data.imports do
      let d := imp.module
      if modules.contains d.toString || deps.contains d then continue
      unless d == `Std || d.getRoot == `Mathlib do throwError "unexpected import {d}"
      deps := deps.push d
    for info in data.constants do
      if let .axiomInfo _ := info then throwError "local axiom {info.name}"
      if info.isUnsafe || info.isPartial then
        if let .thmInfo _ := info then throwError "unsafe theorem {info.name}"
        continue
      if let some old := facts[info.name]? then
        -- Two importers can independently generate the same equation lemma.
        let .thmInfo _ := info | throwError "duplicate declaration {info.name}"
        let .thmInfo _ := old | throwError "conflicting kind {info.name}"
        unless old.levelParams == info.levelParams && old.type == info.type &&
            old.value? == info.value? do throwError "conflicting entries {info.name}"
        continue
      names := names.push info.name
      facts := facts.insert info.name info
      if let .thmInfo _ := info then proofs := proofs.push info.name.toString
  unless seen == modules.length && !proofs.isEmpty do throwError "missing local proofs"
  for name in required do
    unless proofs.contains name do throwError "missing local theorem {name}"
  let (_, check) := ((names.forM CollectAxioms.collect).run env).run {}
  for ax in check.axioms do
    unless #[`propext, `Classical.choice, `Quot.sound].contains ax do
      throwError "unexpected axiom {ax}"
  let base ← Lean.importModules (deps.map fun m => { module := m }) {}
  for m in base.header.moduleNames do
    if modules.contains m.toString then throwError "local module in replay base {m}"
  let checked ← Environment.replay facts base
  for n in names do
    if base.contains n || !checked.contains n then throwError "replay failed for {n}"
  logInfo m!"Replayed {names.size} safe declarations including {proofs.size} theorems. Axioms {check.axioms.qsort Name.lt}"
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--mathlib', required=True, type=Path)
    parser.add_argument('--require', action='append', default=[])
    parser.add_argument('--jobs', type=int, default=1, help='concurrent Lean builds, two threads each')
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error('--jobs must be positive')
    root = args.mathlib.resolve()
    env = {k: v for k, v in os.environ.items() if k not in ('LEAN_PATH', 'LEAN_SRC_PATH', 'LEAN_SYSROOT')}

    def read(*cmd):
        return subprocess.check_output(cmd, cwd=root, env=env, text=True).strip()

    if read('git', 'rev-parse', 'HEAD') != PIN or read('git', 'status', '--porcelain', '-uno'):
        raise SystemExit('Expected a clean Mathlib v4.19.0 checkout')
    lean = Path(read('lake', 'env', 'lean', '--print-prefix')) / 'bin' / 'lean'
    version = read(lean, '--version')
    if 'version 4.19.0,' not in version:
        raise SystemExit(f'Expected Lean 4.19.0, found {version}')
    paths = read('lake', 'env', 'printenv', 'LEAN_PATH').split(os.pathsep)
    files = {p.stem: p.read_text() for p in sorted(Path(__file__).resolve().parent.glob('*.lean'))}
    graph = TopologicalSorter()
    for name, source in files.items():
        if not re.fullmatch('[A-Za-z][A-Za-z0-9_]*', name) or name in {'Lean', 'Std', 'Init', 'Mathlib'}:
            raise SystemExit(f'Invalid local module {name}')
        if re.search(r'\b(?:unsafe|partial)\s+(?:def|instance|theorem|opaque)\b|'
                     r'\b(?:native_decide|implemented_by|extern|run_cmd)\b|#eval', source):
            raise SystemExit(f'Unsupported executable code in {name}')
        imports = re.findall(r'(?m)^[ \t]*import[ \t]+(\S+)', source)
        graph.add(name, *(m for m in imports if m in files))
    print(version, 'Mathlib', PIN, flush=True)
    with TemporaryDirectory(prefix='crease-balance-') as tmp:
        env['LEAN_PATH'] = os.pathsep.join([tmp, *(str((root / p).resolve()) for p in paths if p)])

        def run(*cmd, source=None):
            proc = subprocess.run([lean, '-j2', *cmd], cwd=tmp, env=env, input=source, text=True,
                                  stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            if proc.returncode or re.search(r'PANIC|\bsorry(?:Ax)?\b|\berror:', proc.stdout):
                raise SystemExit(f'Lean rejected {cmd}\n{proc.stdout}')
            return proc.stdout

        def build(name):
            (Path(tmp) / (name + '.lean')).write_text(files[name])
            return run('-o', name + '.olean', name + '.lean').strip()

        # Only independent modules share a build batch. Keep log order stable
        # and retain a single fresh replay of the entire declaration inventory.
        graph.prepare()
        with ThreadPoolExecutor(max_workers=args.jobs) as pool:
            while graph.is_active():
                batch = graph.get_ready()
                for name, report in zip(batch, pool.map(build, batch)):
                    print(name, report, flush=True)
                graph.done(*batch)
        imports = ''.join(f'import {name}\n' for name in files)
        audit = AUDIT.replace('@MODULES@', json.dumps(list(files))).replace(
            '@REQUIRED@', json.dumps(args.require, ensure_ascii=False))
        result = run('--stdin', source=imports + audit)
        if not result.startswith('Replayed '):
            raise SystemExit(f'Missing replay report\n{result}')
        print(result.strip())
        print('Checked', len(files), 'modules. Required theorems', args.require)


if __name__ == '__main__':
    main()
