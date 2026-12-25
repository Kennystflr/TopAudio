# 6. Pod requirements

[Back to the index](README.md)

Requirements for the Intrication pods, by level. The needs (N) are in [section 2](02_stakeholder_needs.md), the failures (F) in [section 3](03_concept_of_operations.md), the interfaces (I) in [section 4](04_context_and_interfaces.md), the constraints in [section 1](01_problem_framing.md) and the modes in [section 5](05_modes_and_states.md). The [index](README.md) explains the statuses.

## System

What the pod must do, seen from the outside. The emitter behaviour that the pod relies on is listed at the end of this section.

- **Source** gives the need, failure, interface or section each requirement comes from.
- **Check** is the verification method: T for test, A for analysis, D for demonstration, I for inspection.
- **Reference conditions**, unless stated otherwise: 25 °C, both ears loaded with 16 Ω (TBC), a full charge, and a strong radio signal.

### Sound

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| SND-1 | While in Receive, the pod shall play the stereo mix assigned to it at its last sync. | Each performer has their own mix | N1 | Must | T | Decided |
| SND-2 | The system shall deliver sound from the emitter input to the pod's earphone output within 5 ms. | Musicians notice delay | N2 | Must | T | Decided; pod share TBD in step 7 |
| SND-3 | The system shall keep its frequency response within ±1 dB from 20 Hz to 16 kHz. | Natural sound | N3 | Must | T | Decided |
| SND-4 | The system shall be at most 3 dB down at 18 kHz. | 18 kHz is the edge of the codec's third band | N3 | Must | T | 18 kHz decided; 3 dB Approved |
| SND-5 | The system shall have an A-weighted signal-to-noise ratio of at least 90 dB, relative to 10 mW per ear. | No audible hiss | N3 | Must | T | Approved |
| SND-6 | The system shall have a total harmonic distortion of at most 0.5 % at 1 kHz and 5 mW per ear. | Clean sound, measured below the limiter | N3 | Must | T | Approved |
| SND-7 | The system shall separate left and right by at least 60 dB at 1 kHz. | Stereo image | N3 | Should | T | Approved |
| SND-8 | In a blind comparison, at least 10 listeners shall not identify the original better than chance (95 % confidence). | Checks the codec at high frequencies | N3 | Should | T | Approved |
| SND-9 | The pod shall let the performer adjust the listening volume over a range of 70 dB. | Personal comfort | N7, I9 | Must | T | Decided; range Approved |
| SND-10 | The pod shall have a 3.5 mm stereo earphone jack. | Fits the performer's own earphones | I7 | Must | I | Proposed |

### Hearing and electrical safety

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| SAF-1 | The pod's earphone amplifier shall be able to deliver 100 mW per ear before the limiter. | Headroom, so the amplifier stays clean | Constraint | Must | T | Decided |
| SAF-2 | The pod shall limit its output to 10 mW per ear by hardware, whatever the state of its firmware. | Hearing protection | N6, F10 | Must | T | Decided; tolerance TBD |
| SAF-3 | When the pod changes mode, or loses or recovers the signal, its output shall not exceed TBD mV peak above the wanted sound. | No clicks or bursts of noise | N5, F2, F6 | Must | T | Decided; value TBD |
| SAF-4 | If the battery leaves its safe voltage, current or temperature range, then the pod shall disconnect it. | Fire risk | Safety | Must | T | Proposed |

