# 1. Problem framing

[Back to the index](README.md)

## Problem

Professional stereo in-ear monitoring systems, such as the Shure PSM1000, are too expensive. Intrication aims to provide independent stereo monitoring at a much lower cost.

## Mission

Take audio from analogue XLR inputs and play it wirelessly to up to four performers, each with their own stereo mix, with an end-to-end latency of 5 ms or less from the emitter input to the pod's earphone output.

## Users

- **Performers** (musicians and singers) wear the pods. Their trained ears can notice excessive latency.
- **Technicians** (sound engineers or stage technicians) set up and supervise the system.

## System

A portable set made of one emitter and up to four pods. Each pod is a single box worn on the belt. The pod is designed first; the emitter's physical design comes later.

## Key targets

| Subject | Target | Status |
| --- | --- | --- |
| Mixes | Four independent stereo mixes, one per pod | Decided |
| Latency | 5 ms or less, emitter input to earphone output | Decided |
| Audio | Analogue inputs converted at 24-bit / 48 kHz, 20 Hz to 18 kHz bandwidth | Decided |
| Range | 100 m in open air; at least 30 m behind two thin walls | Decided |
| Pod size | Surface of a card deck, about 63 × 88 mm; thickness depends on the battery | Decided; thickness and mass TBD |
| Pod battery life | At least 6 h on one charge | Decided; test conditions in PWR-1 |
| Unit cost | $150 per pod, $200 for the emitter ($800 for a full set) | Decided |

## Sound quality (Approved)

The aim is to match current professional analogue systems, with values that can be measured.

| Criterion | What the performer hears | Target for Intrication | Shure PSM1000 | Sennheiser ew IEM G4 |
| --- | --- | --- | --- | --- |
| Bandwidth | Bass and treble present | 20 Hz to 18 kHz (decided): ±1 dB up to 16 kHz, at most 3 dB down at 18 kHz | 35 Hz to 15 kHz | 25 Hz to 15 kHz |
| Signal-to-noise ratio, A-weighted | No hiss in quiet passages | 90 dB or more | 90 dB | about 90 dB |
| Distortion at 1 kHz | Clean sound | 0.5 % or less | below 0.5 % | 0.9 % or less |
| Stereo separation | Left and right stay distinct | 60 dB or more | 60 dB | Not found |
| Dropouts | No cuts | None audible in 30 min at the range limits, pod worn on the belt | Not published | Not published |
| Codec | Nothing sounds compressed | In a blind test, listeners cannot reliably tell it from the original | Not applicable | Not applicable |

The 1 kHz distortion test does not check the codec at high frequencies, where it uses fewer bits. The blind test covers that.

Sources: [PSM1000 figures](https://www.adorama.com/shp1025clg10.html), [ew IEM G4 set](https://www.sennheiser.com/globalassets/digizuite/41583-en-sp_1158_v2.0_ew_iem_g4_product_specification_en.pdf), [EK IEM G4 pod](https://docs.cloud.sennheiser.com/en-us/ew-iem-g4/ew-iem-g4/ew-iem-g4-ek-technical-data.html)

## Constraints

These choices are imposed on the product, so they are treated as constraints rather than requirements to derive.

- Radio operation only in the UHF band common to the target regions: 470–608 MHz
- One hardware design for Europe and the Americas, with no region setting (one power limit that suits every country, TBC)
- Pods only receive on the UHF link: they send nothing back to the emitter
- Emitter inputs: eight analogue line channels on XLR
- Pod USB-C port used for charging, audio to a computer and sync
- Pod earphone amplifier able to deliver 100 mW per ear, followed by a hardware limiter set to 10 mW per ear

## Out of scope

- Earphones
- Creating the mixes: they are made on the console, and the emitter only carries them (Decided for the first emitter)
- Advanced mixing control, for example through a phone app (to be assessed later)
- Talkback or any other audio from the performer to the technician (Proposed; follows from receive-only pods)

## Kept for future product variants

- **Emitter with AES50 input:** makes the mixes in the emitter from the console's raw digital channels. I2 and F12 are withdrawn until then
- **Pod with a screen**
- **Pod that sends data to the emitter** to report a problem
