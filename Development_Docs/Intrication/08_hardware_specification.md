# 8. Pod hardware specification

[Back to the index](README.md)

First draft of 26 December 2026, for the review of Sunday 27 December. It turns the [pod requirements](06_pod_requirements.md) and the [radio study](radio_study.md) into hardware requirements, then proposes parts. **Everything here is Proposed** unless marked otherwise; only the parts marked "Decided" come from an earlier decision. No part has been tried on a board.

The [index](README.md) explains the statuses. Checks: T test, A analysis, D demonstration, I inspection.

## To settle in the review

| # | Question | Proposal | What another answer changes |
| --- | --- | --- | --- |
| R1 | Which radio receiver? | **CMX994EF** (gives I and Q) with an **LMX2571** oscillator | A TV tuner puts the radio in one chip, but uses more power and gives a single output, so D6 changes |
| R2 | Does the emitter keep its two antennas (D14), now that the pod has two? | **Yes**: they do most of the work, see the [simulation](radio_study.md#simulation-results) | One emitter antenna is cheaper, but leaves many more cuts |
| R3 | What is the pod's second antenna? | **The earphone cable**, the first one being a flexible whip | A second whip needs space on a 63 × 88 mm case, close to the first one |
| R4 | Is the 10 mW limit a peak voltage or a real average power? | **Peak voltage, 0.57 V**: simple and always true for a sine wave | A distorted signal can then reach 20 mW. Setting 0.40 V covers every signal, but clips clean sound above 5 mW |
| R5 | Which volume control? | **A knob with end stops**, read by the microcontroller | Buttons are easier to seal, but harder to use without looking |
| R6 | How many pods in the first batch? | – | Sets the price of every part (REG-3) |

## Architecture

```mermaid
flowchart LR
  A1[Whip antenna] --> E1[ESD] --> SW{Antenna switch}
  A2[Earphone cable] --> E2[ESD and coupling] --> SW
  SW --> F[Band filter 470-608 MHz] --> RX[CMX994EF receiver]
  PLL[LMX2571 oscillator] --> RX
  RX -- I and Q --> AA[Anti-alias filters] --> MCU[STM32U3B5]
  CK[Adjustable crystal oscillator] --> PLL
  CK --> MCU
  MCU -- fine tuning --> CK
  MCU -- antenna choice --> SW
  MCU --> DAC[TAD5212 converter] --> LIM[10 mW limiter] --> AMP[Fixed-gain amplifier 100 mW] --> J[3.5 mm jack]
  USB[USB-C] <--> MCU
  USB --> CH[BQ25628E charger] --> B[Li-ion cell]
  CH --> LDO[Linear regulators] --> MCU
  B --> G[MAX17262 gauge] --> MCU
```

## Recommended parts

| Function | Part | Why this one | To check first |
| --- | --- | --- | --- |
| Microcontroller | **STM32U3B5**, 64 pins (Decided: D7) | The HSP runs the filters and the equaliser; two 12-bit 2.5 MS/s ADCs | ADC quality at 2.5 MS/s; differential inputs |
| Radio receiver | **CML CMX994EF**, 6 × 6 mm | Gives I and Q as D6 expects; low-IF allowed; linear; in production | Its own datasheet (figures here are the 994E's); I/Q bandwidth with small capacitors |
| Oscillator | **TI LMX2571**, 6 × 6 mm | 10 to 1344 MHz without external parts; locks in 0.14 ms; very low noise | Output level into the receiver (−15 to −5 dBm) |
| Antenna switch | **Infineon BGS12WN6**, 0.7 × 1.1 mm | 0.15 dB of loss in the band; made for antenna diversity | Supply and control voltages; switching time |
| Band filter | **Discrete LC filter**, 470–608 MHz | No small ready-made filter found for this band | Loss of 2 dB or less; rejection of phones above 690 MHz |
| Audio converter | **TI TAD5212**, 4 × 4 mm | 0.14 ms of delay, flat to 18 kHz; 118 dB of dynamic range | Noise with a single-ended output |
| Limiter | **Precision clamp**: dual op-amp and voltage reference | Independent of the firmware; adds nothing in series with the earphones | Distortion just below the limit |
| Earphone amplifier | **TI TPA6133A2** (138 mW, fixed gain) | The gain cannot be changed by firmware, so the limit holds | Power into 16 Ω at 3.5 V; noise |
| Charger | **TI BQ25628E**, 2.5 × 3 mm | 2 A; powers the pod while charging; ship mode at 0.15 µA; reads the cell's temperature | Noise in the radio band while charging |
| Gauge | **Analog Devices MAX17262** | Counts the charge, current sensor inside, 5 µA | ±2 % below 20 % with the chosen cell |
| Battery | **1300 mAh** Li-ion pouch, with protection and certification | 6 h with 20 % kept for ageing, see below | Real cell with a data sheet and IEC 62133-2 |
| Clock | **19.2 MHz voltage-controlled TCXO** (frequency TBC) | One clock for radio, ADC and audio, adjusted to the emitter | Part to choose |
| Regulators | **Low-noise linear regulators**, 3.3 V | No switching noise in the radio band on battery | Dropout: the lower it is, the more of the battery is used |

Still to choose: band-filter values, op-amp and reference, clock, regulators, USB-C protection, jack, knob, power control, whip connector.

## Why this radio receiver

| | CMX994EF + LMX2571 | TV tuner (Si2157, MxL603, R860) |
| --- | --- | --- |
| Output | **I and Q**, as D6 expects | One low-IF signal |
| Power | About **280 to 390 mW** depending on the mode, oscillator included | About 400 to 590 mW |
| Selectivity | Outside filters and firmware | Channel filter inside, 6 to 8 MHz wide |
| Gain steps | About 6 dB | Not checked |
| Price | $14 to $17 for the receiver alone, at 25 to 100 pieces | Not checked |
| Supply | Current model, 16 weeks of lead time | Consumer parts, often replaced |

Three results behind this choice:

- **The receiver's own oscillator is not enough.** The CMX994 divides its oscillator by 2 at least, so the band needs 943 to 1213 MHz, but the internal oscillator stops at 1100 MHz: only 26 of the 46 slots would work. Hence the LMX2571.
- **No separate low-noise amplifier.** With 2.5 dB lost in the switch and filter (assumed), the pod's noise figure is 7 dB instead of the 6 dB of the study. This costs 1 dB of sensitivity and saves a part, some power, and trouble with strong signals.
- **Gain steps of 6 dB, not 1 dB.** The ADC has enough range to accept them: 73 dB available, 35 dB needed in 16-QAM. The firmware must change gain only between frames, and correct each step in software. Requirement RXP-7 of the [firmware](06_pod_firmware_requirements.md) asks for 1 dB steps, so it needs a change.

**Plan B:** a TV tuner with one ADC on its low-IF output. Before the board is drawn, try the receiver, the oscillator and an STM32U3B5 board together, using evaluation boards.

## Hardware requirements

### Antennas and radio

| ID | Requirement | Source | Check | Status |
| --- | --- | --- | --- | --- |
| HRF-1 | The pod shall have two receive antennas and one receiver, with a switch between them. | LNK-2, LNK-3, D18 | I | Decided |
| HRF-2 | The antenna switch shall change in less than 2 µs, on command from the microcontroller. | D18: about one symbol | T | Proposed |
| HRF-3 | The second antenna shall be at most 3 dB weaker than the first, averaged over all directions, worn on the belt. | D18, simulation | T | Proposed |
| HRF-4 | The receiver shall tune to any sub-carrier of the 46 slots, from 470.57 to 607.43 MHz. | LNK-1 | T | Proposed |
| HRF-5 | The radio shall settle on a new frequency within 8 ms. | LNK-5, step 7 | T | Proposed |
| HRF-6 | The noise figure from the antenna connector shall be at most 7 dB. | LNK-2 | T | Proposed |
| HRF-7 | The receiver shall work with an input of −10 dBm in its channel. | Radio study | T | Proposed |
| HRF-8 | The band filter shall lose at most 2 dB from 470 to 608 MHz, and reject signals above 690 MHz by at least 30 dB. | Phones near the pod | T | Proposed; 30 dB TBC |
| HRF-9 | The phase noise, integrated outside the carrier loop, shall be at most 1.5° rms. | D16 | T | Proposed |
| HRF-10 | The error of the whole receive chain (EVM) shall be at most 5 % rms. | D16 | T | Proposed |
| HRF-11 | The I/Q image shall be at least 35 dB down, after correction by the firmware. | D16 | T | Proposed |
| HRF-12 | The anti-alias filters shall reject by at least 40 dB the signals that would fold into the wanted sub-carrier. | Radio study | T | Proposed |
| HRF-13 | The pod shall contain no radio transmitter. | LNK-13 | I | Decided |

### Microcontroller and clock

| ID | Requirement | Source | Check | Status |
| --- | --- | --- | --- | --- |
| HMC-1 | The microcontroller shall be an STM32U3B5. | D7 | I | Decided |
| HMC-2 | I and Q shall be sampled at the same instant, at 2.5 MS/s, by the microcontroller's two ADCs. | D6 | T | Decided |
| HMC-3 | One clock shall drive the oscillator, the ADCs and the audio converter. The firmware shall be able to adjust it by at least ±10 ppm. | SND-1 | T | Proposed |
| HMC-4 | The board shall give access to the debug port and to test points without removing parts. | REG-4 | I | Proposed |
| HMC-5 | The firmware memory shall hold two complete firmware images. | MOD-3 | A | Proposed |

Why HMC-3: the emitter's clock sets the speed of the sound. With 20 ppm between the two clocks, the pod would gain or lose about one audio sample per second, and would click. Adjusting the pod's clock removes the problem without extra computing.

About 37 pins are needed: 4 for I and Q, 7 to control the radio, 3 for the switch and clock, 4 for audio, 4 for the charger and gauge, 4 for USB-C, 6 for controls, LED, amplifier and limiter, 5 for debugging. A 48-pin package is too tight, so 64 pins.

### Audio

| ID | Requirement | Source | Check | Status |
| --- | --- | --- | --- | --- |
| HAU-1 | The earphone amplifier shall deliver 100 mW per ear into 16 Ω at 1 kHz, limiter bypassed, down to the lowest battery voltage. | SAF-1 | T | Decided (100 mW) |
| HAU-2 | The output shall not exceed 0.57 V peak ±1 dB, which is 10 mW into 16 Ω for a sine wave, whatever the firmware does. | SAF-2 | T | 10 mW decided; the rest is R4 |
| HAU-3 | No setting reachable by firmware shall raise the limit of HAU-2. | SAF-2, F10 | A | Proposed |
| HAU-4 | The delay of the audio converter shall be at most 0.15 ms. | SND-2, step 7 | T | Proposed |
| HAU-5 | The noise at the output shall be at most 13 µV rms, A-weighted. | SND-5 | T | Proposed |
| HAU-6 | The distortion shall be at most 0.1 % at 1 kHz and 5 mW per ear. | SND-6, shared with the codec | T | Proposed |
| HAU-7 | The two ears shall be separated by at least 60 dB at 1 kHz into 16 Ω. | SND-7 | T | Proposed |
| HAU-8 | The output impedance shall be at most 1 Ω from 20 Hz to 18 kHz. | SND-3: in-ear impedance varies with frequency | T | Proposed |
| HAU-9 | At power-on, power-off and reset, the output shall stay below 6 mV peak. | SAF-3 | T | Proposed |
| HAU-10 | The microcontroller shall be able to read whether the limiter is active. | Production test, FMEA | T | Proposed |

The limit is a voltage, so the real power depends on the earphone: 20 mW into 8 Ω, 5 mW into 32 Ω. The sound level depends on its sensitivity too. To be written in the user manual.

### Power

| ID | Requirement | Source | Check | Status |
| --- | --- | --- | --- | --- |
| HPW-1 | The pod shall draw at most 150 mA on average from the battery in the conditions of PWR-1. | PWR-1 | T | Proposed |
| HPW-2 | The battery shall hold at least 1300 mAh when new. | PWR-1 | T | Proposed |
| HPW-3 | The battery shall charge at up to 1.1 A from a USB-C port that offers 1.5 A, and at the current the port allows otherwise. | PWR-2 | T | Proposed |
| HPW-4 | The pod shall run from USB while it charges. | PWR-3 | T | Proposed |
| HPW-5 | The charge shall be counted with an error of at most ±2 % of full capacity below 20 %. | PWR-4 | T | Proposed |
| HPW-6 | A protection in the battery, independent of the firmware, shall cut it off outside its safe voltage and current. | SAF-4 | T | Proposed |
| HPW-7 | Charging shall stop when the cell is outside its safe temperature range. | SAF-4, ENV-1 | T | Proposed |
| HPW-8 | On battery, no switching converter shall run. | Radio study, noise | I | Proposed |
| HPW-9 | Switched off, the pod shall draw less than 10 µA. | Storage between shows | T | Proposed |

### Controls and connectors

| ID | Requirement | Source | Check | Status |
| --- | --- | --- | --- | --- |
| HUI-1 | The pod shall have one red LED, visible on the belt. | IND-2 to IND-7 | I | Decided |
| HUI-2 | The pod shall have a volume control that can be used without looking. | SND-9 | D | Proposed (R5) |
| HUI-3 | Switching off shall take a deliberate action: a recessed slider, or a press of 2 s. | IND-10 | D | Proposed |
| HUI-4 | The 3.5 mm jack shall be held by the case, not only by its solder joints, and survive 5,000 insertions. | SND-10, FMEA | T | Proposed; number TBC |
| HUI-5 | The USB-C port shall carry charging, USB full speed and the two pins that detect the charger's current. | D9, PWR-2 | T | Proposed |
| HUI-6 | Every connector shall withstand ±8 kV contact and ±15 kV air discharges. | REG-1 | T | Proposed; levels TBC |

### Board and mechanics

| ID | Requirement | Source | Check | Status |
| --- | --- | --- | --- | --- |
| HPC-1 | All the electronics shall fit on one board that leaves the case within 63 × 88 mm. | MEC-1 | I | Decided |
| HPC-2 | With the microcontroller, USB and audio running, the pod's own noise at the antenna input shall stay below −110 dBm in at least 35 of the 46 slots. | Radio study | T | Proposed |
| HPC-3 | The board shall follow the [PCB rules](radio_study.md#pcb-and-routing-guidelines): 4 layers at least, one unbroken ground plane, shield over the radio. | Radio study | I | Proposed |
| HPC-4 | Every part shall be rated from −10 to +50 °C at least, plus the heat inside the case. | ENV-1 | A | Proposed |
| HPC-5 | The pod shall be tested through USB-C and the jack at the end of production, without being opened. | REG-4 | D | Proposed |

## Power budget

At the 10 mW limit in both ears all the time, which is the worst case. Every supply is linear, so currents add up directly.

| Consumer | Current from the battery |
| --- | --- |
| Receiver (normal gain) | 66 mA |
| Oscillator and its input | 44 mA |
| Earphone amplifier (step 7 estimate) | 31 mA |
| Microcontroller (step 7 estimate) | 4 mA |
| Converter, clock, LED, gauge (step 7 estimate) | 5 mA |
| **Total** | **about 149 mA, or 550 mW** |

| Battery | New | After losing 20 % |
| --- | --- | --- |
| 1200 mAh | 8.0 h | 6.4 h |
| **1300 mAh** | **8.7 h** | **7.0 h** |
| 1500 mAh | 10.0 h | 8.0 h |

- These hours assume that the whole charge is usable. The regulators stop a little before the cell is empty, which the 1300 mAh covers.
- PWR-2 asks for 1.04 A into a 1300 mAh cell, about 0.9 A from the USB port. A 1.5 A USB-C port is enough, an old 0.5 A computer port is not. Cell to be rated for charging at 0.8 C.
- The radio takes three quarters of the energy. The receiver's low-power mode saves about 24 mA, if its linearity is good enough.

## Cost

Step 7 allows $20 for the radio. The receiver alone costs $14 to $17 at 25 to 100 pieces, so the radio will probably exceed its target and use part of the $35 reserve. The other prices have not been looked up yet: this comes with the parts list, once R1 and R6 are settled.

## Hardware risks

| Risk | Action |
| --- | --- |
| The I/Q bandwidth or the noise of the receiver does not suit our signal | Measure it on evaluation boards before drawing the board |
| The earphone cable is a poor or unpredictable antenna | Measure it on the belt, with several earphones. Keep a footprint for a second whip |
| The CMX994EF has one maker only | Ask CML for its planned lifetime; keep Plan B |
| The converter, limiter and amplifier in a row add noise | Calculate the noise when drawing the schematic, then measure |
| Discrete band filter varies with part tolerances | 2 % parts, simulation of the spread |

## Next steps

1. Review this page (Sunday 27 December) and settle R1 to R6.
2. Order the evaluation boards of the receiver, the oscillator and the microcontroller.
3. Choose the parts that are still open, with prices, and write the parts list.
4. Draw the schematic in `CoolPackReceiver/HW/KiCAD`.

## Sources

- CMX994 family: [CMX994EF page](https://cmlmicro.com/products/rf-building-blocks/product/cmx994ef), [CMX994E datasheet](https://www.mouser.com/datasheet/2/976/CMX994_994A_994E_994G_ds-1627118-1863605.pdf), prices at [DigiKey](https://www.digikey.com/en/products/detail/cml-micro/CMX994EFQ4-R701/29294242) and [Mouser, through Findchips](https://www.findchips.com/search/cmx9)
- [LMX2571 oscillator](https://www.ti.com/product/LMX2571)
- [BGS12WN6 switch, datasheet](https://www.infineon.com/dgdl/Infineon-BGS12WN6-DataSheet-v01_00-EN.pdf)
- [TAD5212 converter, datasheet](https://www.ti.com/lit/ds/symlink/tad5212.pdf)
- Earphone amplifiers: [family table in the TPA6138A2 datasheet](https://www.ti.com/lit/ds/symlink/tpa6138a2.pdf), [TPA6130A2](https://www.ti.com/product/TPA6130A2)
- [BQ25628E charger](https://www.ti.com/product/bq25628e), [MAX17262 gauge](https://www.analog.com/en/products/max17262.html)
- TV tuners: [Si2141](https://www.skyworksinc.com/-/media/Skyworks/SL/documents/public/data-shorts/Si2141-short.pdf), [MxL603](https://www.maxlinear.com/MxL603), [R820T](https://www.ab9il.net/software-defined-radio/r820T_datasheet.pdf), [R860, the new name of the R820T2](https://www.rtl-sdr.com/the-r860-will-replace-the-r820t2-same-chip-different-name/)
- [STM32U3B5](https://www.st.com/en/microcontrollers-microprocessors/stm32u3b5vg.html)
