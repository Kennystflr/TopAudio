# 7. Analysis (first draft)

[Back to the index](README.md)

> **Older radio values.** This draft was written before the last update of the [radio study](radio_study.md), which is right wherever the two differ:
> the symbol rate is now 0.55 Msym/s and the QPSK code 4/5 (here 0.54 and 3/4), the pod keeps **one** antenna and the emitter has two (here two on the pod),
> and the pod **needs** an equaliser, run on the HSP (here "can probably be dropped"). The pod sensitivity is now simulated at −101.8 dBm in QPSK (here −95 dBm).

First draft of step 7, 25 December 2026: budgets, trade studies and risks, mainly for the pod. No component is chosen yet, so most figures are estimates. Everything here is **Proposed** until reviewed. The calculations are in `CoolPackReceiver/Simulation/step7_python`.

## What the analysis shows

| # | Result | Consequence |
| --- | --- | --- |
| 1 | Only a 1 ms radio frame works. At 0.5 ms the audio does not fit; at 2 ms the 5 ms latency is lost | Fix the frame at 1 ms |
| 2 | Latency comes to 4.1 ms with low-delay converters, but 5.0 ms with ordinary ones | Choose low-delay audio converters on both sides |
| 3 | With one antenna, LNK-2 and LNK-3 are at risk when the performer's body is in the way | Plan two antennas in the pod |
| 4 | The radio tuner uses most of the battery, and the parts found are power-hungry or no longer made | Choose the tuner first |
| 5 | The error-correcting decoder planned in the study (constraint length 7) overloads the processor; the shorter one (5) fits | Use constraint length 5, and test it early |
| 6 | The audio chip in the design guidelines gives about 40 mW per ear, not 100 mW | Add an amplifier, or lower SAF-1 |

Size, mass and battery life look reachable.

## Data rate and radio frame

Basis: 0.54 Msym/s, QPSK, rate-3/4 code, 336 kbit/s per audio channel. Assumed per frame: 24 synchronisation symbols, 16 pilot symbols per ms, 16 bits of error check, 8 bits of header and 4 closing bits.

| Frame length | Useful bits | Audio | Checks and header | Left for data |
| --- | --- | --- | --- | --- |
| 0.5 ms | 357 | 336 | 28 | **−7: does not fit** |
| **1 ms** | **750** | **672** | **28** | **50 bits (50 kbit/s)** |
| 2 ms | 1536 | 1344 | 28 | 164 bits (82 kbit/s) |

This replaces the earlier estimate of 16 kbit/s, which assumed 15 % of framing.

Ten frames make a 10 ms group with 500 data bits:

- **About 90 bits:** identification (32), three spares (18), next channel and countdown (14), mix and flags (10), error check (16)
- **About 410 bits:** state that lets the codec restart after a loss, or about 68 bits for each of its six active bands

Sending that state in every frame would take at least 192 bits, and only 50 are free. After a loss, the sound therefore returns up to 10 ms after the signal. The codec must use a simple predictor whose state fits in 68 bits per band.

**Search time.** A pod reads the identification within 12 ms at worst. The 20 ms per channel then leaves 8 ms for the tuner to settle.

## Latency

| Step | Ordinary parts (ms) | Low-delay parts (ms) |
| --- | --- | --- |
| Emitter audio converter | 0.35 | 0.15 |
| Codec filter banks, both sides | 1.00 | 0.70 |
| Filling the frame | 1.00 | 1.00 |
| Coding and modulation | 0.10 | 0.05 |
| Time on air | 1.00 | 1.00 |
| Pod filters and block processing | 0.40 | 0.30 |
| Demodulation and decoding | 0.50 | 0.50 |
| Output buffer | 0.25 | 0.20 |
| Pod audio converter | 0.44 | 0.15 |
| **Total** | **5.04** | **4.05** |

The 0.44 ms is the default filter of the audio chip in the design guidelines: 21 samples at 48 kHz. The other values are assumptions.

**Proposed split of SND-2:** emitter 1.8 ms, time on air 1.0 ms, pod 1.9 ms, reserve 0.3 ms.

## Processor load in the pod

Share of the 96 MHz main processor. The cycle counts are assumptions, to be measured on a development board. Filters run on the separate signal processor and are not counted.

| Decoder | Without equaliser | With equaliser |
| --- | --- | --- |
| Constraint length 7 | 119 %: does not fit | 142 %: does not fit |
| **Constraint length 5** | **64 %** | 87 % |

The equaliser can probably be dropped: a symbol lasts 1.85 µs, much longer than the echoes expected in a venue. In a simulation, the shorter code needed about 1 dB more signal.

## Radio link

Basis: 540 MHz, 50 mW ERP shared by the four mixes (11 dBm each), pod sensitivity −95 dBm. A simulation of the shorter code, extended by calculation to one lost frame in a million, gives −98 to −99 dBm, so −95 dBm keeps about 3 dB in reserve.

The body effect comes from measurements of body-worn wireless microphones (ECC Report 286). It includes the antenna: about −10 dB on average, and about −35 dB in the worst direction.

