"""Step 7: link margins with the body, latency total, sensitivity against free distance."""
import math
f = 540; fspl = lambda d: 20*math.log10(d)+20*math.log10(f)-27.55
erp = 10*math.log10(50/4)
for name, d, w in (("100 m open",100,0),("30 m + 10 dB walls",30,10)):
    p = erp+2.15-fspl(d)+2.15-w
    for b, bv in (("average direction",-10.5),("body in the way",-0.009*f-29.693)):     # ECC Report 286
        r = p+bv; m = r+95; o = 1-math.exp(-10**(-m/10))
        print(name,b,"dipole",round(p,1),"received",round(r,1),"margin",round(m,1),"outage1 %.3f%% outage2 %.4f%%"%(100*o,100*o*o))
typ = [.35,1.0,1.0,.1,1.0,.4,.5,.25,21/48]; low = [.15,.7,1.0,.05,1.0,.3,.5,.2,.15]
print("latency",round(sum(typ),2),round(sum(low),2),"DAC filter",round(21/48,2))
q = lambda x: .5*math.erfc(x/math.sqrt(2))
for d in (3,4,5):
    for e in [x/10 for x in range(60,130)]:
        if 250*q(math.sqrt(d*10**(e/10))) < 1e-6:
            print("free distance",d,"Es/N0 for 1e-6 frame loss",e,"dB -> sensitivity",round(-110.7+e+2,1)); break
