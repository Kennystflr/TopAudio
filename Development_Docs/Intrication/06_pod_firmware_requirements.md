# 6. Pod firmware requirements

[Back to the index](README.md)

Firmware (software) requirements for the Intrication pod, derived from the [pod requirements](06_pod_requirements.md), the modes of [section 5](05_modes_and_states.md), and the step-7 [analysis](07_analysis.md). The hardware architecture they assume is in the [radio study](radio_study.md). Draft of 26 December 2026, not yet reviewed.

This is step 6 at the firmware level: what the pod's software must do, derived from the system requirements. The [index](README.md) explains the statuses and the check codes (T test, A analysis, D demonstration, I inspection).

- **Source** gives the system requirement, decision (D), section or analysis result each firmware requirement is derived from.
- Target: **STM32U3B5** (Cortex-M33 at 96 MHz with the HSP accelerator); fixed **1 ms** radio frame; the HSP runs the block signal processing and the CPU runs the control loops, decoding and management. (The schematic still shows an STM32U595 — see "Known mismatches" in the [index](README.md).)
- Everything here is **Proposed** until reviewed: it is a first derivation, and no code or board has confirmed it yet.

## 1. Platform and timing

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| PLT-1 | The firmware shall run on the STM32U3B5, using the HSP for the block signal-processing functions and the Cortex-M33 for the control loops, decoding and management. | Fits the processing and power budget | D7 | Must | A | Proposed |
| PLT-2 | The firmware shall process the radio in fixed 1 ms frames, aligned to the emitter's frame. | Only the 1 ms frame fits both the audio and the 5 ms latency | Analysis result 1 | Must | T | Proposed |
| PLT-3 | The pod's share of the end-to-end delay, from the input of a frame to the earphone output, shall be at most 1.9 ms. | Latency split of SND-2 | SND-2, analysis latency | Must | T | Proposed |
| PLT-4 | HSP signal-processing blocks shall run to completion without pre-emption, on audio blocks of 16 to 32 samples (0.3 to 0.7 ms), counted in the latency budget. | HSP tasks are not preemptible | Radio study work split | Must | A | Proposed |
| PLT-5 | In the reference case (Receive, QPSK, equaliser off) the firmware shall leave at least 20 % of the 96 MHz CPU free. | Headroom over the 64 % estimated for the length-5 Viterbi | Analysis processor load | Should | T | Proposed |
| PLT-6 | All signal-processing buffers and coefficients shall fit within the 16 KB of shared HSP memory. | Hardware limit | Radio study work split | Must | A | Proposed |
| PLT-7 | The firmware shall hold a forbidden-channel list (the pod's own clock harmonics, e.g. 480 and 576 MHz and the 12 MHz USB comb) and shall never tune to or dwell on a forbidden channel while searching. | Self-interference would be heard as dropouts | Radio study board constraints and verification | Must | T | Proposed |

## 2. Modes and state machine

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| MDE-1 | The firmware shall implement the pod modes Off, Boot, Unsynced, Sync, Search, Receive, Update and Fault, with the transitions of section 5. | Defined behaviour | Section 5 | Must | T | Proposed |
| MDE-2 | On power-on the firmware shall enter Boot; from Boot it shall go to Search if a valid sync is stored, else to Unsynced. | Startup | Section 5 | Must | T | Proposed |
| MDE-3 | The firmware shall treat Charging, USB audio and Low battery as conditions that may hold in any mode, not as modes. | They can be true at the same time as a mode | Section 5 | Must | T | Proposed |
| MDE-4 | USB audio shall carry sound only while in Receive. | The mix only exists in Receive | Section 5, USB-2 | Must | T | Proposed |
| MDE-5 | Fault and Off shall be reachable from every mode; Fault shall be left only by a restart. | Failure handling | Section 5 | Must | T | Proposed |
| MDE-6 | The firmware shall provide no sleep mode, and shall not leave Search by switching off unless the battery is empty. | A pod lost during a show is worse than one that uses more battery | Section 5, PWR-6 | Must | T | Proposed |
| MDE-7 | A sync shall start only on a request from the control software over USB-C; connecting to a charger or another computer shall not start a sync. | Avoids accidental changes | Section 5, SYN-5 | Must | T | Proposed |
| MDE-8 | Switched on with a stored sync and the emitter in range, the firmware shall reach Receive (first sound) within 5 s. | Quick restart on stage | MOD-1 | Should | T | Proposed |

## 3. Radio receive and demodulation

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| RXP-1 | In Receive the firmware shall run the receive chain: digital down-conversion, decimating FIR, matched filter, timing and carrier recovery, frame sync, Alamouti combining, optional equaliser, soft demapping, Viterbi decoding and CRC. | Recover the mix | D3, D14, radio study receive chain | Must | T | Proposed |
| RXP-2 | The default mode shall be single-carrier QPSK, root-raised-cosine roll-off 0.2, with a rate-4/5 constraint-length-5 convolutional (Viterbi) decoder. | Robust within the CPU budget; length 7 does not fit | D3, analysis result 5 | Must | T | Proposed |
| RXP-3 | The firmware shall read the always-QPSK frame header and apply the modulation, code rate, codec allocation and stereo or 2-by-mono setting it carries. | The header defines how to decode the frame | Radio study modes | Must | T | Proposed |
| RXP-4 | The firmware shall support 16-QAM with a rate-2/3 code as a header-selected mode. This mode may be delivered in a later firmware release. | 16-QAM readiness without a board change | D16 | Should | T | Proposed |
| RXP-5 | Each frame the firmware shall choose between the short equaliser and plain Alamouti combining, using the equaliser only in the frames where it improves the estimate. | The equaliser helps only sometimes and costs HSP | D17 | Should | T | Proposed |
| RXP-6 | The firmware shall tune only to the pod's own sub-carrier (low-IF front end). | A pod hears a single sub-carrier | D5, D10 | Must | T | Proposed |
| RXP-7 | The firmware shall command the AGC so the gain changes only between frames, in steps of 1 dB or less. | A mid-frame gain step looks like a wrong amplitude, above all in 16-QAM | Radio study 16-QAM readiness | Should | T | Proposed |
| RXP-8 | A frame that fails its CRC shall be treated as lost; no audio shall be played from it. | Never play corrupt audio | SND-1, LNK-6 | Must | T | Proposed |

## 4. Data channel and emitter identification

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| DAT-1 | The firmware shall decode the data channel carried inside its mix, marked by its header, without dropping audio frames. | Data must not cut the sound | D10, radio study data channel | Must | T | Proposed |
| DAT-2 | Over each 10 ms group the firmware shall read the emitter identification sequence (about 32 bits), the three spare channels (about 18 bits), any next-channel and countdown (about 14 bits), the mix and flags (about 10 bits) and the group error check (about 16 bits). | Fields fit the 90 data bits per group | Analysis data rate | Must | T | Proposed |
| DAT-3 | In Receive the firmware shall play only frames from the emitter whose stored identification sequence matches. | Several sets may share one venue | LNK-4 | Must | T | Proposed |
| DAT-4 | The firmware shall keep the three most recent spare channels. | Fast recovery | LNK-8, EMI-2 | Must | T | Proposed |
| DAT-5 | On a channel-change announcement the firmware shall move to the announced channel at the countdown, with an earphone silence of at most 30 ms. | The cut must stay short | LNK-5, EMI-3 | Must | T | Proposed |
| DAT-6 | The firmware shall accept a move only to a channel already announced as a spare. | Matches the emitter rule and makes fast recovery possible | EMI-4 | Should | T | Proposed |

## 5. Search and re-acquisition

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| SCH-1 | If the signal is lost for less than 3 ms, the firmware shall cover the gap with silence and stay in Receive. | Short fades are frequent | LNK-6 | Must | T | Proposed |
| SCH-2 | If the signal is lost for 3 ms or more, the firmware shall start searching at once: the last channel without retuning, then the three spares, then the rest of the 470 to 608 MHz channel plan (up to 46 slots), skipping forbidden channels. | Fast recovery without a new sync | LNK-8, D11 | Must | T | Proposed |
| SCH-3 | While searching the rest of the band, the firmware shall re-check the last channel at least every 0.1 s. | A short fade must not cause a long silence | LNK-9 | Must | T | Proposed |
| SCH-4 | The firmware shall allow about 20 ms per channel (tuner settling plus detection) and shall read the identification within about 12 ms once a channel is present. | Search-time budget | Analysis search time | Should | T | Proposed |
| SCH-5 | When the emitter has moved to one of the three spares, the firmware shall play again within 0.5 s of the loss. | Short silence on stage | LNK-10 | Must | T | Proposed |
| SCH-6 | When the emitter has moved to any other channel, the firmware shall play again within 5 s of the loss. | Bounded silence | LNK-11 | Should | T | Proposed |
| SCH-7 | While searching, the firmware shall keep the earphone output silent apart from the battery warning sounds, and shall not switch the pod off unless the battery is empty. | No burst of noise; never lost during a show | LNK-7, PWR-6 | Must | T | Proposed |

Note: the whole search is about 1.2 s worst case over the 46-slot channel plan, well within the 5 s required.

## 6. Audio codec and loss concealment

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| COD-1 | The firmware shall decode the 4-band sub-band ADPCM codec (6 kHz bands, allocation 12/10/6/0 bits in QPSK, 18/16/14/0 bits in 16-QAM, as signalled). | Our own low-delay codec | D8, radio study codec | Must | T | Proposed |
| COD-2 | Codec decoding and its filter bank shall stay within the pod's share of the latency budget (about 0.7 to 1.3 ms added by the codec, both sides). | Latency | Analysis latency | Must | T | Proposed |
| COD-3 | On a lost or CRC-failed frame the firmware shall output silence with a short fade, with no clicks, and shall resume cleanly once the codec state is next received. | Avoid clicks and bursts | D8, D11, SAF-3 | Must | T | Proposed |
| COD-4 | The firmware shall restart the codec predictors from the periodic recovery state, which is not sent in every frame; sound may therefore return up to 10 ms after the signal. | Only about 50 data bits per frame are free | Analysis data rate | Should | T | Proposed |
| COD-5 | If an output equaliser is enabled, it shall run on the HSP (about 3 to 4 %) and keep the overall response within SND-3 and SND-4. | Tune the response without overloading the HSP | SND-3, SND-4, radio study work split | Should | A | Proposed |

## 7. Audio output, volume, limiter and warnings

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| AUD-1 | In Receive the firmware shall drive the audio output path to play the mix assigned at the last sync. | Each performer has their own mix | SND-1 | Must | T | Proposed |
| AUD-2 | The firmware shall provide a listening-volume control spanning 70 dB, set from the performer's control. | Personal comfort | SND-9, I9 | Must | T | Proposed |
| AUD-3 | The firmware shall include a digital peak limiter behind the 10 mW hardware limiter as a second limiter, and shall never be the only thing protecting hearing; the hardware limiter stays authoritative whatever the firmware state. | Backup protection; hardware is independent of firmware | SAF-2, analysis FMEA (limiter) | Must | T | Proposed |
| AUD-4 | On any mode change, or loss or recovery of the signal, the firmware shall keep the output transient below the SAF-3 limit (proposed 6 mV peak) above the wanted sound, for example by ramping or muting. | No clicks or bursts of noise | SAF-3 | Must | T | Proposed |
| AUD-5 | The firmware shall generate the two distinct battery warning sounds and mix them into the earphones while continuing to play the mix. | The performer still needs the mix | IND-3, IND-5, IND-9 | Must | T | Proposed |
| AUD-6 | When the battery is empty, the firmware shall fade the output to silence before power is removed. | No burst of noise at shutdown | PWR-5 | Must | T | Proposed |

## 8. USB: audio, sync and update

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| USW-1 | Over USB-C the firmware shall present a driver-free USB Audio Class input device: stereo, 24-bit, 48 kHz, asynchronous, with the pod as clock master. | Works on any computer | USB-1, D9 | Must | T | Proposed |
| USW-2 | While streaming its mix over USB, the firmware shall keep playing the same mix in the earphones. | Both uses at once | USB-2 | Must | T | Proposed |
| USW-3 | On a sync request from the control software, the firmware shall store the frequency, the mix and the emitter identification sequence, replacing any previous sync, and shall then enter Search. | Assigns the pod | SYN-1, SYN-2 | Must | T | Proposed |
| USW-4 | If a sync fails, the firmware shall keep the previous sync and return to the mode it was in before. | A failed sync must not lose a working pod | SYN-3 | Must | T | Proposed |
| USW-5 | The firmware shall keep the sync in non-volatile memory so it survives power-off and an empty battery, and shall not change it when merely charging or connected to another computer. | Ready for the next show | SYN-4, SYN-5 | Must | T | Proposed |
| USW-6 | The firmware shall accept a firmware update over USB-C only in Unsynced or Search, and shall refuse an update while in Receive. | Never update during a show | MOD-2, MOD-4 | Must | T | Proposed |
| USW-7 | A firmware update shall be fail-safe: an interrupted update shall leave a working firmware that still starts, for example with two images or a protected bootloader. | No dead pods | MOD-3 | Must | T | Proposed |

## 9. Power, battery and charging

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| PWS-1 | The firmware shall read the fuel gauge and report the state of charge within ±2 % of full capacity when below 20 %. | The 5 % warning needs an accurate gauge | PWR-4 | Must | T | Proposed |
| PWS-2 | The firmware shall allow full operation in every mode while charging. | Use at a desk | PWR-3 | Must | D | Proposed |
| PWS-3 | The firmware shall monitor battery voltage, current and temperature and command the battery to disconnect if any leaves its safe range. | Fire risk | SAF-4 | Must | T | Proposed |
| PWS-4 | In Search the firmware shall not switch the pod off unless the battery is empty. | Never lost during a show | PWR-6 | Must | T | Proposed |
| PWS-5 | When the battery is empty, after the fade of AUD-6, the firmware shall switch the pod off. | Clean shutdown | PWR-5 | Must | T | Proposed |
| PWS-6 | The firmware shall not prevent the 6 h play time (PWR-1) or the empty-to-80 %-in-1 h charge (PWR-2), for example through needless polling or wakeups. | Battery life and charge time | PWR-1, PWR-2 | Should | A | Proposed |

## 10. Indications

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| LED-1 | While the charge is between 5 and 20 %, the firmware shall light the red LED steadily. | First warning | IND-2 | Must | T | Proposed |
| LED-2 | When the charge falls to 20 %, the firmware shall play the first warning sound. | LEDs on a belt are hard to see | IND-3 | Must | T | Proposed |
| LED-3 | While the charge is below 5 %, the firmware shall blink the red LED slowly (1 Hz, TBC). | Last warning | IND-4 | Must | T | Proposed |
| LED-4 | When the charge falls below 5 %, the firmware shall play the second, different warning sound. | Last warning | IND-5 | Must | T | Proposed |
| LED-5 | If the signal is lost for more than 5 s, the firmware shall blink the red LED fast (4 Hz, TBC). | Something is wrong | IND-6 | Must | T | Proposed |
| LED-6 | While in Unsynced or Fault, the firmware shall blink the red LED fast and so tell the performer a sync or a restart is needed. | Something is wrong; no screen for now | IND-7, section 5 | Must | T | Proposed |
| LED-7 | When a fast blink and a battery indication apply together, the firmware shall show the fast blink. | One LED, one message | IND-8 | Must | T | Proposed |

## 11. Fault handling, watchdog and self-test

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| FLT-1 | At Boot the firmware shall test itself and load the stored sync; a failed self-test shall take it to Fault. | Defined start-up | Section 5 | Must | T | Proposed |
| FLT-2 | A watchdog shall restart the firmware if it freezes, so the pod returns to working firmware within 5 s. | Firmware freeze risk | Analysis FMEA (firmware freezes), MOD-1 | Must | T | Proposed |
| FLT-3 | In Fault the firmware shall indicate the fault (fast blink) and shall be left only by a restart. | Clear failure signal | Section 5, IND-7 | Must | T | Proposed |
| FLT-4 | At Boot the firmware shall check the running image and fall back to the known-good image if the check fails. | No dead pods | MOD-3 | Must | T | Proposed |

## Timing and resource budget

From the step-7 [analysis](07_analysis.md), for the firmware to meet:

- Radio frame fixed at 1 ms; ten frames make a 10 ms data group.
- Pod latency share 1.9 ms, within an end-to-end 4.1 ms (low-delay parts) to 5.0 ms (ordinary parts).
- CPU: length-5 Viterbi about 64 % (87 % with the equaliser); length-7 does not fit.
- HSP: 16 KB shared memory; audio blocks of 16 to 32 samples.
- Search: about 1.2 s worst case over 46 slots, well within the 5 s required; 20 ms per channel (to be measured).
- Data per 10 ms group: about 90 bits of control and 410 bits of codec-recovery state.

## Traceability

**System requirements met mainly in firmware:** SND-1, SND-2 (pod share), SND-9; SAF-3, and the firmware side of SAF-2 and SAF-4; all of LNK except LNK-13; all of SYN; PWR-3 to PWR-6 (and the firmware must not block PWR-1, PWR-2); IND-2 to IND-9; USB-1, USB-2; MOD-1 to MOD-4; and the pod side of EMI-2 to EMI-4.

**Hardware-only, not allocated to firmware:** SAF-1 (amplifier headroom), the 10 mW limiter of SAF-2 (hardware; the firmware adds a second one), SND-3, SND-5, SND-6, SND-7, SND-10 (jack), LNK-13 (no transmitter), MEC-1 to MEC-4, ENV-1 to ENV-3, REG-1 to REG-4. SND-4 and SND-8 depend on the codec, which the firmware decodes.

**Withdrawn:** IND-1 (four battery LEDs), replaced by the single red LED.

## Open points (software)

- [ ] RTOS or bare-metal choice and HSP/CPU scheduling. Confirm Zephyr or a bare-metal scheme built around the 1 ms frame.
- [ ] Benchmark the loops at 0.55 Msym/s, the Viterbi (length 5) at 0.88 and 1.47 Mbit/s, and the equaliser on an STM32U3B5 board (confirms PLT-5).
- [ ] Fix the per-frame and per-group bit layout, confirming the DAT-2 fields within about 76 kbit/s in QPSK.
- [ ] Codec predictor state size (about 68 bits per band) and restart cadence (COD-4), judged by listening.
- [ ] Tuner driver: settling under 8 ms, and whether the tuner gives I and Q or a single low-IF output.
- [ ] Confirm the TBC and TBD values used here: LED blink rates (1 and 4 Hz), SAF-3 peak (6 mV), LNK-5 silence (30 ms).
- [ ] USB Audio Class descriptors, and the sync protocol agreed with the control software.
- [ ] Update mechanism (two images or protected bootloader) and image signing. Control-application and update security is marked "left for later" in the pod requirements.
