"""Driver for canon3: increases the window n, re-optimising the tilt parameters (u, v) while the
state space is small and extrapolating them (rounds = 0, single certified evaluation) when it is large.
Every printed BOUND3 line is a valid bound whatever the parameters; optimisation only affects quality.
usage: canon_drive.py q threads "n:rounds n:rounds ..." u v_0 ... v_{q-2}"""
import subprocess, sys, os, re
q = int(sys.argv[1]); threads = sys.argv[2]; plan = [tuple(map(int, t.split(":"))) for t in sys.argv[3].split()]
par = [float(a) for a in sys.argv[4:4 + q]]; hist = []
exe = os.path.join(os.path.dirname(__file__), "..", "bin", "canon3")
for n, rounds in plan:
    start = par
    if rounds == 0 and len(hist) >= 2 and hist[-1][0] - hist[-2][0] > 0:
        (n1, p1), (n2, p2) = hist[-2], hist[-1]
        start = [b + 0.8 * (b - a) * (n - n2) / (n2 - n1) for a, b in zip(p1, p2)]
    out = subprocess.run([exe, str(q), str(n), threads, "600", str(rounds)] + [f"{a:.6f}" for a in start] + ["0.2"], capture_output=True, text=True).stdout
    line = [l for l in out.splitlines() if "BOUND3" in l][-1]; print(out.splitlines()[0]); print(line, flush=True)
    m = re.search(r"u=([0-9.]+) v=\(([0-9.,]+)1\)", line); par = [float(m.group(1))] + [float(t) for t in m.group(2).split(",") if t]
    if rounds > 0: hist.append((n, par))
