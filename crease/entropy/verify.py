"""Clean Lean 4.19 build and axiom audit of the Study 020 proof.

Run python3 -B crease/entropy/verify.py --output /tmp/entropy-std
Optionally repeat --require Namespace.theorem to enforce named checkpoints.
Use the new directory on LEAN_PATH for downstream imports. Add --mathlib
/path/to/built/mathlib4 to include mathlib/*.lean. Replay all safe local
declarations. The external library build is trusted.
"""
import argparse
from hashlib import sha256
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory


HERE = Path(__file__).resolve().parent
# Study 019 at 0db6b732ba4fa55b91a4c22a721e1abe53f18136. Its source loader
# also checks the earlier AllPacket dependency (or the offline release copy).
DRIVER = HERE.parent / 'credits' / 'verify.py'
DRIVER_HASH = '018c4d0835153466647c8b8a0e6995ddd766fc0686e047669baf416a6a63eb55'
PROOFS_HASH = 'd83ce29bc67b0bf5edfb84094dae19cfbc65098aafb9d7526a540ffb2f8698e6'
MATHLIB = 'c44e0c8ee63ca166450922a373c7409c5d26b00b'  # v4.19.0


def hashes(files):
    return {name + '.lean': sha256(data).hexdigest() for name, data in files.items()}


def snapshot(include_math):
    if sha256(DRIVER.read_bytes()).hexdigest() != DRIVER_HASH:
        raise ValueError('unexpected Study 019 verifier')
    spec = importlib.util.spec_from_file_location('credits_verify', DRIVER)
    credits = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(credits)
    files = credits.sources()
    del files['Export']  # separate executable, not a proof module
    if sha256(json.dumps(hashes(files), sort_keys=True).encode()).hexdigest() != PROOFS_HASH:
        raise ValueError('unexpected Study 019 proof sources')

    std = add_layer(files, HERE)
    math = add_layer(files, HERE / 'mathlib') if include_math else []
    return credits, files, std, math


def add_layer(files, directory):
    modules = []
    for path in sorted(directory.glob('*.lean')):
        name = path.stem
        reserved = {'Lean', 'Init', 'Std', 'Mathlib', 'replay'}
        if not re.fullmatch('[A-Za-z][A-Za-z0-9_]*', name) or name in files or name in reserved:
            raise ValueError(f'invalid or duplicate module {name}')
        source = path.read_bytes()
        if re.search(rb'\b(?:unsafe|partial)\s+(?:def|instance|theorem|opaque)\b|'
                     rb'\b(?:native_decide|implemented_by|extern|run_cmd)\b|#eval', source):
            raise ValueError(f'unsupported executable or unsafe code in {name}')
        files[name] = source
        modules.append(name)
    if not modules:
        raise ValueError(f'no project modules in {directory}')
    return modules


def mathlib_path(root, lean):
    """Get dependency paths from the pinned Lake project, ignoring local overrides."""
    root = root.resolve()
    git = ['git', '-C', root]
    if subprocess.check_output([*git, 'rev-parse', 'HEAD'], text=True).strip() != MATHLIB:
        raise ValueError('expected a Mathlib v4.19.0 checkout')
    subprocess.run([*git, 'diff', '--quiet', 'HEAD', '--'], check=True)
    env = dict(os.environ)
    for name in ('LEAN_PATH', 'LEAN_SRC_PATH'):
        env.pop(name, None)
    path = subprocess.check_output([Path(lean).with_name('lake'), 'env', 'printenv', 'LEAN_PATH'],
                                   text=True, cwd=root, env=env)
    return [str((root / p).resolve()) for p in path.strip().split(os.pathsep) if p]


