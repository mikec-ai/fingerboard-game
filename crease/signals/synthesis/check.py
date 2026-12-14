"""Rebuild the synthesis results in a clean Study 019 tree with Lean 4.19.0."""

import argparse
from pathlib import Path
import runpy
from shutil import copyfile
from subprocess import run
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
PREV = HERE.parent / "stack/readout"


def audit():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lean", default="lean")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    with TemporaryDirectory(prefix="crease-synthesis-") as d:
        root = Path(d)
        runpy.run_path(str(PREV / "check.py"))["source_tree"](root)
        src = [PREV / "Grid.lean", PREV / "Lossy.lean", *sorted(HERE.glob("*.lean"))]
        for f in src:
            if list(root.glob(f"*/{f.name}")):
                raise ValueError(f"Duplicate module {f.name}")
            copyfile(f, root / "credits" / f.name)
        cmd = [
            sys.executable,
            "-B",
            str(root / "credits/verify.py"),
            "--lean",
            args.lean,
        ]
        if args.output:
            cmd.extend(["--output", str(args.output.resolve())])
        run(cmd, check=True)


if __name__ == "__main__":
    audit()
