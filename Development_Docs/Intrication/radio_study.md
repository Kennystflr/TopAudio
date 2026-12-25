# Frequency and radio study

[Back to the index](README.md)

*Pod radio link and hardware: decisions of 24 December 2026, updated 25 December 2026. Europe and the Americas. Values marked TBC must still be checked.*

## Summary

The pod is a single-board, receive-only UHF receiver. It demodulates its own QPSK sub-carrier and decodes our own sub-band ADPCM codec on an STM32U3B5. Its radio hardware is also ready for 16-QAM, which leaves room for a lighter audio compression in the same bandwidth. USB-C provides charging, a USB audio input for a computer and sync. A data channel inside each mix lets the pod recognise its emitter and find it again after a channel change.

The product requirements are in the [pod requirements](06_pod_requirements.md).

## Decisions

| # | Decision | Main reason |
| --- | --- | --- |
| D1 | UHF band: 470–608 MHz only, with no region setting | Best propagation and obstacle tolerance; only range open in Europe, the US and Canada |
| D2 | One WMAS slot of 2.64 MHz (TBC), split into four adjacent sub-carriers of 0.66 MHz (0.55 Msym/s each), one per stereo mix | One mix does not fit a 200 kHz narrowband channel; sub-carriers keep the pod's sample rate and processing load low |
| D3 | Single-carrier QPSK per sub-carrier by default, root-raised-cosine roll-off 0.2, rate-4/5 low-latency convolutional code with constraint length 5 | Same robustness per bit as BPSK at twice the rate; OFDM not needed at this bandwidth. Length 7 gains only 1.1 to 1.7 dB for a much heavier decoder |
| D4 | Pods are receive-only (no return link) | Simpler, cheaper, lower power |
| D5 | Low-IF receiver front end (TV-tuner class) | Selectivity against strong TV signals at low cost; avoids zero-IF DC problems |
| D6 | Single pod board; analog I/Q sampled by the MCU's two 12-bit ADCs | No inter-board link or separate ADC; 12 bits is enough for QPSK and 16-QAM |
| D7 | Microcontroller: STM32U3B5 (Cortex-M33 96 MHz + HSP accelerator) | Very low power; HSP runs the filters and audio processing |
| D8 | Audio codec: our own 4-band sub-band ADPCM, allocation 12/10/6/0 bits (336 kbit/s per channel) | Lowest delay, tiny decoder, no licence |
| D9 | USB-C: charging, USB Audio Class input device (pod audio to a computer) and sync from the control software | One connector for everything; fits USB full speed |
| D10 | Data channel inside each mix's signal, marked by a specific header: identification sequence, channel changes and three spare channels | A pod only tunes to its own sub-carrier, so it cannot listen to a separate data carrier |
| D11 | Lost link: silence, and an immediate search of the last channel, the three spares, then the rest of the band | Simple, and fast recovery without a new sync |
| D12 | The emitter scans the spectrum all the time and checks its own channel by removing its own signal, found by correlation | Pods cannot report interference |
| D13 | Earphone amplifier able to deliver 100 mW per ear, followed by a 10 mW hardware limiter | Clean sound with headroom, and hearing protection |
| D14 | Two transmit antennas on the emitter, with Alamouti coding | Far fewer dropouts from fading (646 cuts down to 7 in a simulated 30-minute show); the pod keeps a single antenna and no extra spectrum is used |
| D15 | Second mode: 8 × mono, two pods per sub-carrier, each playing its own channel in both ears | Eight independent channels in 2.64 MHz; same radio signal as stereo |
| D16 | Pod radio hardware ready for 16-QAM from the first board; the 16-QAM mode itself can come later in firmware | Room for a 2:1 codec without widening the slot or redesigning the board |
| D17 | Equaliser in the pod, run on the MCU's HSP: 6-symbol window, weights computed again in each 1 ms frame from the known symbols, used only in the frames where it helps | Echoes mix neighbouring symbols, and more power does not cure that; the CPU is already busy with the Viterbi decoder |

## Requirements recap