# Continue Study 019's run_cmd. Count new theorem declarations separately.
# Walk every safe constant too, including definitions no theorem currently uses.
CHECK_LOCAL = """
  let finite : List String := @FINITE@
  let math : List String := @MATH@
  let required : List String := @REQUIRED@
  let mut localThms : Array String := #[]
  let mut mathThms := 0
  -- Lean can generate the same equation lemma independently in several
  -- Std modules. The pinned finite verifier replays by name. Verify that
  -- each repeated entry really has the same proposition and proof term.
  let mut finiteNames : Std.HashMap Name ConstantInfo := {}
  let mut repeats := 0
  let mut roots := facts.toList.map Prod.fst
  for (m, data) in env.header.moduleNames.zip env.header.moduleData do
    let external := math.contains m.toString
    unless external || localModules.contains m.toString do continue
    for info in data.constants do
      if info.isPartial || info.isUnsafe then continue
      if external then
        roots := info.name :: roots
      else
        if let some other := finiteNames[info.name]? then
          let .thmInfo _ := info | throwError "duplicate non-theorem {info.name}"
          let .thmInfo _ := other | throwError "inconsistent kind for {info.name}"
          unless info.levelParams == other.levelParams && info.type == other.type &&
              info.value? == other.value? do throwError "conflicting finite fact {info.name}"
          repeats := repeats + 1
          continue
        finiteNames := finiteNames.insert info.name info
        unless finite.contains m.toString do continue
      if let .thmInfo _ := info then
        localThms := localThms.push info.name.toString
        if external then mathThms := mathThms + 1
  if localThms.size == mathThms then throwError "no new Std theorems"
  unless math.isEmpty || mathThms > 0 do throwError "no new Mathlib theorems"
  for name in required do
    unless localThms.contains name do throwError "missing Study 020 theorem {name}"
  let (_, allDeps) := ((roots.forM CollectAxioms.collect).run env).run state
  logInfo m!"Study 020 {localThms.size-mathThms} Std, {mathThms} Mathlib theorems"
  logInfo m!"identical repeated Std theorem entries {repeats}"
  logInfo m!"combined dependencies {allDeps.axioms.qsort Name.lt |>.toList}"
"""


# The finite replay above cannot use any Mathlib fact. For the second pass,
# get the direct external imports from the compiled project modules themselves.
# No local .olean is imported into the fresh base, even for the finite layer.
REPLAY_MATH = """
  let mut deps : Array Name := #[]
  let mut mathFacts : Std.HashMap Name ConstantInfo := {}
  let mut omitted := 0
  let mut seen := 0
  for (m, data) in env.header.moduleNames.zip env.header.moduleData do
    unless math.contains m.toString do continue
    seen := seen + 1
    for imp in data.imports do
      let d := imp.module
      if d == `Init || d == `Std || localModules.contains d.toString ||
          math.contains d.toString then continue
      unless d.getRoot == `Mathlib do throwError "unexpected external import {d}"
      unless deps.contains d do deps := deps.push d
    for info in data.constants do
      if info.isPartial || info.isUnsafe then
        if let .thmInfo _ := info then throwError "unsafe theorem {info.name}"
        omitted := omitted + 1
        continue
      if let .axiomInfo _ := info then throwError "local axiom {info.name}"
      if facts.contains info.name || mathFacts.contains info.name then
        throwError "duplicate local declaration {info.name}"
      mathFacts := mathFacts.insert info.name info
  unless seen == math.length && !deps.isEmpty do throwError "missing Mathlib inputs"
  let imports : Array Import := (#[`Init, `Std] ++ deps).map fun m => {module := m}
  let clean ← Lean.importModules imports {}
  for m in clean.header.moduleNames do
    if localModules.contains m.toString || math.contains m.toString then
      throwError "local module leaked into Mathlib base {m}"
  let checkedStd ← Environment.replay facts clean
  for name in mathFacts.keys do
    if checkedStd.contains name then throwError "preloaded declaration {name}"
  let checkedAll ← Environment.replay mathFacts checkedStd
  -- Compare to the independent list used by the axiom walk.
  for name in roots do
    unless checkedAll.contains name do throwError "missing replayed declaration {name}"
  logInfo m!"Mathlib layer replay {mathFacts.size} safe declarations, omitted {omitted} code-generation declarations"
  logInfo m!"Mathlib roots {String.intercalate \", \" ((deps.qsort Name.lt).toList.map Name.toString)}"
"""


def audit_source(credits, files, std, math, required):
    audit = ''.join(f'import {name}\n' for name in sorted(files))
    audit += credits.AUDIT.replace('[@MODULES@]', json.dumps(sorted(files.keys() - set(math))))
    audit += CHECK_LOCAL.replace('@FINITE@', json.dumps(std)).replace(
        '@MATH@', json.dumps(math)).replace('@REQUIRED@', json.dumps(required, ensure_ascii=False))
    return audit + (REPLAY_MATH if math else '')