| Case | Received | Margin | Time lost to fading, one antenna | Two antennas |
| --- | --- | --- | --- | --- |
| 100 m, average direction | −62 dBm | 33 dB | 0.05 % | below 0.001 % |
| 100 m, body in the way | −86 dBm | 9 dB | 13 % | 1.6 % |
| 30 m and 10 dB of walls, average direction | −62 dBm | 33 dB | 0.05 % | below 0.001 % |
| 30 m and 10 dB of walls, body in the way | −86 dBm | 9 dB | 12 % | 1.4 % |

The last two columns assume the harshest fading, with no direct path (Rayleigh), and two independent antennas. They are pessimistic in open air. Two antennas placed apart also reduce the body effect itself, which the table does not count.

Even 0.05 % is nearly a second of silence in 30 min, so one antenna is unlikely to pass LNK-2 and LNK-3. Both competitors studied use two: the PSM1000 receiver has twin antennas, and the Sennheiser pod uses adaptive diversity.

**Interference.** The −60 dBm threshold does not protect a pod that receives −86 dBm. N22 and F14 remain necessary.

## Power and battery

Basis: 6 h, 85 % supply efficiency, 20 % of capacity kept for ageing, and the sound constantly at the 10 mW limit, which is the worst case.

| Consumer | Power |
| --- | --- |
| Tuner | 124 to 587 mW |
| Earphone amplifier, both ears at 10 mW | 115 mW |
| Low-noise amplifier | 30 mW |
| Microcontroller and its converters | 12 mW |
| Audio converter, clock, LED, gauge | 15 mW |

| Tuner type | From the battery | Battery needed | Thickness on 50 × 75 mm | Charger power for 80 % in 1 h |
| --- | --- | --- | --- | --- |
| TV tuner (587 mW) | 0.89 W | 1800 mAh, 6.7 Wh | 4.0 mm | 6.1 W |
| Recent TV tuner (486 mW) | 0.77 W | 1600 mAh, 5.8 Wh | 3.4 mm | 5.3 W |
| Mobile-TV tuner (124 mW) | 0.35 W | 700 mAh, 2.6 Wh | 1.5 mm | 2.4 W |

- **PWR-1** is reachable with any of them.
- **PWR-2** needs a USB-C port that gives more than an old 2.5 W computer port, unless the tuner is a low-power one. Using the pod while it charges adds up to 0.9 W.

## Audio levels

| Level into 16 Ω | Voltage | Peak current |
| --- | --- | --- |
| 100 mW (SAF-1) | 1.26 V rms, 1.8 V peak | 112 mA |
| 10 mW limit (SAF-2) | 0.40 V rms, 0.57 V peak | 35 mA |
| Noise for SND-5 | 13 µV rms | – |

- The audio chip in the design guidelines delivers 40 to 47 mW per ear into 16 Ω, so it does not meet SAF-1 alone.
- It is rated at 100 dB of signal-to-noise ratio. SND-5 needs about 100 dB relative to 100 mW, which leaves no margin.
- As the limiter stops at 10 mW, an amplifier of about 40 mW already gives 6 dB of headroom. SAF-1 could be lowered to 40 mW with no audible loss.

## Size and mass

| Part | Thickness | Mass |
| --- | --- | --- |
| Case, two walls | 3 mm | 35 g with its clip |
| Battery and room for swelling | 5 mm | 13 to 33 g |
| Circuit board | 1.6 mm | 25 g with its components |
| Tallest component (earphone jack) | 5 mm | – |
| Clearance | 2 mm | – |
| Antennas and connectors | – | 15 g |
| **Total** | **about 17 mm** | **about 90 to 110 g** |

The Sennheiser pod is 24 mm thick and weighs 125 g with batteries.

## Cost targets for the pod

This splits the $150 of REG-3 into targets. These are not quotes, and the production volume is unknown.

| Item | Target |
| --- | --- |
| Radio: tuner, amplifier, filters | $20 |
| Microcontroller | $8 |
| Audio: converter, amplifier, limiter | $12 |
| Battery, charger, gauge | $15 |
| Circuit board | $8 |
| Case and clip | $20 |
| Connectors and antennas | $7 |
| Assembly and test | $25 |
| Reserve | $35 |
| **Total** | **$150** |

## Trade studies

| Question | Options | Leaning towards |
| --- | --- | --- |
| Frame length | 0.5, 1 or 2 ms | **1 ms**, the only one that fits |
| Decoder | Constraint length 5 or 7 | **5**, for the processor load |
| Pod antennas | One; two with a switch; two receivers | **Two with a switch**. The earphone cable could serve as the second one |
| Tuner | TV tuner; mobile-TV tuner; radio transceiver chip; separate mixer and oscillator | **Open.** Compare power, availability, settling below 8 ms, and output type: many TV tuners give one low-IF output, while D6 expects I and Q |
| Limiter position | After the amplifier; before it, measuring the output | **Before it**, so that nothing is added in series with the earphones |
| Amplifier power | 100 mW; about 40 mW | **40 mW**, if you agree to change SAF-1 |
| Emitter receivers | One that alternates; two | **Two**, to watch its own channel and scan at once. Cost to be checked with the emitter |