- Four independent stereo mixes (8 audio channels), one per pod; or eight mono mixes for eight pods (D15)
- End-to-end latency of 5 ms or less
- Range of 100 m in open air and at least 30 m behind two thin walls, robust to interference
- Audio: 48 kHz / 24-bit conversion, 20 Hz–18 kHz bandwidth
- Signal-to-noise ratio of 90 dB (A-weighted) at 10 mW, distortion of 0.5 % or less at 1 kHz
- Lost signal covered by silence
- Pod target cost $150, emitter $200

## Frequency band and regions

| Region | UHF ranges open to wireless audio | Notes |
| --- | --- | --- |
| France / EU | 470–694 MHz | Audio PMSE, professional users, shared with digital TV |
| United States | 470–608 MHz; 614–616 MHz; 653–663 MHz | FCC Part 15 (unlicensed) or Part 74 (licensed); WMAS allowed since 2024 |
| Canada | 470–608 MHz; 657–663 MHz | Licence-exempt under RSS-210 |
| Brazil | 470–608 MHz; 614–806 MHz (TBC) | Anatel homologation; 600 MHz band may move to mobile |
| Mexico and others | TBC | Check national rules |

- Only 470–608 MHz is used, with one hardware design and no region setting. This needs one power limit that suits every country (TBC)
- In the US, unlicensed multichannel systems wider than 1 MHz may radiate up to 100 mW EIRP in the TV bands
- In the US, the system must have a mode that carries at least three audio channels per MHz, but does not have to use it all the time. The 8 × mono mode gives 8 / 2.64 = 3.03 (to be confirmed by a test lab)
- In the US, the slot must fit inside a single 6 MHz TV channel
- In France, the band is limited to professional users, whichever part of it is used
- Shared with digital TV everywhere: the emitter's listen-first scan is essential
- Certification per market: CE, FCC, ISED, Anatel

### Channel plan (Proposed)

Two slots per 6 MHz TV channel, with 0.24 MHz gaps at the edges and between them. For US TV channel n (14 to 36), the slot centres in MHz are:

- Slot A: 470 + 6 × (n − 14) + 1.56
- Slot B: 470 + 6 × (n − 14) + 4.44

The four sub-carriers sit at −0.99, −0.33, +0.33 and +0.99 MHz from the slot centre.

- 46 possible slots, from 471.56 to 606.44 MHz. The emitter transmits on one; the three spares are only monitored
- In Europe, TV channels are 8 MHz wide: 12 of the 46 slots straddle two of them and need both to be free. The grid stays the same, with no region setting
- The pod's 12 MHz harmonics (480, 492 … 600 MHz) fall on the second sub-carrier of 11 of the B slots. If tests show desense, 35 clean slots remain
- No guard band between sub-carriers: they share one emitter clock and arrive at similar power

## Radio link

### Per-pod data budget (one sub-carrier)

| Step | QPSK (default) | 16-QAM (high quality) |
| --- | --- | --- |
| Symbol rate | 0.55 Msym/s | 0.55 Msym/s |
| Bandwidth per sub-carrier | 0.66 MHz | 0.66 MHz |
| Gross rate | 1.10 Mbit/s | 2.20 Mbit/s |
| Code rate | 4/5 | 2/3 |
| After the code | 0.88 Mbit/s | 1.47 Mbit/s |
| After about 15 % sync and pilots | 748 kbit/s | 1,247 kbit/s |
| Used by the codec, two audio channels | 672 kbit/s (12/10/6/0 bits) | 1,152 kbit/s (18/16/14/0 bits) |
| Left | 76 kbit/s | 95 kbit/s |

- About 34 kbit/s of what is left is needed for the CRC, tail bits, data channel and codec recovery (estimate). The rest is padding: about 42 kbit/s in QPSK and 61 kbit/s in 16-QAM
- 15 % of sync and pilots is enough for the two emitter antennas: in simulation, the real receiver is only 0.2 to 0.5 dB worse than a perfect one
- A bit-by-bit frame layout must confirm that everything fits

### Modes

- Stereo or 2 × mono per sub-carrier. The sync tells each pod which channel is its own
- QPSK for range and difficult venues; 16-QAM for a lighter compression. Pods have no return link, so the technician chooses
- The frame header is always sent in QPSK and gives the modulation, code rate, codec allocation and stereo or 2 × mono