def parse_audit(credits, result, math):
    """Require both passes in combined mode. Report each declaration once."""
    match = re.fullmatch(
        r'kernel replay (\d+) safe declarations, omitted (\d+) code-generation declarations\s+'
        r'checked (\d+) theorems:\s*\[([^]]*)\]\s+'
        r'Study 020 (\d+) Std, (\d+) Mathlib theorems\s+'
        r'identical repeated Std theorem entries (\d+)\s+'
        r'combined dependencies\s*\[([^]]*)\]\s*'
        + (r'Mathlib layer replay ([1-9]\d*) safe declarations, omitted (\d+) code-generation declarations\s+'
           r'Mathlib roots ([^\n]+)\s*' if math else ''), result)
    if not match:
        raise ValueError(f'unexpected audit output\n{result}')
    credits.accepted(match[4])
    credits.accepted(match[8])
    replay_math, omit_math = (int(match[9]), int(match[10])) if math else (0, 0)
    if bool(math) != bool(int(match[6])) or replay_math < int(match[6]):
        raise ValueError('inconsistent count of Mathlib declarations')
    return dict(replayed=int(match[1]) + replay_math, omitted=int(match[2]) + omit_math,
                replayedTheorems=int(match[3]) - int(match[7]) + int(match[6]),
                repeatedStdTheoremEntries=int(match[7]),
                stdTheorems020=int(match[5]), mathlibTheorems020=int(match[6]),
                mathlibReplayed020=replay_math, mathlibOmitted020=omit_math,
                mathlibRoots=match[11].split(', ') if math else [],
                axioms=sorted(x.strip() for x in match[8].split(',')))


def verify(args, work):
    credits, files, std, math = snapshot(bool(args.mathlib))
    lean = shutil.which(args.lean)
    if not lean:
        raise ValueError('put Lean 4.19.0 on PATH or use --lean')
    lean = os.path.abspath(lean)
    env = dict(os.environ, LEAN_PATH=str(work))
    env.pop('LEAN_SRC_PATH', None)
    extra = mathlib_path(args.mathlib, lean) if math else []
    math_env = dict(env, LEAN_PATH=os.pathsep.join([str(work), *extra]))

    def run(cmd, stdin=None):
        with_math = stdin is not None or Path(cmd[-1]).stem in math
        proc = subprocess.run([lean, '-j2', *cmd], cwd=work, env=math_env if with_math else env,
                              input=stdin,
                              text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if proc.returncode or re.search(r'PANIC|\bsorry(?:Ax)?\b|\berror:', proc.stdout):
            raise ValueError(f'Lean failed on {cmd}\n{proc.stdout}')
        return proc.stdout

    version = run(['--version']).strip()
    if 'version 4.19.0,' not in version:
        raise ValueError(f'expected Lean 4.19.0, found {version}')
    for name, data in files.items():
        (work / (name + '.lean')).write_bytes(data)

    print(f'{version}\nBuilding {len(files)} modules. Study 020 Std {std}, Mathlib {math}', flush=True)
    # Only the scheduling graph omits external imports. Lean sees the exact
    # source snapshot on disk, with Mathlib available only to its own layer.
    graph = files.copy()
    for name in math:
        graph[name] = re.sub(rb'(?m)^\s*import\s+Mathlib\b.*$', b'', files[name])
    for name in std:
        if credits.dependencies(files[name].decode()).intersection(math):
            raise ValueError(f'{name} imports a Mathlib-dependent module')
    logs, printed = credits.compile_all(graph, run, args.jobs)
    audit = audit_source(credits, files, std, math, args.require)
    result = run(['--stdin'], audit)
    counts = parse_audit(credits, result, math)
    print(f'{printed} explicit reports, {result.strip()}')

    if args.output:
        log = version + '\n' + logs + result
        manifest = dict(lean=version, modules=len(files), printed=printed,
                        std020=std, required=args.require, **counts,
                        mathlib=MATHLIB if math else None, mathlib020=math,
                        sha256={**hashes(files), 'credits/verify.py': DRIVER_HASH,
                                'entropy/verify.py': sha256(Path(__file__).read_bytes()).hexdigest(),
                                'build.log': sha256(log.encode()).hexdigest(),
                                'replay.lean': sha256(audit.encode()).hexdigest()})
        args.output.mkdir(parents=True, exist_ok=False)
        for name in sorted(files):
            shutil.copyfile(work / (name + '.olean'), args.output / (name + '.olean'))
        (args.output / 'replay.lean').write_text(audit)
        (args.output / 'build.log').write_text(log)
        (args.output / 'audit.json').write_text(json.dumps(manifest, sort_keys=True, indent=2) + '\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean', default='lean')
    parser.add_argument('--jobs', type=int, choices=range(1, 5), default=3)
    parser.add_argument('--mathlib', type=Path, help='include Mathlib modules with this v4.19.0 checkout')
    parser.add_argument('--require', action='append', default=[], help='required new theorem name')
    parser.add_argument('--output', type=Path, help='new directory for audited imports and logs')
    args = parser.parse_args()
    if args.output and args.output.exists():
        parser.error('--output requires a new directory')
    with TemporaryDirectory(prefix='crease-020-') as temp:
        verify(args, Path(temp))


if __name__ == '__main__':
    main()
