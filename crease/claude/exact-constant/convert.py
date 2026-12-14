#!/usr/bin/env python3
"""Convert recentred plans [[c,'M'],[h,'M'|'V'],...] (Codex/ida format) to the
named-site format used by replay.py, and build the alternating-target plan by
the parity flip.  This file uses the recentred model; replay.py does not."""
import sys, json
def named(n, plan):
    out = []
    for phase in plan:
        c = phase[0][0]; x = [abs(i-c) for i in range(n+2)]
        ph = [[c, phase[0][1]]]
        for h, s in phase[1:]:
            site = None
            for i in range(1, n+1):
                if x[i] == h and x[i-1] != x[i+1]:
                    m = (s == 'M') == (x[i-1] < h)
                    site = [i, 'M' if m else 'V']; break
            assert site, "empty turn"
            ph.append(site); x = [abs(v-h) for v in x]
        out.append(ph)
    return out
def alternating(named_plan):
    # all sites bent in one turn share index parity (reflection about an integer keeps parity)
    return [[[s, g if s % 2 else ('V' if g == 'M' else 'M')] for s, g in ph] for ph in named_plan]
if __name__ == '__main__':
    for line in sys.stdin:
        line=line.strip()
        if not line: continue
        r = json.loads(line)
        if r.get('plan'):
            r['named'] = named(r['n'], r['plan']); r['alt'] = alternating(r['named'])
        print(json.dumps(r, separators=(',',':')))
