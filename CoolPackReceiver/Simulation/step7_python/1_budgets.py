"""Step 7: frame, latency, propagation, power, audio and processor budgets.
Uses the radio values of the first draft of step 7 (0.54 Msym/s, rate 3/4)."""
import math
Rs = 0.54e6                                   # symbols per second
print("--- Free data rate per frame ---")
for K in (7, 5):
    for T in (0.5, 1.0, 1.5, 2.0):            # frame length, ms
        sym = Rs*T*1e-3; sync = 24; pil = 16*T
        info = (sym-sync-pil)*2*0.75          # QPSK, rate 3/4
        audio = 2*28*12*T                     # 2 channels, 28 samples per ms, 12 bits
        other = 16+8+(K-1)                    # CRC, header, closing zeros
        left = info-audio-other
        print(f"K={K} T={T} ms: symbols {sym:.0f}, info bits {info:.0f}, audio {audio:.0f}, CRC+header+tail {other}, left {left:.0f} bits = {left/T:.1f} kbit/s")

print("--- Latency, 1 ms and 2 ms frames ---")
items = [("Emitter ADC filter",.35,.15),("Codec, both filter banks",1.0,.7),("Frame filling",1.0,1.0),
         ("Coding and modulation",.1,.05),("Time on air",1.0,1.0),("Pod filters and block processing",.4,.3),
         ("Demodulation and decoding",.5,.5),("Output buffer",.25,.2),("DAC filter",.35,.15)]
for n, a, b in items: print(f"{n:34s} typical {a:.2f} ms, low-delay {b:.2f} ms")
a = sum(i[1] for i in items); b = sum(i[2] for i in items)
print(f"1 ms frame: {a:.2f} / {b:.2f} ms;  2 ms frame: {a+2:.2f} / {b+2:.2f} ms")

print("--- Propagation ---")
fspl = lambda d, f: 20*math.log10(d)+20*math.log10(f)-27.55
for d in (100, 30): print(f"{d} m:", ", ".join(f"{f} MHz {fspl(d,f):.1f} dB" for f in (470,540,608)))
print(f"EIRP {10*math.log10(50)+2.15:.2f} dBm in total, {10*math.log10(50/4)+2.15:.2f} dBm per mix; noise {-174+10*math.log10(Rs)+6:.1f} dBm")
for M in (5,10,12,15,18,20,25,30):
    o = 1-math.exp(-10**(-M/10))
    print(f"margin {M:2d} dB: lost {100*o:.3f} % of the time with 1 antenna, {100*o*o:.4f} % with the best of 2")

print("--- Power and battery (per tuner consumption, mW) ---")
base = {"LNA":30,"Microcontroller + ADCs":6.3+6,"Crystal/clock":5,"DAC":5,"LED, gauge, sundry":5}
Irms = math.sqrt(.010/16); aud = 2*2.5*0.8*Irms*1e3+15        # 10 mW per ear in 16 ohm
print(f"headphone amplifier {aud:.0f} mW")
for t in (587, 486, 124):
    s = sum(base.values())+aud+t; bat = s/.85; E = bat*6/1000; C = E/.8
    v = C/450*1000
    print(f"tuner {t}: load {s:.0f} mW, battery {bat:.0f} mW, 6 h = {E:.2f} Wh, cell {C:.2f} Wh = {C/3.7*1000:.0f} mAh, {v:.1f} cm3, {v/37.5*10:.1f} mm thick on 75 x 50 mm, {C/200*1000:.0f} g, charge {0.8*C/.88:.1f} W")

print("--- Audio output in 16 ohm ---")
for P in (100,47,40,10):
    v = math.sqrt(P*1e-3*16); print(f"{P} mW: {v:.3f} Vrms, {v*math.sqrt(2):.2f} V peak, {v*math.sqrt(2)/16*1e3:.0f} mA peak")
print(f"noise for 100 dB below 100 mW: {math.sqrt(1.6)/1e5*1e6:.1f} uVrms")

print("--- Processor load, share of 96 MHz ---")
for K, c in ((7,110),(5,40)):
    x = c*0.75+40*Rs/1e6+60*72e3/1e6+6
    print(f"K={K}: {(x+40*Rs/1e6)/.96:.0f} % with equaliser, {x/.96:.0f} % without")
print(f"symbol {1e6/Rs:.2f} us")
