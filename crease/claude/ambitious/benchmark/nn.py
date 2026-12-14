"""Small sequence learners in plain numpy (no torch on this machine).  Both are trained on the
first 80% of ONE string and scored in bits/symbol on the last 20%.  Hyper-parameters were fixed
before any benchmark string was looked at and are the same for every family.

mlp_bps : 2-hidden-layer ReLU MLP on the previous `window` bits (it can use any lag <= window).
gru_bps : single-layer GRU, truncated BPTT; the standard recurrent baseline.
"""
import math
import numpy as np

def _adam(params, grads, state, lr, t, b1=0.9, b2=0.999):
    for i, (p, g) in enumerate(zip(params, grads)):
        m, v = state[i]
        m *= b1; m += (1 - b1) * g; v *= b2; v += (1 - b2) * g * g
        p -= lr * (m / (1 - b1 ** t)) / (np.sqrt(v / (1 - b2 ** t)) + 1e-8)

def mlp_bps(x, window=512, hidden=128, chunk=128, batch=256, replay=1, lr=1e-3, share=0.01, seed=0):
    """Prequential (online) code length in bits/symbol of a 2-hidden-layer ReLU MLP that sees the
    previous `window` bits.  The string is processed in chunks of `chunk` symbols: each chunk is
    first predicted (its log-loss is charged), then used for one Adam step, followed by `replay`
    steps on random minibatches of already-seen positions.  The charged distribution of a chunk is
    a two-expert fixed-share mixture of the MLP and the uniform coin, so an over-fitting network
    costs at most ~1 bit/symbol.  A decoder can replay all of this exactly, so the result is a valid
    adaptive code (the first `window` symbols are charged 1 bit each); unlike a train-prefix /
    test-suffix split it is not hurt by the chunk boundaries of fold words."""
    n = len(x); window = min(window, n // 16)
    rng = np.random.default_rng(seed); s = (2.0 * x - 1.0).astype(np.float32)
    W1 = (rng.standard_normal((window, hidden)) * math.sqrt(2.0 / window)).astype(np.float32); b1 = np.zeros(hidden, np.float32)
    W2 = (rng.standard_normal((hidden, hidden)) * math.sqrt(2.0 / hidden)).astype(np.float32); b2 = np.zeros(hidden, np.float32)
    W3 = np.zeros((hidden, 1), np.float32); b3 = np.zeros(1, np.float32)
    params = [W1, b1, W2, b2, W3, b3]; state = [(np.zeros_like(p), np.zeros_like(p)) for p in params]
    off = np.arange(-window, 0); t = 0; total = float(window); wm = 0.5       # total in bits
    def step(idx):
        nonlocal t
        X = s[idx[:, None] + off[None, :]]
        h1 = np.maximum(X @ W1 + b1, 0); h2 = np.maximum(h1 @ W2 + b2, 0); o = np.clip((h2 @ W3 + b3)[:, 0], -30, 30)
        y = x[idx]
        nll = float(np.sum(np.logaddexp(0, np.where(y == 1, -o, o)))) / math.log(2)
        g = (1 / (1 + np.exp(-o)) - y.astype(np.float32))[:, None] / len(idx)
        gW3 = h2.T @ g; gb3 = g.sum(0); d2 = (g @ W3.T) * (h2 > 0)
        gW2 = h1.T @ d2; gb2 = d2.sum(0); d1 = (d2 @ W2.T) * (h1 > 0)
        gW1 = X.T @ d1; gb1 = d1.sum(0); t += 1
        _adam(params, [gW1, gb1, gW2, gb2, gW3, gb3], state, lr, t)
        return nll
    for a in range(window, n, chunk):
        e = min(n, a + chunk)
        Lm = step(np.arange(a, e)); Lu = float(e - a)
        m = min(Lm, Lu); pm = wm * 2.0 ** (m - Lm); pu = (1 - wm) * 2.0 ** (m - Lu)
        total += m - math.log2(pm + pu)
        wm = pm / (pm + pu); wm = (1 - share) * wm + share * 0.5
        for _ in range(replay): step(rng.integers(window, e, size=batch))
    return total / n

def gru_init(H, rng):
    k = 1.0 / math.sqrt(H)
    return [rng.uniform(-k, k, (3, H)), rng.uniform(-k, k, (3, H, H)), np.zeros((3, H)), rng.uniform(-k, k, H), np.zeros(1)]

def gru_loss_grad(params, xs, ys, h0, want_grad=True):
    """xs, ys: (T, B) inputs (+-1) and targets (0/1).  Returns mean NLL (nats), grads, final h.
    Gates: r, u, candidate c;  h' = (1-u)*c + u*h,  c = tanh(Wc x + r*(Uc h) + bc)."""
    Wx, Wh, b, wo, bo = params; T, B = xs.shape; H = Wx.shape[1]
    hs = [h0]; cache = []; loss = 0.0; douts = []
    for t in range(T):
        h = hs[-1]; xt = xs[t][:, None]
        r = 1 / (1 + np.exp(-(xt * Wx[0] + h @ Wh[0].T + b[0])))
        u = 1 / (1 + np.exp(-(xt * Wx[1] + h @ Wh[1].T + b[1])))
        q = h @ Wh[2].T
        c = np.tanh(xt * Wx[2] + r * q + b[2])
        hn = (1 - u) * c + u * h
        o = hn @ wo + bo[0]
        loss += np.sum(np.logaddexp(0, np.where(ys[t] == 1, -o, o)))
        douts.append((1 / (1 + np.exp(-o)) - ys[t]) / (T * B))
        cache.append((xt, h, r, u, q, c)); hs.append(hn)
    loss /= T * B
    if not want_grad: return loss, None, hs[-1]
    gWx = np.zeros_like(Wx); gWh = np.zeros_like(Wh); gb = np.zeros_like(b); gwo = np.zeros_like(wo); gbo = np.zeros(1)
    dh = np.zeros((B, H))
    for t in range(T - 1, -1, -1):
        xt, h, r, u, q, c = cache[t]; hn = hs[t + 1]; do = douts[t]
        gwo += hn.T @ do; gbo += do.sum(); dh = dh + do[:, None] * wo[None, :]
        dc = dh * (1 - u) * (1 - c * c); du = dh * (h - c) * u * (1 - u)
        dr = dc * q * r * (1 - r); dq = dc * r
        gWx[0] += (dr * xt).sum(0); gWx[1] += (du * xt).sum(0); gWx[2] += (dc * xt).sum(0)
        gb[0] += dr.sum(0); gb[1] += du.sum(0); gb[2] += dc.sum(0)
        gWh[0] += dr.T @ h; gWh[1] += du.T @ h; gWh[2] += dq.T @ h
        dh = dh * u + dr @ Wh[0] + du @ Wh[1] + dq @ Wh[2]
    return loss, [gWx, gWh, gb, gwo, gbo], hs[-1]

def gru_bps(x, hidden=48, steps=1200, T=96, batch=32, lr=4e-3, seed=0):
    n = len(x); rng = np.random.default_rng(seed); s = 2.0 * x - 1.0; split = int(0.8 * n)
    params = gru_init(hidden, rng); state = [(np.zeros_like(p), np.zeros_like(p)) for p in params]
    for t in range(1, steps + 1):
        st = rng.integers(0, split - T - 1, size=batch)
        idx = st[None, :] + np.arange(T)[:, None]
        loss, grads, _ = gru_loss_grad(params, s[idx], x[idx + 1], np.zeros((batch, hidden)))
        gn = math.sqrt(sum(float((g * g).sum()) for g in grads))
        if gn > 1.0: grads = [g / gn for g in grads]
        _adam(params, grads, state, lr * (0.5 * (1 + math.cos(math.pi * t / steps)) * 0.95 + 0.05), t)
    # sequential evaluation on the held-out suffix, state warmed up on the preceding 512 symbols
    a = split - 512; h = np.zeros((1, hidden))
    _, _, h = gru_loss_grad(params, s[a:split - 1][:, None], x[a + 1:split][:, None], h, want_grad=False)
    tot = 0.0; cnt = 0
    for c0 in range(split - 1, n - 1, 2048):
        c1 = min(n - 1, c0 + 2048)
        l, _, h = gru_loss_grad(params, s[c0:c1][:, None], x[c0 + 1:c1 + 1][:, None], h, want_grad=False)
        tot += l * (c1 - c0); cnt += c1 - c0
    return tot / cnt / math.log(2)