### Radio link

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| LNK-1 | The pod shall receive any emitter channel between 470 and 608 MHz. | Common band | N12, I6 | Must | T | Decided |
| LNK-2 | At 100 m in open air, worn on the belt, the pod shall play for 30 min without an audible dropout. | Range | N4 | Must | T | Range decided; 30 min Approved |
| LNK-3 | At 30 m behind two thin walls, worn on the belt, the pod shall play for 30 min without an audible dropout. | Range indoors | N4 | Must | T | Range decided; wall type TBD |
| LNK-4 | The pod shall play only the emitter whose identification sequence it stored. | Several sets in one venue | F13 | Must | T | Decided |
| LNK-5 | When the emitter announces a channel change, the pod shall move to the new channel with a silence of at most TBD ms. | The cut must stay short | F3, F14 | Must | T | Decided; value TBD, estimate 20 ms |
| LNK-6 | If the signal is lost for less than 3 ms, then the pod shall cover the gap with silence. | Short fades are frequent | F1 | Must | T | Decided |
| LNK-7 | While the signal is lost, the pod shall stay silent, apart from the battery sounds. | No burst of noise | N5, F2 | Must | T | Decided |
| LNK-8 | If the signal is lost for 3 ms or more, then the pod shall search at once: the last channel, the three spares, then the rest of the band. | Fast recovery | F2, F4 | Must | T | Decided |
| LNK-9 | While searching the rest of the band, the pod shall check the last channel again at least every 0.1 s. | A short fade must not cause a long silence | F2 | Must | T | Proposed |
| LNK-10 | When the emitter has moved to one of the three spares, the pod shall play again within 0.5 s of the loss. | Short silence on stage | F4 | Must | T | Approved; estimate 0.1 s |
| LNK-11 | When the emitter has moved to any other channel, the pod shall play again within 5 s of the loss. | Bounded silence | F4, F6 | Should | T | Approved; estimate 1.4 s |
| LNK-12 | While the console signal is absent but the radio signal is present, the pod shall stay in Receive. | Sound returns at once | F7 | Should | T | Approved |
| LNK-13 | The pod shall have no radio transmitter. | Receive-only in this version | Constraint | Must | I | Decided |

### Sync

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| SYN-1 | When the control software requests a sync over USB-C, the pod shall store the frequency, the mix and the emitter's identification sequence. | Assigns the pod | N13, I8 | Must | T | Decided |
| SYN-2 | When a sync succeeds, the pod shall replace the previous one. | Corrects a wrong mix | F11 | Must | T | Decided |
| SYN-3 | If a sync fails, then the pod shall keep the previous one and return to its previous mode. | A failed sync must not lose a working pod | Section 5 | Must | T | Decided |
| SYN-4 | The pod shall keep its sync when it is switched off or its battery is empty. | Ready for the next show | Section 5 | Must | T | Decided |
| SYN-5 | When connected to a charger or another computer, the pod shall keep its sync unchanged. | Avoids accidental changes | Section 5 | Must | T | Decided |

### Power

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| PWR-1 | The pod shall play for at least 6 h on one charge, unplugged, with white noise at 80 % volume and the reference earphone. | A whole show | N8 | Must | T | Decided; earphone model TBD |
| PWR-2 | The pod shall charge from empty to 80 % within 1 h from an ordinary USB-C charger. | No special charger | N17, I8 | Must | T | Decided; time Approved |
| PWR-3 | While charging, the pod shall be usable in every mode. | Use at a desk | I8, Section 5 | Must | D | Decided |
| PWR-4 | The pod shall measure its charge within ±2 % of full capacity when below 20 %. | The 5 % warning needs an accurate gauge | N9, F9 | Must | T | Charge counter decided; accuracy proposed |
| PWR-5 | When the battery is empty, the pod shall fade to silence and switch off. | No burst of noise | F9, N5 | Must | T | Decided |
| PWR-6 | While in Search, the pod shall not switch itself off unless the battery is empty. | Never lost during a show | Section 5 | Must | T | Decided |

### Controls and indications

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| IND-2 | While the charge is between 5 % and 20 %, the pod shall light its red LED steadily. | First warning | N9, F9 | Must | T | Decided |
| IND-3 | When the charge falls to 20 %, the pod shall play a first warning sound in the earphones. | LEDs on a belt are hard to see | N9, F9 | Must | T | Decided |
| IND-4 | While the charge is below 5 %, the pod shall blink its red LED slowly (1 Hz, TBC). | Last warning | N9, F9 | Must | T | Decided; rate proposed |
| IND-5 | When the charge falls below 5 %, the pod shall play a second, different warning sound. | Last warning | N9, F9 | Must | T | Decided |
| IND-6 | If the signal is lost for more than 5 s, then the pod shall blink its red LED fast (4 Hz, TBC). | Something is wrong | N9, F2 | Must | T | Decided; rate proposed |
| IND-7 | While in Unsynced or Fault, the pod shall blink its red LED fast. | Something is wrong | Section 5 | Must | T | Approved |
| IND-8 | While a fast blink and a battery indication apply together, the pod shall show the fast blink. | One LED, one message | IND-2 to IND-7 | Must | T | Approved |
| IND-9 | While playing a warning sound, the pod shall keep playing the mix. | The performer still needs the mix | N1, N9 | Must | T | Approved |
| IND-10 | The pod shall have an on/off control that cannot be operated by accident. | A bump must not cut the sound | I9 | Must | D | On/off decided; protection Approved |

