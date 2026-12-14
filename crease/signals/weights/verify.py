"""Rebuild the deterministic proof in an empty directory and exercise the controls."""
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse, os, re, shutil, subprocess, sys

HERE = Path(__file__).resolve().parent
PIN = 'c44e0c8ee63ca166450922a373c7409c5d26b00b'
ORDER = 'Mask Address Sphere Safety Histogram Projection Boundary Alphabet Growth Parameters Sizing Rotate Robust Paths MaskBridge Main TransferWeights SidonCore'.split()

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
    print(version, '\nmathlib', PIN, flush=True)
    lean = Path(read(['lake','env','lean','--print-prefix'],root,env))/'bin'/'lean'
    search = read(['lake','env','printenv','LEAN_PATH'],root,env)
    paths = [str((root/p).resolve()) for p in search.split(os.pathsep) if p]
    with TemporaryDirectory() as td:
        stage = Path(td)
        env.update(LEAN_PATH=os.pathsep.join([td]+paths), LEAN_NUM_THREADS='3')
        reports = set()
        for name in ORDER:
            src = HERE/'lean'/(name+'.lean')
            if name == 'Address' and not src.exists():
                src = HERE.parent/'avoidance'/'lean'/'Address.lean'
            if name == 'Mask' and not src.exists():
                src = HERE.parent/'validation'/'transfer'/'Mask.lean'
            shutil.copyfile(src,stage/src.name)
            out = read([lean,'-o',name+'.olean',src.name],stage,env)
            if out:
                print(out, flush=True)
            require(not re.search('warning:|error:|sorryAx', out), 'Unexpected compiler output')
            for ident, axioms in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]",out):
                require(set(axioms.split(', ')) <= {'propext','Classical.choice','Quot.sound'},ident)
                reports.add(ident)
        expected = set((HERE/'declarations.txt').read_text().splitlines())
        require(len(reports)==59 and reports==expected, 'Mismatched declarations '+str(reports^expected))
        require({'Weights.finite_weights','Weights.weights_transfer',
                 'Weights.stable_transfer','Weights.robust','SidonCore.sum_rigid'}<=reports, 'Missing final reports')
        original = (stage/'Projection.lean').read_text()
        weak = original.replace('δ / 4','δ / 2')
        require(weak != original,'Negative control did not apply')
        (stage/'Weaker.lean').write_text(weak)
        fail = subprocess.run([lean,'Weaker.lean'], cwd=stage, env=env, text=True,
                              stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        require(fail.returncode != 0 and 'error:' in fail.stdout and 'δ / 2' in fail.stdout,
                'Expected rejection at the unique-blocker proof\\n'+fail.stdout)
        print('59 axiom reports checked. Replacing the quarter-gap by a half-gap broke the proof.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--mathlib', type=Path, help='pinned mathlib checkout with compiled cache')
    args = parser.parse_args()
    for script in sorted((HERE/'tests').glob('*.py')):
        print('Running',script.name,flush=True)
        subprocess.run([sys.executable,'-B',script.name],cwd=script.parent,check=True)
    if args.mathlib:
        rebuild(args.mathlib.resolve())
    else:
        print('Finite tests only. Pass --mathlib PATH for the Lean build.')

if __name__=='__main__':
    main()
