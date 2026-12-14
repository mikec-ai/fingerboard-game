#!/bin/sh
# Lead reviewer's independent build of Codex's crease/credits (commit 0db6b73) plus Audit.lean.
# Usage: sh build.sh <codex checkout root>   (needs Lean 4.19.0 under ~/.elan)
# Copies the 60 credits files, 5 reset files, referee/Mass.lean and the pinned AllPacket.lean
# into a temp dir, compiles every module Audit.lean needs in dependency order with plain
# `lean -o` (no project cache, not Codex's verify.py), and prints the axiom reports.
set -eu
C="$1/crease"; W=$(mktemp -d); HERE=$(cd "$(dirname "$0")" && pwd)
cp "$C"/credits/*.lean "$W"/
for f in Geometry Counts Potential Scores Full; do cp "$C/reset/$f.lean" "$W"/; done
cp "$C/referee/Mass.lean" "$W"/
(cd "$1" && git show 345f0e377b729ca39ffd2ac99aefe4f2331d1237:crease/signals/AllPacket.lean) > "$W/AllPacket.lean"
cp "$HERE/Audit.lean" "$W"/
if grep -l 'sorry\|native_decide\|^axiom\|implemented_by\|@\[extern\|unsafe' "$W"/*.lean; then echo "ESCAPE HATCH FOUND"; exit 1; fi
LEAN=$(ls -d "$HOME"/.elan/toolchains/*4.19.0*/bin/lean | head -1)
cd "$W" && python3 - "$LEAN" <<'P'
import re,sys,subprocess,pathlib,os
lean=sys.argv[1]; W=pathlib.Path('.')
mods={p.stem:p for p in W.glob('*.lean')}
deps={m:[d for d in re.findall(r'^import\s+(\S+)',p.read_text(),re.M) if d in mods] for m,p in mods.items()}
order=[];seen=set()
def visit(m):
    if m in seen: return
    seen.add(m)
    for d in deps[m]: visit(d)
    order.append(m)
visit('Audit'); env=dict(os.environ,LEAN_PATH=str(W.resolve())); ax=set()
for m in order:
    r=subprocess.run([lean,'-o',m+'.olean',m+'.lean'],capture_output=True,text=True,env=env)
    o=r.stdout+r.stderr
    if r.returncode or 'sorry' in o: print('FAILED',m,o[-2000:]); sys.exit(1)
    for a in re.findall(r"depends on axioms: \[(.*)\]",o): ax|={x.strip() for x in a.split(',')}
    if m=='Audit': print(o)
print(f'built {len(order)} modules; axioms seen anywhere: {sorted(ax)}')
P
