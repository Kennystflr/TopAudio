"""Step 7: frame errors of the QPSK rate-3/4 convolutional code with soft Viterbi decoding."""
import numpy as np, math, time
rng = np.random.default_rng(1)

def trellis(K, g):
    S = 1 << (K-1); out = np.zeros((S,2,2),int); nxt = np.zeros((S,2),int)
    for s in range(S):
        for b in (0,1):
            r = (b << (K-1)) | s
            out[s,b] = [bin(r & gg).count('1') & 1 for gg in g]; nxt[s,b] = r >> 1
    return S, out, nxt

def fer(K, g, esn0, N=1500, L=750):
    S, out, nxt = trellis(K, g)
    u = rng.integers(0,2,(N,L)); u[:,L-(K-1):] = 0
    st = np.zeros(N,int); c = np.zeros((N,L,2),int)
    for t in range(L):
        c[:,t] = out[st,u[:,t]]; st = nxt[st,u[:,t]]
    mask = np.zeros((L,2)); P = np.array([[1,1],[0,1],[1,0]])      # bits kept
    for t in range(L): mask[t] = P[t%3]
    sig = math.sqrt(1/(10**(esn0/10)))      # QPSK: per-bit amplitude 1, noise variance N0/Es
    y = ((1-2*c)+sig*rng.normal(size=c.shape))*mask
    pm = np.full((N,S),1e9); pm[:,0] = 0
    dec = np.zeros((L,N,S),np.uint8)
    pre = [[] for _ in range(S)]
    for s in range(S):
        for b in (0,1): pre[nxt[s,b]].append((s,b))
    p0 = np.array([p[0][0] for p in pre]); p1 = np.array([p[1][0] for p in pre]); b0 = np.array([p[0][1] for p in pre])
    o0 = 1-2*out[p0,b0]; o1 = 1-2*out[p1,b0]
    for t in range(L):
        m0 = pm[:,p0]-(y[:,t,0:1]*o0[:,0]+y[:,t,1:2]*o0[:,1]); m1 = pm[:,p1]-(y[:,t,0:1]*o1[:,0]+y[:,t,1:2]*o1[:,1])
        d = m1 < m0; dec[t] = d; pm = np.where(d,m1,m0)
    s = np.zeros(N,int); uh = np.zeros((N,L),int); I = np.arange(N)
    for t in range(L-1,-1,-1):
        uh[:,t] = b0[s]; s = np.where(dec[t][I,s],p1[s],p0[s])
    return (uh != u).any(1).mean(), (uh != u).mean()

for K, g in ((5,(0o23,0o35)),(7,(0o133,0o171))):
    for e in (4,5,6,7,8):
        f, b = fer(K, g, e, N=1500 if K==5 else 800)
        print("K",K,"Es/N0",e,"FER %.4f BER %.2e"%(f,b), flush=True)