### Link budget

FSPL (dB) = 20 log10(d in m) + 20 log10(f in MHz) − 27.55

- At 600 MHz: 48 dB at 10 m, 62 dB at 50 m, 68 dB at 100 m; doubling the distance adds 6 dB
- Received at 100 m: about −49 dBm (50 mW ERP, 0 dBi, free space)
- The 50 mW is shared by the four sub-carriers (TBC), so each pod receives 6 dB less: about −55 dBm
- Pod sensitivity over one 0.55 Msym/s sub-carrier: about −101.8 dBm in QPSK and −96.2 dBm in 16-QAM (simulated, for 0.1 % of frames lost, with a 6 dB noise figure and 5 % EVM)
- Margin at 100 m for body shadowing, walls and fading: about 47 dB in QPSK and 41 dB in 16-QAM
- After about 15 dB for the body and 10 dB for a small antenna (assumed), about 22 dB is left for fading in QPSK and 16 dB in 16-QAM
- At 30 m, the free-space loss is about 58 dB, which leaves about 10 dB more than at 100 m for the walls

![FSPL (dB) vs distance (m) at 600 MHz, free space only](images/fspl_600MHz.svg)

### Simulation results

Octave model in [CoolPackReceiver/Simulation/intrication_link](../../CoolPackReceiver/Simulation/intrication_link/README.md), with its output in [trace.txt](../../CoolPackReceiver/Simulation/intrication_link/trace.txt). Constraint length 5.

Cuts in a 30-minute show, performer walking at 100 m, with the body and antenna losses above (fades only, echo distortion not included):

| Emitter antennas | QPSK, no direct path | QPSK, direct path | 16-QAM, no direct path | 16-QAM, direct path |
| --- | --- | --- | --- | --- |
| 1 | 646 | 81 | 1,476 | 158 |
| 2 | 7 | 0 | 45 | 0 |

With the body in the worst direction and no direct path, two antennas still leave about 100 cuts in QPSK at 100 m, and 78 at 30 m behind walls.

Frames lost because of echoes, with two emitter antennas and 10 dB of margin (no direct path, so rather pessimistic):

| Echo spread (rms) | QPSK | QPSK with equaliser | 16-QAM | 16-QAM with equaliser |
| --- | --- | --- | --- | --- |
| 100 ns | 0.3 % | 0.1 % | 2.2 % | 0.2 % |
| 200 ns | 1.8 % | 0.5 % | 14 % | 1.6 % |
| 400 ns | 14 % | 3.6 % | 63 % | 9 % |

![Frames lost against echo spread, with and without the equaliser](../../CoolPackReceiver/Simulation/intrication_link/fig5_echoes.png)

- At 700 MHz, NIST measured averages of 50 to 240 ns without a direct path, over 50 to 140 m in a city
- More power does not help: at 200 ns, 16-QAM still loses about 14 % of the frames with 30 dB of margin
- At the sensitivity limit without echoes, the equaliser always on would lose 21 % of the frames in QPSK, against 0.8 % without it. Choosing in each frame brings this to 3.3 %

### Robustness without a return link

- No retransmission: robustness comes from the code and short interleaving; lost frames are covered by silence
- The emitter announces channel changes in advance on the data channel
- Fades can last about 20 ms at walking speed, far longer than any interleaving allowed by the 5 ms latency. They are covered by the link margin and the emitter's two antennas; the pod has one antenna
- The 50 mW limit applies to both emitter antennas together (TBC)
- List of forbidden channels where the pod's own clock harmonics fall; the emitter must apply it when it chooses its channel and spares

### Data channel

- Sent inside each mix's signal, in frames marked by a specific header
- Identification sequence: given to the pod at sync, then used to recognise its emitter. Proposed rate: at least every 10 ms
- Three spare channels, kept up to date by the emitter's scan
- Channel changes, announced before the move. The emitter only moves to a spare already announced (Proposed)
- It must not replace audio frames, or the sound would be cut

### Finding the emitter again

1. The pod goes silent. If the loss lasts 3 ms or more, it starts searching at once.
2. It listens to the last channel first, without retuning, then to the three spares: about 0.08 s in total.
3. It then searches the rest of the band, up to 46 slots of the channel plan. After every four channels, it checks the last one again (Proposed), so a short fade never costs a full search.