### USB audio, start-up and update

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| USB-1 | When connected to a computer, the pod shall appear as a stereo 24-bit / 48 kHz audio input without a dedicated driver. | Works everywhere | N10, I8 | Must | T | Decided; driver-free Approved |
| USB-2 | While sending its mix to a computer, the pod shall keep playing it in the earphones. | Both uses together | N10 | Must | T | Decided |
| MOD-1 | When switched on with a stored sync and its emitter in range, the pod shall play within 5 s. | Quick restart on stage | Section 5 | Should | T | Decided |
| MOD-2 | The pod shall accept firmware updates through its USB-C port. | Maintenance | N21, I11 | Must | D | Update decided; port Approved |
| MOD-3 | If an update is interrupted, then the pod shall still start with working firmware. | No dead pods | N21 | Must | T | Approved |
| MOD-4 | While in Receive, the pod shall refuse a firmware update. | Never during a show | Section 5 | Must | T | Approved |

### Mechanics and environment

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| MEC-1 | The pod shall fit within 63 × 88 mm, without its antenna and belt attachment. | Card deck size | N8, N16 | Must | I | Decided |
| MEC-2 | The pod shall be at most TBD mm thick. | Set by the battery | N8 | Should | I | TBD after the battery choice |
| MEC-3 | The pod shall have a mass of at most 125 g. | Same as a comparable Sennheiser pod | N16 | Should | I | TBD |
| MEC-4 | The pod shall stay attached to the belt during a show, under movements TBD. | Performers move | I10 | Must | T | Decided; test TBD |
| ENV-1 | The pod shall operate from −10 to +50 °C. | Outdoor stages | Section 3 | Must | T | Approved |
| ENV-2 | The pod shall withstand sweat and light rain, to a protection level TBD. | Worn on the body | Section 3 | Must | T | TBD but a good idea |
| ENV-3 | The pod shall still work after a 1.5 m drop onto a hard floor. | Falls from the belt | Section 3 | Should | T | Approved |

### Regulation, cost and production

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| REG-1 | The pod shall comply with the radio, EMC and safety rules of the EU, the US and Canada. | Needed to sell it | N19 | Must | T | Decided; list of standards TBD |
| REG-2 | The pod shall exist in a single hardware version for all markets. | Simpler production | N20 | Must | I | Decided |
| REG-3 | The pod shall have a unit cost of at most $150. | Main goal of the project | N18 | Must | A | Decided; volume TBD |
| REG-4 | The pod shall be testable at the end of production without being opened. | Fast, reliable production | Production | Should | D | Approved |

### What the pod needs from the emitter

| ID | Requirement | Why | Source | Priority | Check | Status |
| --- | --- | --- | --- | --- | --- | --- |
| EMI-1 | While in Transmit, the emitter shall send its identification sequence in every mix at least every 10 ms. | The pod listens for about 20 ms per channel | F4 | Must | T | Sequence decided; rate proposed |
| EMI-2 | While in Transmit, the emitter shall send its three current spare channels in every mix at least every TBD ms. | Fast recovery | F4 | Must | T | Decided; rate TBD |
| EMI-3 | When it changes channel, the emitter shall announce the new channel at least TBD ms before moving. | Pods need time to prepare | F3, F14 | Must | T | Decided; value TBD |
| EMI-4 | The emitter shall move only to a channel already announced as a spare. | Makes LNK-10 possible | F3, F14 | Must | T | Approved |
| EMI-5 | When it restarts, the emitter shall try its last channel and spares first. | Makes LNK-10 possible | F6 | Should | T | Approved |

### Coverage

- **Needs:** N11, N12, N14, N15 and N22 mainly concern the emitter, so its own requirements will cover them. Every other need has at least one pod requirement.
- **Failures:** F5 and F8 concern the emitter only.
- **Withdrawn:** IND-1 (four battery LEDs), replaced by the single red LED.
- **Left for later:** network security, product lifetime and production volume.

## Hardware, firmware and mechanics

To be derived from the system requirements after [step 7](07_analysis.md) (budgets, trade studies and risk analysis).

- **Firmware (software):** [06_pod_firmware_requirements.md](06_pod_firmware_requirements.md).
- **Hardware and mechanics:** to be written.
