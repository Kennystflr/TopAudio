"""Search for the best puncturing patterns of the two convolutional codes.
A good pattern has the largest free distance (fewest ways to confuse two messages),
and must not be catastrophic: a few channel errors must never give endless bit errors."""
import itertools
par = lambda x: bin(x).count("1") & 1

def step(s, b, t, K, g, P):
    per = len(P[0]); r = (b << (K-1)) | s
    return r >> 1, par(r & g[0])*P[0][t % per] + par(r & g[1])*P[1][t % per]

def catastrophic(K, g, P):
    """True if a loop that avoids state 0 sends only zeros."""
    per = len(P[0]); S = 1 << (K-1)
    nodes = {(s, t) for s in range(1, S) for t in range(per)}
    nxt = {(s, t): [(n, (t+1) % per) for b in (0, 1) for n, w in [step(s, b, t, K, g, P)] if w == 0 and n] for s, t in nodes}
    while True:                                  # remove nodes that lead nowhere
        dead = {v for v in nodes if not any(n in nodes for n in nxt[v])}
        if not dead: return bool(nodes)
        nodes -= dead

def spectrum(K, g, P, dmax=6, steps=60):
    per = len(P[0]); tot = [0]*(dmax+1)
    for ph in range(per):
        n, w = step(0, 1, ph, K, g, P); cur = {(n, w): 1}
        for t in range(ph+1, ph+steps):
            nx = {}
            for (s, w), c in cur.items():
                for b in (0, 1):
                    n, dw = step(s, b, t, K, g, P); ww = w+dw
                    if ww > dmax: continue
                    if n == 0: tot[ww] += c
                    else: nx[(n, ww)] = nx.get((n, ww), 0)+c
            cur = nx
            if not cur: break
    return tot

for K, g in ((5, (0o23, 0o35)), (7, (0o133, 0o171))):
    for name, per, keep in (("3/4", 3, 4), ("4/5", 4, 5), ("2/3", 2, 3)):
        found = []; bad = 0
        for ones in itertools.combinations(range(2*per), keep):
            P = [[int(i+j*per in ones) for i in range(per)] for j in (0, 1)]
            if any(P[0][i]+P[1][i] == 0 for i in range(per)): continue
            if catastrophic(K, g, P): bad += 1; continue
            t = spectrum(K, g, P); d = next(i for i, x in enumerate(t) if x)
            found.append((-d, t[d], P, t))
        d, n, P, t = min(found)
        print(f"K={K} rate {name}: {len(found)} usable, {bad} catastrophic | best: free distance {-d}, {n} per period, g1 {P[0]} g2 {P[1]} | counts for weight 0..6 {t}")