The whole search takes about 1.2 s, well within the 5 s required. These times assume 20 ms per channel (tuner settling plus detection), to be measured.

### Spectrum monitoring in the emitter

- Before the show, while silent: a channel is free below −90 dBm
- While transmitting: a channel is occupied from −60 dBm
- The emitter's own signal arrives at about −8 dBm (50 mW, 25 dB between the transmit and receive paths assumed), so at least 52 dB must be removed, plus some margin
- A copy of the power amplifier's output is a better correlation reference than the ideal signal, because it includes the amplifier's distortion (Proposed)
- Scanning other channels while checking its own takes a second receiver, or one that alternates and reacts more slowly (to be chosen)

## Audio codec

- 4-band filter bank at 48 kHz (bands of 6 kHz) with ADPCM per band; 18–24 kHz band gets no bits (outside 20 Hz–18 kHz). 18 kHz is the edge of the third band, so the response is allowed to be 3 dB down there
- Constant bit rate; added delay about 0.7–1.3 ms
- Allocation 12/10/6/0 bits per sub-band sample: 336 kbit/s per channel (3.4:1 overall, about 2.6:1 on the bands kept). This is the most that QPSK can carry, give or take one bit
- Lighter allocation for 16-QAM: 18/16/14/0 bits, 576 kbit/s per channel (2:1). Each extra bit lowers the codec noise in its band by about 6 dB
- Lost frames: silence with a short fade, to avoid clicks. The predictor state is resent regularly so that the decoder can restart; since silence is accepted, it does not have to be in every frame (Proposed)

## Pod hardware

### Receive chain (single board)

Antenna (single) → ESD and band filter → LNA → low-IF tuner → I/Q baseband and anti-alias filters → AGC → MCU ADCs (dual mode, simultaneous I/Q, 2.5 MS/s) → digital down-conversion → decimating FIR → matched filter → timing recovery → frame sync → carrier recovery → Alamouti combining and short equaliser → soft QPSK / 16-QAM demapper → Viterbi → CRC → sub-band ADPCM decoder → EQ and digital limiter → DAC → linear headphone amplifier (100 mW per ear) → hardware limiter (10 mW per ear) → earphone jack; in parallel, USB audio to a computer

### Work split on the STM32U3B5

| HSP (block functions, 32-bit float) | CPU (Cortex-M33, 96 MHz) |
| --- | --- |
| Down-conversion and decimation filters | Timing and carrier recovery loops |
| Matched filter (about 30 % of the HSP) | Demapper, Viterbi |
| Equaliser (about 28 % of the HSP, estimate) | Choice, in each frame, between equaliser and plain combining |
| Codec synthesis filter bank | Frame sync, CRC, ADPCM decoding |
| Optional EQ (8-band stereo about 3–4 %) | Peak limiter, USB audio, battery management |

- HSP tasks are not preempted: keep audio blocks short (16–32 samples, 0.3–0.7 ms) and count block delays in the latency budget
- The equaliser needs the whole frame, then adds about 0.3 ms (estimate), to be counted in the latency budget
- The equaliser uses only real matrix products and one 12 × 12 inverse per frame, in 32-bit floats, which are standard HSP functions. A second pass or a wider window would take 80 % of the HSP or more, for a small gain
- Shared HSP memory (BRAM) is 16 KB for all buffers and coefficients
- Main risk: CPU load of the loops at 0.55 Msym/s and of the Viterbi, at 0.88 Mbit/s decoded in QPSK and 1.47 Mbit/s in 16-QAM. Mitigation: constraint-length-5 code, equaliser on the HSP, and a benchmark on the first pod board

### ADC and front-end requirements

- 12-bit ADC (about 10.9 ENOB assumed, TBC): about 73 dB available in the signal band versus about 27 dB needed for QPSK and 35 dB for 16-QAM, peaks and AGC margin included
- Front end tuned to the pod's own sub-carrier (low IF)
- Anti-alias rejection about 40 dB where signals would fold into the wanted band (30 dB was enough for QPSK alone)
- AGC holding the signal 12–15 dB below ADC full scale
- Enough gain that receiver noise sits about 10 dB above the ADC noise floor
- ADC driver able to settle at 2.5 MS/s, close to the MCU pins

