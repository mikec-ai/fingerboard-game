"""Compile a dyadic reflection chain into literal, bounded ReLU layers.

Each layer is a matrix with one extra column for its bias. Entries are
integers in units of 2**-d. The evaluator only sees those matrices and d, J.
The actual input is the integer address in 1..n.
"""

from itertools import product
from review_real import encode


def matrices(n, chain):
    q, nodes = chain
    # P dominates all pivot magnitudes and all samples, W all weights.
    a = max(n + 1, 1 + (max(p for p, _ in nodes) >> q)).bit_length()
    b = max(abs(w) for _, w in nodes).bit_length()
    d = max(q + a, b)
    J = q + a + b
    den = 1 << d
    scaled = den >> a
    eta = den >> (a + q)
    layers = [[[scaled, -scaled // 2], [scaled, scaled // 2], [0, 0], [0, 0]]]
    for pivot, weight in nodes:
        # Four channels in, two mirrored pairs of five plus two scores out.
        h = pivot * eta
        layer = []
        for i in (0, 1):
            for w, c in ((den, 0), (-den, h), (-den, h), (den, -h), (den, -h - eta)):
                row = [0, 0, 0, 0, c]
                row[i] = w
                layer.append(row)
        layer.extend(([0, 0, den, 0, 0], [0, 0, 0, den, 0]))
        layers.append(layer)
        layer = []
        for i in (0, 1):
            route = [0] * 13
            route[5 * i : 5 * i + 3] = [den] * 3
            layer.append(route)
        for i in (0, 1):
            row = [0] * 13
            row[10 + i] = den
            side = i if weight < 0 else 1 - i
            amount = abs(weight) * (den >> b)
            row[side * 5 + 3 : side * 5 + 5] = [amount, -amount]
            layer.append(row)
        layers.append(layer)
    # Gain by duplicating, doubling, clipping.
    layers.append([[0, 0, den, -den, 0]] * 2)
    layers.extend([[[den, den, 0]] * 2] * (J - 1))
    layers.append([[den, den, 0], [den, den, -den]])
    layers.append([[den, -den, 0]])
    assert max(len(layer) for layer in layers) <= 12
    assert len(layers) == 2 * len(nodes) + J + 3
    assert (
        sum(len(row) for layer in layers for row in layer)
        == 112 * len(nodes) + 6 * J + 21
    )
    assert all(abs(w) <= den for layer in layers for row in layer for w in row)
    return d, J, layers


def forward(net, x):
    d, J, layers = net
    # Scale all hidden states by 2**J. Verify no discarded fractional bits.
    unit = 1 << J
    v = [x * unit]
    for layer in layers:
        y = []
        for row in layer:
            assert len(row) == len(v) + 1
            num = sum(a * b for a, b in zip(row, v)) + unit * row[-1]
            assert num % (1 << d) == 0
            y.append(max(0, num >> d))
        v = y
    assert v in ([0], [unit])
    return v[0] // unit


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required.")
    count = points = 0
    for n in range(1, 7):
        for labels in product((-1, 1), repeat=n):
            for m in range(2, 6):
                net = matrices(n, encode(labels, m))
                for i, label in enumerate(labels, 1):
                    assert forward(net, i) == int(label > 0)
                    points += 1
                count += 1
    print("Exact ReLU matrix tests", count, "networks,", points, "grid inputs.")
    n = 100000
    labels = [1 if ((i * i + 31 * i + 7) % 37) < 13 else -1 for i in range(n)]
    chain = encode(labels, 224)
    net = matrices(n, chain)
    for i in [1, 223, 224, 225, 1729, 50000, 99999, 100000]:
        assert forward(net, i) == int(labels[i - 1] > 0)
    print(
        "Eight grid samples, n = 100,000. d, J, layers, dense parameters",
        *net[:2],
        len(net[2]),
        sum(len(row) for layer in net[2] for row in layer),
    )
