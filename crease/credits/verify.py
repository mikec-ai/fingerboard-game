"""Rebuild Study 019 in isolation, audit its axioms, then replay Lean output."""
import argparse
from concurrent.futures import ThreadPoolExecutor, wait, FIRST_COMPLETED
from graphlib import TopologicalSorter
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory


HERE = Path(__file__).resolve().parent
PACKET = '345f0e377b729ca39ffd2ac99aefe4f2331d1237:crease/signals/AllPacket.lean'
PACKET_HASH = 'bba77fea85d9fec39d4dc4bdf8e641a28dd5b4482ec5b3a11a4a60dc8dde4efd'
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}
PRINTED = re.compile(r"^'[^\n]+' (?:does not depend on any axioms|depends on axioms:\s*\[([^]]*)\])", re.M)

# The same Lean routine as #print axioms, with one visited set shared by all
# imported theorem declarations. This includes private helper theorems.
AUDIT = """import Lean
import Lean.Replay
open Lean
run_cmd do
  let env ← getEnv
  let localModules : List String := [@MODULES@]
  let mut facts : Std.HashMap Name ConstantInfo := {}
  let mut skipped := 0
  let mut certs : Array Name := #[]
  for (m, data) in env.header.moduleNames.zip env.header.moduleData do
    unless localModules.contains m.toString do continue
    for info in data.constants do
      if info.isUnsafe || info.isPartial then
        skipped := skipped + 1
      else
        facts := facts.insert info.name info
      let .thmInfo _ := info | continue
      if info.isPartial || info.isUnsafe then throwError "unsafe theorem"
      certs := certs.push info.name
  let (_, state) := ((certs.forM CollectAxioms.collect).run env).run {}
  -- Recheck the safe declarations in an environment without our imports.
  let base ← Lean.importModules #[{module := `Init}, {module := `Std}] {}
  let verified ← Environment.replay facts base
  for name in certs do
    unless verified.contains name do throwError "missing theorem {name}"
  unless verified.contains `Crease.Credits.sharp_blank do throwError "missing final statement"
  logInfo m!"kernel replay {facts.size} safe declarations, omitted {skipped} code-generation declarations"
  logInfo m!"checked {certs.size} theorems: {state.axioms.qsort Name.lt |>.toList}"
"""


def sources():
    """Read the snapshot once, using the pinned packet or its offline copy."""
    root = HERE.parent
    packet = root / 'signals' / 'AllPacket.lean'
    data = packet.read_bytes() if packet.is_file() else subprocess.check_output(
        ['git', 'show', PACKET], cwd=HERE)
    if sha256(data).hexdigest() != PACKET_HASH:
        raise ValueError('AllPacket.lean differs from the pinned source')
    files = {'AllPacket': data}
    reset = ('Geometry', 'Counts', 'Potential', 'Scores', 'Full')
    paths = [root / 'reset' / (name + '.lean') for name in reset]
    paths += [root / 'referee' / 'Mass.lean', *sorted(HERE.glob('*.lean'))]
    for path in paths:
        if path.stem in files:
            raise ValueError(f'duplicate module {path.stem}')
        files[path.stem] = path.read_bytes()
    return files


def dependencies(source):
    # Each source uses ordinary, one-line module imports.
    return set(re.findall(r'^\s*import\s+(\S+)', source, re.M)) - {'Lean', 'Std', 'Init'}


def accepted(axioms):
    extra = {a.strip() for a in axioms.split(',') if a.strip()} - ALLOWED
    if extra:
        raise ValueError(f'unapproved axioms {sorted(extra)}')


def compile_all(files, run, jobs):
    graph = TopologicalSorter()
    for name, source in files.items():
        text = source.decode()
        if re.search(r'(?m)^\s*(?:(?:private|protected|unsafe)\s+)*axiom\s+', text):
            raise ValueError(f'axiom declaration in {name}')
        imports = dependencies(text)
        missing = imports - files.keys()
        if missing:
            raise ValueError(f'unknown imports in {name}: {sorted(missing)}')
        graph.add(name, *sorted(imports))
    graph.prepare()

    def compile_one(name):
        log = run(['-o', name + '.olean', name + '.lean'])
        printed = PRINTED.findall(log)
        expected = len(re.findall(rb'^\s*#print\s+axioms\s+', files[name], re.M))
        if len(printed) != expected:
            raise ValueError(f'{name}: {len(printed)} of {expected} axiom reports\n{log}')
        for result in printed:
            accepted(result)
        return log, len(printed)

    with ThreadPoolExecutor(max_workers=jobs) as pool:
        pending, logs, count = {}, {}, 0
        while graph.is_active():
            for name in graph.get_ready():
                pending[pool.submit(compile_one, name)] = name
            done, _ = wait(pending, return_when=FIRST_COMPLETED)
            for future in done:
                name = pending.pop(future)
                logs[name], n = future.result()
                count += n
                graph.done(name)
    if not count:
        raise ValueError('no axiom reports collected')
    return ''.join(f'--- {name} ---\n{logs[name]}' for name in sorted(logs)), count