## Risks (FMEA)

Severity, likelihood and difficulty of detection go from 1 to 5, and the score multiplies them. The ratings are first guesses, to be reviewed together.

| Failure | Effect | S | L | D | Score | Action |
| --- | --- | --- | --- | --- | --- | --- |
| Interference near a pod, unseen by the emitter | Sound cuts for one performer | 4 | 3 | 4 | 48 | Live scan and forced change; pod-to-emitter data in a later variant |
| Fading, or body in the way | Repeated short cuts | 4 | 5 | 2 | 40 | Two antennas; range test on a prototype |
| Worn earphone jack | Crackling or silence | 4 | 3 | 3 | 36 | Jack rated for many insertions, held by the case |
| Sweat gets in | Corrosion, failure after weeks | 3 | 3 | 4 | 36 | Seals and board coating; set ENV-2 |
| Tuner no longer available | Redesign | 4 | 4 | 2 | 32 | Check supply before choosing |
| Battery overheats or swells | Burn, fire | 5 | 2 | 3 | 30 | Protected and certified cell, temperature sensor (SAF-4) |
| Limiter fails without being noticed | Hearing damage | 5 | 1 | 5 | 25 | Test every pod in production; second limiter in firmware |
| Pod's own clocks disturb reception | Some channels unusable | 4 | 3 | 2 | 24 | Forbidden channel list; shielding |
| Charge measured wrongly | Pod stops without warning | 4 | 2 | 3 | 24 | Charge counter with voltage check (PWR-4) |
| Processor overloaded | Cuts | 4 | 3 | 2 | 24 | Measure early; constraint length 5 |
| Firmware freezes | Silence | 4 | 2 | 2 | 16 | Automatic restart within 5 s (MOD-1) |
| No spare channel left during a show | All performers lose sound | 5 | 2 | 1 | 10 | F5; warn the technician when spares run low |

## Values proposed for the TBDs

| Requirement | Proposed value | Why |
| --- | --- | --- |
| SND-2, pod share | 1.9 ms | Latency split above |
| SAF-2, tolerance | ±1 dB | Achievable with ordinary parts |
| SAF-3, unwanted peak | 6 mV | 40 dB below the limiter |
| LNK-5, silence at a channel change | 30 ms | 20 ms expected, plus reserve |
| EMI-2, spares repeated | every 10 ms | Same group as the identification |
| EMI-3, change announced | 100 ms before | Ten repeats, so one lost message does not matter |
| MEC-2, thickness | 18 mm | 17 mm estimated |
| MEC-3, mass | 125 g | 90 to 110 g estimated |
| REG-1, standards to check | ETSI EN 300 422 and EN 301 489, FCC 15.236, RSS-210, IEC 62368-1, IEC 62133-2 | Radio, EMC, product and battery safety |

The [pod requirements](06_pod_requirements.md) have not been changed.

## What to do first

1. Find a tuner that is still made, uses little power, covers 470–608 MHz and settles in less than 8 ms.
2. Measure the decoder and demodulator on an STM32U3B5 development board.
3. Test reception on a belt with one antenna, then two, at 100 m and behind walls.
4. Listen to the codec with its state sent only every 10 ms.

## Not covered yet

- Emitter: cost, removal of its own signal, and number of receivers
- One radiated power that suits every country, and the professional-user restriction in Europe
- Product lifetime, production volume and control application security

## Sources

- [ECC Report 286: body effect of audio PMSE equipment](https://docdb.cept.org/download/1361)
- [R820T TV tuner: below 178 mA at 3.3 V](https://www.ab9il.net/software-defined-radio/r820T_datasheet.pdf), [no longer produced](https://www.radiolocman.com/datasheet/data.html?di=684209)
- [Si2124 TV tuner: 486 mW, single low-IF output](https://www.mouser.com/datasheet/2/472/Si2124_short-2507988.pdf)
- [MAX2162 mobile-TV tuner: 124 mW, 470–770 MHz](https://www.analog.com/en/products/max2162.html) (the page suggests it is obsolete; to be confirmed)
- [TLV320DAC3203 datasheet](https://ti.com/lit/pdf/slos756) and [reference guide: output power and filter delay](https://ti.com/lit/pdf/slau434)
- [STM32U3B5 datasheet: 20 µA/MHz at 96 MHz](https://static6.arrow.com/aropdfconversion/dfcf81a74453396761010299d1539d731e25b1ca/stm32u3b5cg.pdf)
- [PSM1000 receiver: twin antennas](https://www.adorama.com/shp10rplus.html), [EK IEM G4: adaptive diversity](https://sennheiser.com/en-nz/catalog/products/wireless-systems/ek-iem-g4/ek-iem-g4-e-507855)
- Battery size assumes 450 Wh per litre and 200 Wh per kilogram, typical of small lithium cells