### 16-QAM readiness of the radio hardware (Proposed values, to be simulated)

16-QAM carries information in the amplitude as well as the phase, so the receive chain must be cleaner and more linear than for QPSK.

| Item | Target | Why |
| --- | --- | --- |
| Receiver error (EVM), whole chain | 5 % rms or less (−26 dB) | Costs only about 0.2 dB of sensitivity |
| Tuner phase noise, integrated outside the carrier loop | 1.5° rms or less | Phase errors confuse the outer points |
| I/Q image rejection, after digital correction | 35 dB or more | At low IF, the image is a neighbouring sub-carrier |
| Intermodulation in the wanted band | −35 dB or less | Neighbouring sub-carriers and TV signals mix in the front end |
| Gain ripple over the 0.66 MHz | 1 dB or less before the equaliser | Keeps the equaliser short |
| AGC | Gain changes only between frames, in steps of 1 dB or less | A gain step inside a frame looks like a wrong amplitude |
| Timing error after recovery (Proposed) | 1 % of a symbol or less (about 18 ns) | An error of 3 % alone gives 4.8 % EVM in simulation |
| Strongest input | About −10 dBm without compression, with an LNA bypass or attenuator | Pod about 1 m from the emitter at 50 mW |

### Audio output

- 100 mW into 16 Ω needs about 1.8 V peak and 110 mA peak; 10 mW needs about 0.6 V and 35 mA
- 90 dB of signal-to-noise ratio at 10 mW means about 100 dB relative to the amplifier's 100 mW
- The hardware limiter must not distort below its limit, nor raise the output impedance seen by the earphones

### USB-C

- Charging, and USB Audio Class input (stereo 48 kHz / 24-bit, asynchronous, pod clock as master)
- Sync from the control software: frequency, mix and identification sequence
- Firmware update

## PCB and routing guidelines

### Board constraints

- MCU clock harmonics in band: 96 MHz × 5 and 6 = 480 and 576 MHz
- USB full speed runs during reception: 12 MHz harmonics every 12 MHz across the band
- Charger and DC-DC switching edges reach UHF
- The headphone cable acts as an antenna (RF ingress and radiated noise)
- Antenna at 470 MHz: a quarter-wave is about 16 cm; the board ground is part of the antenna
- Desense target: spurs at the LNA input below about −110 dBm in the pod's channel

### Grounding

- One solid, unbroken ground plane; no analog/digital ground split
- Separate by placement: RF/analog zone on one side, digital/power zone on the other; MCU on the border with its ADC pins facing the analog zone
- Power rails may be split (separate LDOs for tuner, ADC and digital); the ground is never split
- Never route a signal across a gap in its reference plane

### Stack-up and substrate

- Standard high-Tg FR-4 with controlled impedance; no Rogers or hybrid stack-up needed at 470–608 MHz
- 4 layers minimum: L1 components, RF, analog, short digital; L2 solid ground; L3 power and slow signals; L4 digital with ground fill stitched to L2. 6 layers if the MCU fan-out needs it
- Thin L1–L2 dielectric for narrow 50 Ω lines and tight return paths
- ENIG finish

### Placement

- Signal order in a straight line: antenna connector → ESD and filter → LNA → tuner → baseband filters → MCU ADC pins → MCU digital → audio DAC and amplifier → headphone jack
- USB-C, charger, battery and DC-DC in the corner furthest from the antenna and LNA
- All cables enter at the board edge, filtered at the connector

### Routing (EMC mindset)