def verify(args, work):
    lean = shutil.which(args.lean)
    if not lean:
        raise ValueError(f'{args.lean} not found, supply --lean or put Lean 4.19.0 on PATH')
    lean = os.path.abspath(lean)
    env = dict(os.environ, LEAN_PATH=str(work))
    env.pop('LEAN_SRC_PATH', None)

    def run(cmd, stdin=None):
        p = subprocess.run([lean, '-j2', *cmd], input=stdin, cwd=work, env=env,
                           text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if p.returncode or re.search(r"PANIC|\bsorry(?:Ax)?\b|\berror:", p.stdout):
            raise ValueError(f'Lean failed on {cmd}\n{p.stdout}')
        return p.stdout

    version = run(['--version']).strip()
    if 'version 4.19.0,' not in version:
        raise ValueError(f'expected Lean 4.19.0, found {version}')
    files = sources()
    for name, data in files.items():
        (work / (name + '.lean')).write_bytes(data)
    files.pop('Export')
    (work.parent / 'referee').mkdir()
    for path in (HERE / 'verify.py', HERE / 'check.py', HERE.parent / 'referee' / 'credit.py'):
        shutil.copyfile(path, work.parent / path.relative_to(HERE.parent))

    print(f'{version}\nBuilding {len(files)} modules in isolation', flush=True)
    build, printed = compile_all(files, run, args.jobs)
    names = sorted(files)
    audit = ''.join(f'import {name}\n' for name in names)
    audit += AUDIT.replace('[@MODULES@]', json.dumps(names))
    result = run(['--stdin'], audit)
    replayed = re.match(r'kernel replay (\d+) safe declarations, omitted (\d+) code-generation declarations\s+', result)
    if not replayed:
        raise ValueError(f'unexpected replay output\n{result[:800]}')
    found = re.fullmatch(r'checked ([1-9]\d*) theorems:\s*\[([^]]*)\]\s*', result[replayed.end():])
    if not found:
        raise ValueError(f'unexpected audit output\n{result}')
    accepted(found[2])
    print(f'{printed} explicit reports, {result.strip()}', flush=True)

    def check(arg):
        return subprocess.check_output([sys.executable, '-B', 'check.py', arg],
                                       cwd=work, text=True)

    cases = check('--cases')
    (work / 'cases.jsonl').write_text(cases)
    answers = run(['--run', 'Export.lean', 'cases.jsonl'])
    (work / 'answers.jsonl').write_text(answers)
    replay = check('answers.jsonl')
    print(replay, end='')
    if args.output:
        (work / 'build.log').write_text(version + '\n' + build + result)
        (work / 'check.log').write_text(replay)
        reports = ('build.log', 'check.log', 'cases.jsonl', 'answers.jsonl')
        paths = [*work.glob('*.lean'), *work.glob('*.py'), work.parent / 'referee' / 'credit.py']
        paths += [work / name for name in reports]
        summary = dict(lean=version, modules=len(files), printed=printed,
                       theorems=int(found[1]), replayed=int(replayed[1]),
                       omitted=int(replayed[2]), axioms=sorted(x.strip() for x in found[2].split(',')),
                       cases=len(cases.splitlines()),
                       sha256={p.name: sha256(p.read_bytes()).hexdigest() for p in paths})
        (work / 'audit.json').write_text(json.dumps(summary, sort_keys=True, indent=2) + '\n')
        args.output.mkdir(exist_ok=True, parents=True)
        for name in (*reports, 'audit.json'):
            shutil.copyfile(work / name, args.output / name)
        print(f'Reports in {args.output}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean', default='lean', help='Lean 4.19.0 executable')
    parser.add_argument('--jobs', choices=range(1, 5), type=int, default=3)
    parser.add_argument('--output', type=Path, help='save audit, logs and JSONL in this directory')
    args = parser.parse_args()
    with TemporaryDirectory(prefix='crease-019-') as tmp:
        work = Path(tmp) / 'credits'
        work.mkdir()
        verify(args, work)


if __name__ == '__main__':
    main()
