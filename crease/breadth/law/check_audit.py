"""Check source hashes and rejection paths. This does not replace kernel replay."""
import importlib.util
import json
import re
import sys
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
DRIVER = HERE.parents[1] / 'entropy' / 'verify.py'
spec = importlib.util.spec_from_file_location('entropy_verify', DRIVER)
verify = importlib.util.module_from_spec(spec)
spec.loader.exec_module(verify)


def rejects(action, reason):
    try:
        action()
    except ValueError as err:
        if reason in str(err):
            return
        raise
    raise ValueError('incorrectly accepted ' + reason)


def check(manifest):
    credits, files, _, math = verify.snapshot(True)
    files['Architecture'] = (HERE.parent / 'Architecture.lean').read_bytes()
    verify.add_layer(files, HERE)
    actual = verify.hashes(files)
    actual['credits/verify.py'] = verify.DRIVER_HASH
    actual['entropy/verify.py'] = sha256(DRIVER.read_bytes()).hexdigest()
    audited = {name: h for name, h in manifest['sha256'].items()
               if name not in {'build.log', 'replay.lean'}}
    if actual != audited:
        raise ValueError('source mismatch ' + str(set(actual.items()) ^ set(audited.items())))
    required = re.findall(r'--require (\S+)', (HERE / 'verify.sh').read_text())
    if manifest['required'] != required or len(required) < 30:
        raise ValueError('incorrect theorem list')
    if manifest['modules'] != len(files) or manifest['mathlib'] != verify.MATHLIB or not math:
        raise ValueError('unexpected dependency manifest')
    credits.accepted(','.join(manifest['axioms']))


def controls():
    credits, _, _, _ = verify.snapshot(False)
    with TemporaryDirectory() as tmp:
        layer = Path(tmp)
        path = layer / 'Test.lean'
        for body in ('theorem bad : True := by native_decide', 'unsafe def bad := 0',
                     '#eval 2', 'run_cmd pure ()'):
            path.write_text(body)
            rejects(lambda: verify.add_layer({}, layer), 'unsupported executable')
    rejects(lambda: credits.compile_all({'Test': b'axiom bad : False'}, None, 1),
            'axiom declaration')
    rejects(lambda: credits.accepted('propext,sorryAx'), 'unapproved axioms')
    print('Six deliberate source and trust violations rejected.')


if __name__ == '__main__':
    controls()
    if sys.argv[1:] != ['--controls']:
        data = json.loads((Path(sys.argv[1]) if sys.argv[1:] else HERE / 'audit.json').read_text())
        check(data)
        print(f"All {data['modules']} module hashes and the required theorem list match.")
        data['sha256']['SourceSeam.lean'] = '0' * 64
        rejects(lambda: check(data), 'source mismatch')
        print('Deliberately corrupted hash rejected.')
