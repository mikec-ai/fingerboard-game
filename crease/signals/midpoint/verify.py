"""Fresh Lean 4.26 build and kernel replay over pinned Mathlib imports."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
from shutil import copyfile
from subprocess import run
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
REV = "2df2f0150c275ad53cb3c90f7c98ec15a56a1a67"
TAG = "v4.26.0"
FILES = [
    "Energy",
    "Bands",
    "Count",
    "Extract",
    "review.Boundary",
    "review.Scales",
    "Select",
    "Radii",
    "Transport",
    "review.Tree",
    "applications.Variance",
    "Replay",
]


def read(cwd, *args):
    return run(args, cwd=cwd, text=True, check=True, capture_output=True).stdout.strip()


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def files():
    return [name.replace(".", "/") + ".lean" for name in FILES]


def prepare(path, fetch):
    if fetch:
        if path.exists():
            raise SystemExit("Choose a new path with --prepare.")
        run(
            [
                "git",
                "clone",
                "--depth=1",
                "--branch",
                TAG,
                "https://github.com/leanprover-community/mathlib4.git",
                str(path),
            ],
            check=True,
        )
    if read(path, "git", "rev-parse", "HEAD") != REV:
        raise SystemExit("Expected Mathlib " + REV)
    if read(path, "git", "status", "--porcelain", "--untracked-files=no"):
        raise SystemExit("Expected an unmodified Mathlib checkout.")
    if fetch:
        imports = set()
        for filename in files():
            imports.update(
                re.findall(
                    r"^import (Mathlib[.\w]+)", (HERE / filename).read_text(), re.M
                )
            )
        run(
            [
                "lake",
                "exe",
                "cache",
                "get",
                *(x.replace(".", "/") + ".lean" for x in sorted(imports)),
            ],
            cwd=path,
            check=True,
        )
    manifest = json.loads((path / "lake-manifest.json").read_text())
    for p in manifest["packages"]:
        src = path / manifest["packagesDir"] / p["name"]
        if read(src, "git", "rev-parse", "HEAD") != p["rev"]:
            raise SystemExit("Wrong revision of " + p["name"])
        if read(src, "git", "status", "--porcelain", "--untracked-files=no"):
            raise SystemExit("Modified dependency " + p["name"])
    lean = Path(read(path, "lake", "env", "printenv", "LEAN_SYSROOT")) / "bin/lean"
    version = read(path, lean, "--version")
    if "version 4.26.0," not in version:
        raise SystemExit("Expected Lean 4.26.0")
    print(version, flush=True)
    search = read(path, "lake", "env", "printenv", "LEAN_PATH")
    return lean, search, version


def verify(path, fetch, out):
    lean, search, version = prepare(path, fetch)
    with TemporaryDirectory(prefix="midpoint-") as temp:
        root = Path(temp)
        env = dict(os.environ, LEAN_PATH=str(root) + os.pathsep + search)
        texts = {}
        for filename in files():
            target = root / filename
            target.parent.mkdir(parents=True, exist_ok=True)
            copyfile(HERE / filename, target)
            texts[filename] = digest(target)
        manifest = "".join(
            f"{value}  {name}\n" for name, value in sorted(texts.items())
        )
        if (HERE / "sources.sha256").read_text() != manifest:
            raise SystemExit("Midpoint source snapshot does not match sources.sha256.")
        print(f"Building {len(texts) - 1} modules from source plus replay", flush=True)
        for filename in files():
            obj = str(Path(filename).with_suffix(".olean"))
            cp = run(
                [lean, "-DwarningAsError=true", "-o", obj, filename],
                cwd=root,
                text=True,
                stdout=-1,
                stderr=-2,
                env=env,
            )
            if cp.returncode:
                raise SystemExit(cp.stdout or f"Lean failed for {filename}")
            if filename != "Replay.lean" and cp.stdout.strip():
                raise SystemExit(cp.stdout)
        report = cp.stdout
        print(report, end="")
        if (
            not report.startswith(f"Modules {len(texts) - 1}, safe declarations ")
            or "Theorems " not in report
        ):
            raise SystemExit("Replay output missing.")
        if out:
            out.mkdir(parents=True, exist_ok=False)
            (out / "report.txt").write_text(report)
            (out / "inputs.json").write_text(
                json.dumps(
                    {
                        "lean": version,
                        "mathlib": REV,
                        "sha256": texts,
                    },
                    indent=2,
                )
                + "\n"
            )


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--mathlib", type=Path, required=True, help="Path to pinned Mathlib")
    p.add_argument(
        "--prepare", action="store_true", help="Install into a new --mathlib path"
    )
    p.add_argument("--out", type=Path, help="Unused path for the report")
    a = p.parse_args()
    verify(a.mathlib.resolve(), a.prepare, a.out)
