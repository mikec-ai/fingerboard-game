"""Check the spectral square results against a compiled, pinned mathlib."""
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse, os, re, shutil, subprocess

HERE = Path(__file__).resolve().parent
PIN = 'c44e0c8ee63ca166450922a373c7409c5d26b00b'
ORDER = 'PairCode Recognize Parameters Alphabet Delay Count Seeds Cut Overlap Rare Audit'.split()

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
        for name in ORDER:
            src = HERE/'lean'/(name+'.lean')
            shutil.copyfile(src,stage/src.name)
            out = read([lean,'-o',name+'.olean',src.name],stage,env)
            require(not re.search(r'warning:|error:|sorryAx',out),out)
            if name == 'Audit':
                require('Kernel replay passed for 10 modules' in out, out)
                print(out, flush=True)
        mutants = [
            ('PairCode','WrongSign','- t*C.h,','+ t*C.h,','ring failed'),
            ('Delay','Early','lag : ∀ n x y, Agree x y (n-1)',
              'lag : ∀ n x y, Agree x y n','type mismatch'),
            ('Rare','WrongFactor','ν univ * ν univ ≤ 2 *','ν univ * ν univ ≤ 1 *','type mismatch'),
        ]
        for module,name,old,new,msg in mutants:
            source = (stage/(module+'.lean')).read_text()
            require(source.count(old)==1,'Drift in '+module)
            (stage/(name+'.lean')).write_text(source.replace(old,new))
            fail = subprocess.run([lean,name+'.lean'],cwd=stage,env=env,text=True,
                                  stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
            require(fail.returncode and 'error:' in fail.stdout and msg in fail.stdout,
                    'Unexpected control output '+fail.stdout)
            print('Rejected mutation',name,flush=True)

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--mathlib',type=Path,required=True,help='compiled checkout, see README')
    rebuild(parser.parse_args().mathlib.resolve())
    for name in ('trellis','controls'):
        subprocess.run([os.sys.executable,str(HERE/'tests'/(name+'.py'))],check=True)
