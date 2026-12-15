"""Rebuild the moment and displacement lemmas in an empty directory and exercise the controls."""
from pathlib import Path
from hashlib import sha256
from tempfile import TemporaryDirectory
import argparse, os, re, shutil, subprocess, sys

HERE = Path(__file__).resolve().parent
PIN = 'c44e0c8ee63ca166450922a373c7409c5d26b00b'
ORDER = ["Moment", "Drift", "Target241", "Compare"]

def require(condition, message):
    if not condition:
        raise SystemExit(message)

def read(args, cwd, env):
    return subprocess.check_output(args, cwd=cwd, env=env, text=True).strip()

def rebuild(root):
    env = os.environ.copy()
    for key in ('LEAN_PATH', 'LEAN_SRC_PATH', 'LEAN_SYSROOT'):
        env.pop(key, None)
    require(read(['git','rev-parse','HEAD'],root,env)==PIN, 'Unexpected mathlib revision')
    require(not read(['git','status','--porcelain','--untracked-files=no'],root,env),
            'Tracked mathlib files differ from the pin')
    version = read(['lake','env','lean','--version'], root, env)
    require('version 4.19.0,' in version, version)
    print(version + '\nmathlib', PIN, flush=True)
    lean = Path(read(['lake','env','lean','--print-prefix'],root,env))/'bin'/'lean'
    search = read(['lake','env','printenv','LEAN_PATH'],root,env)
    paths = [str((root/p).resolve()) for p in search.split(os.pathsep) if p]
    with TemporaryDirectory() as td:
        stage = Path(td)
        env.update(LEAN_PATH=os.pathsep.join([td]+paths), LEAN_NUM_THREADS='3')
        reports = set()
        for name in ORDER:
            src = HERE/'lean'/(name+'.lean')
            shutil.copyfile(src,stage/src.name)
            out = read([lean,'-o',name+'.olean',src.name],stage,env)
            if out:
                print(out, flush=True)
            require(not re.search('warning:|error:|sorryAx', out), 'Unexpected compiler output')
            for ident, axioms in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]",out):
                require(set(axioms.split(', ')) <= {'propext','Classical.choice','Quot.sound'},ident)
                reports.add(ident)
        expected = set((HERE/'declarations.txt').read_text().splitlines())
        require(expected==reports,"Unexpected declarations "+str(reports^expected))
        require({"SidonMoment.frequency_union","SidonDrift.off_difference","OMA.R_Erdos241_erdos_241_R3_H4_R1.h2_iff_withDrift"}<=reports, "Missing endpoint")
        print(f"{len(reports)} reports verified against the allowlist.")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--mathlib', type=Path, help='pinned mathlib checkout with compiled cache')
    args = parser.parse_args()
    target = (HERE/'lean'/'Target241.lean').read_text().split('def H2 : Prop :=')[1].split('end OMA.')[0].strip()
    require(sha256(target.encode()).hexdigest() ==
            '3a314092ee6d5faee8ac6ae6049b3c76226201d2ba8bd1183309ecbac3836322',
            'H2 differs from the 15 December 2026 Left to Solve text')
    compare = (HERE/'lean'/'Compare.lean').read_text().split('def H2withDrift : Prop :=')[1].split('theorem h2_iff')[0]
    start = compare.index('        (∀ t : ℤ, t ∉')
    stop = compare.index('        (B.card : ℝ) ≤', start)
    require((compare[:start]+compare[stop:]).strip()==target, 'Comparison changed another hypothesis')
    print('H2 text matches the snapshot. Comparison adds one premise.')
    for script in sorted((HERE/'tests').glob('*.py')):
        print('Running',script.name,flush=True)
        subprocess.run([sys.executable,'-B',script.name],cwd=script.parent,check=True)
    if args.mathlib:
        rebuild(args.mathlib.resolve())
    else:
        print('Finite tests only. Pass --mathlib PATH for the Lean build.')

if __name__=='__main__':
    main()
