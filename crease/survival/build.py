"""Generate the offline comparison from the exact fixed-mask census."""
import json
from pathlib import Path
import sys

from decide import decide
from search import maximum, audit


def data():
    for m in range(2,65):
        strict = maximum(m,strict=True)
        delayed = maximum(m)
        _, _, orbits = audit(m,[strict,delayed,maximum(m,delayed_only=True)])
        for row in [delayed,strict]:
            if not decide(m,row.digits)['universal']:
                raise ArithmeticError('inconsistent witness')
        yield [strict.digits,delayed.digits,orbits]


if __name__ == '__main__':
    if len(sys.argv) != 2 or not __debug__:
        raise SystemExit('Use python3 -B crease/survival/build.py /tmp/Survival.html')
    template = Path(__file__).with_name('figure.html.in').read_text()
    Path(sys.argv[1]).write_text(template.replace('/*MASKS*/',json.dumps(list(data()))))