1. For every net, ask where the return current flows and through which loop
2. Classify nets. Victims: antenna, LNA input, tuner, I/Q baseband, ADC inputs, crystals. Aggressors: MCU clock, USB, DC-DC and charger, audio amplifier, fast digital lines. No aggressor trace through or under a victim zone
3. Every signal over an unbroken plane; a ground via next to every signal via that changes layer
4. Small loops: decoupling capacitors at the pins with a via straight to ground; small NP0 capacitors near the tuner, self-resonance close to the band
5. RF lines: 50 Ω grounded coplanar waveguide with via rows on both sides; short; pads for tuning networks at the antenna and LNA input
6. Shield can over LNA and tuner, footprint surrounded by vias; possibly a second can over the MCU; edge stitching vias every few millimetres near the RF zone
7. I and Q routed symmetrically and close together, ground on both sides; anti-alias RC at the ADC pins
8. Crystals and clocks: short traces with ground guard, far from the RF input
9. Cables: USB with common-mode choke, series resistors, ferrite on VBUS and low-capacitance ESD; headphone jack with RC or ferrite filtering; linear (class-AB/G) headphone amplifier, no class D
10. Routing order: RF first, then analog, then power, then digital

### Verification

- On the first prototype, measure the receiver noise floor per channel with MCU, USB and charger switched on and off one by one
- Channels showing harmonics go into the firmware forbidden-channel list
- On the same prototype, measure the EVM with a 16-QAM test signal, from the weakest to the strongest input, against the targets above

## Open points

- [ ] Benchmark on the first pod board: loops at 0.55 Msym/s, Viterbi (constraint length 5) at 0.88 and 1.47 Mbit/s, equaliser on the HSP
- [ ] Choose a tuner that meets the 16-QAM targets (phase noise, image rejection, linearity) within the pod's cost
- [x] Simulate QPSK 4/5 and 16-QAM 2/3 with Alamouti coding: sensitivity, fading, pilots needed
- [ ] Measure the echo spread in real venues: beyond about 200 ns the equaliser is not enough, above all in 16-QAM
- [ ] Distance needed between the two emitter antennas so that they fade independently
- [ ] STM32U3B5 datasheet: ADC ENOB at 2.5 MS/s; whether the internal op-amps can drive the ADC
- [ ] End-to-end latency budget (5 ms)
- [ ] ETSI EN 300 422-1, FCC Part 15/74, ISED RSS-210, Anatel: WMAS bandwidth and density rules, power limits, emission mask with 0.24 MHz gaps
- [ ] Single antenna design at 470–608 MHz on a card-deck-sized board (63 × 88 mm)
- [ ] Frame layout: CRC, tail bits, identification, spares and codec recovery data within about 76 kbit/s in QPSK
- [ ] Tuner settling and detection time per channel (20 ms assumed). This is also the length of the silence at each channel change
- [ ] Amount of its own signal the emitter can remove (52 dB needed, plus margin)
- [ ] One or two receivers in the emitter
- [ ] Whether the PMSE professional-user restriction fits the target customers

## Sources

- [ARCEP: audio PMSE equipment](https://www.arcep.fr/la-regulation/grands-dossiers-reseaux-mobiles/les-frequences-pour-les-professionnels-de-laudiovisuel-et-du-spectacle/les-equipements-auxiliaires-sonores-de-conception-de-programmes-et-de-radiodiffusion.html)
- [FCC: wireless microphones](https://www.fcc.gov/topic/wireless-microphone)
- [FCC rules, 47 CFR 15.236: power limits, bandwidth and channel density](https://ecfr.io/Title-47/Section-15.236)
- [FCC WMAS final rule, Federal Register, October 2024](https://www.govinfo.gov/content/pkg/FR-2024-10-18/html/2024-23959.htm)
- [ISED: wireless microphone framework](https://www.ised-isde.canada.ca/site/spectrum-management-telecommunications/en/node/1621)
- [ETSI EN 300 422-1 V2.1.2](https://www.etsi.org/deliver/etsi_en/300400_300499/30042201/02.01.02_60/en_30042201v020102p.pdf)
- [NIST Technical Note 1557: echo spread measured at 700 MHz](https://nvlpubs.nist.gov/nistpubs/Legacy/TN/nbstechnicalnote1557.pdf)
- [ST: STM32U3B5](https://www.st.com/en/microcontrollers-microprocessors/stm32u3b5vg.html)
- [ST AN6400: using the HSP](https://www.st.com/resource/en/application_note/an6400-how-to-use-the-hsp-for-executing-dsp-and-cnn-operations-on-stm32-mcus-stmicroelectronics.pdf)
