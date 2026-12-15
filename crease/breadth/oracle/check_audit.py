"""Check the oracle manifest, driver and failure paths. Use verify.sh for kernel replay."""
import argparse
from hashlib import sha256
import importlib.util
import json
from pathlib import Path
import re
import shutil

HERE = Path(__file__).resolve().parent
LAW = HERE.parent / 'law'
ROOT = HERE.parents[1]
# The previous verification campaign is a read-only dependency.
BASE = {
    'check_audit.py': '1c5aed8e6697db579455f3ae151f7952cb7fd221a25331cb2c1fb83ef26eb15c',
    'verify.sh': 'd11d597f03341fa03735f8fb1f0a6338f67a21a3a01f7b721b998ed5dc3ba694',
    'audit.json': '7eae479511725fd582734a5d117a2e20b68691a90cd8234ad434608fe0b99046',
}
for name, digest in BASE.items():
    if sha256((LAW / name).read_bytes()).hexdigest() != digest:
        raise ValueError(f'changed inherited {name}')
baseline = json.loads((LAW / 'audit.json').read_text())
driver = ROOT / 'entropy' / 'verify.py'
if sha256(driver.read_bytes()).hexdigest() != baseline['sha256']['entropy/verify.py']:
    raise ValueError('changed entropy verifier')
spec = importlib.util.spec_from_file_location('law_check', LAW / 'check_audit.py')
law = importlib.util.module_from_spec(spec)
spec.loader.exec_module(law)
verify = law.verify


def source_tree():
    law.check(baseline)
    credits, files, std, math = verify.snapshot(True)
    files['Architecture'] = (HERE.parent / 'Architecture.lean').read_bytes()
    old_math = verify.add_layer(files, LAW)
    new_math = verify.add_layer(files, HERE)
    math = sorted([*math, 'Architecture', *old_math, *new_math])
    extra = re.findall(r'^\s*--require (\S+)', (HERE / 'verify.sh').read_text(), re.M)
    required = baseline['required'] + extra
    if len(baseline['required']) != 44 or not extra or len(required) != len(set(required)):
        raise ValueError('missing or duplicate theorem checkpoint')
    return credits, files, std, math, required


def stage(work, files):
    """Supply the previous driver with a combined local layer and pinned packet."""
    if any(work.iterdir()):
        raise ValueError('stage requires an empty directory')
    for name in ['reset', 'referee', 'credits', 'entropy']:
        (work / name).symlink_to(ROOT / name, target_is_directory=True)
    (work / 'signals').mkdir()
    (work / 'signals' / 'AllPacket.lean').write_bytes(files['AllPacket'])
    layer = work / 'breadth' / 'law'
    layer.mkdir(parents=True)
    shutil.copyfile(LAW / 'verify.sh', layer / 'verify.sh')
    (layer.parent / 'Architecture.lean').write_bytes(files['Architecture'])
    for folder in [LAW, HERE]:
        for src in folder.glob('*.lean'):
            (layer / src.name).write_bytes(files[src.stem])


def check(data, tree):
    credits, files, std, math, required = tree
    if data['required'] != required:
        raise ValueError('incorrect theorem list')
    if (data['modules'] != len(files) or data['mathlib'] != verify.MATHLIB
            or data['mathlib020'] != math or data['std020'] != std
            or 'version 4.19.0,' not in data['lean']):
        raise ValueError('unexpected dependency manifest')
    credits.accepted(','.join(data['axioms']))
    replay = verify.audit_source(credits, files, std, math, required)
    actual = {
        **verify.hashes(files),
        'credits/verify.py': verify.DRIVER_HASH,
        'entropy/verify.py': sha256(law.DRIVER.read_bytes()).hexdigest(),
        'replay.lean': sha256(replay.encode()).hexdigest(),
    }
    audited = dict(data['sha256'])
    if not re.fullmatch('[0-9a-f]{64}', audited.pop('build.log', '')):
        raise ValueError('missing build log digest')
    if actual != audited:
        raise ValueError('source mismatch ' + str(actual.items() ^ audited.items()))


def check_logs(manifest, data, tree):
    """If the full replay directory is supplied, check its logs and counts too."""
    log = manifest.with_name('build.log')
    program = manifest.with_name('replay.lean')
    if not log.exists() and not program.exists():
        return
    for path in [log, program]:
        if sha256(path.read_bytes()).hexdigest() != data['sha256'][path.name]:
            raise ValueError('inconsistent replay artifact ' + path.name)
    text = log.read_text()
    result = text[text.rindex('kernel replay '):]
    counts = verify.parse_audit(tree[0], result, tree[3])
    if any(data[key] != value for key, value in counts.items()):
        raise ValueError('incorrect replay counts')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('manifest', type=Path, nargs='?', default=HERE / 'audit.json')
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--stage', type=Path, help=argparse.SUPPRESS)
    mode.add_argument('--controls', action='store_true', help='only run preflight controls')
    args = parser.parse_args()
    tree = source_tree()
    if args.stage:
        stage(args.stage, tree[1])
        return
    law.controls()
    law.rejects(lambda: verify.add_layer({'Scale': b''}, HERE), 'duplicate module')
    print('Duplicate oracle module rejected.')
    if args.controls:
        return
    data = json.loads(args.manifest.read_text())
    check(data, tree)
    check_logs(args.manifest, data, tree)
    print(f"All {data['modules']} module hashes, replay source and {len(data['required'])} endpoints match.")
    law.rejects(lambda: check({**data, 'required': data['required'][:-1]}, tree),
                'incorrect theorem list')
    for name in ('Scale.lean', 'replay.lean'):
        bad = {**data['sha256'], name: '0' * 64}
        law.rejects(lambda: check({**data, 'sha256': bad}, tree), 'source mismatch')
    print('Removed endpoint, altered module and altered replay source rejected.')


if __name__ == '__main__':
    main()
