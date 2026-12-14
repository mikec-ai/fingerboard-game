"""Check the exact Study 019 proof sources, then replay in a fresh Lean process."""

import argparse
from hashlib import sha256
from pathlib import Path
import runpy
from shutil import copytree
from subprocess import run
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
DIGEST = "1e0852aff0c9fbed8141fa9e78612ba8e9bce5e80d6d82fcb0d166a249c5a2bc"


def checked_snapshot(root: Path):
    """Share the pinned loader. Check all proof inputs before launching the verifier."""
    offline = HERE / "sources"
    if offline.is_dir():
        copytree(offline, root)
    else:
        loader = HERE.parents[1] / "stack/readout/check.py"
        if not loader.is_file():
            raise SystemExit("Use the unpacked kit or the full Git checkout.")
        runpy.run_path(str(loader))["source_tree"](root)
    files = sorted(p for p in root.rglob("*") if p.is_file())
    listing = "".join(
        f"{sha256(f.read_bytes()).hexdigest()}  {f.relative_to(root).as_posix()}\n"
        for f in files
    )
    if sha256(listing.encode()).hexdigest() != DIGEST:
        raise SystemExit("Study 019 snapshot differs from the reviewed sources.")
    print(f"Verified {len(files)} inputs, manifest {DIGEST}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lean", default="lean", help="Lean 4.19.0 executable")
    parser.add_argument("--jobs", type=int, default=3, choices=range(1, 5))
    parser.add_argument("--output", type=Path, help="new directory for the audit")
    args = parser.parse_args()
    with TemporaryDirectory(prefix="study019-") as tmp:
        root = Path(tmp) / "sources"
        checked_snapshot(root)
        cmd = [sys.executable, "-B", str(root / "credits/verify.py")]
        cmd += ["--lean", args.lean, "--jobs", str(args.jobs)]
        if args.output:
            if args.output.exists():
                parser.error("Choose a new --output directory.")
            cmd += ["--output", str(args.output.resolve())]
        run(cmd, check=True)


if __name__ == "__main__":
    main()
