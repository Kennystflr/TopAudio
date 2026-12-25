# Intrication: project documents

Wireless in-ear monitoring: one emitter and up to four belt pods, each playing its own stereo mix, with 5 ms of latency or less, for $150 per pod.

**New here?** Read [1. Problem framing](01_problem_framing.md), then the decisions table of the [radio study](radio_study.md#decisions).

## What the product must do

| Step | File | What it holds |
| --- | --- | --- |
| 1 | [01_problem_framing.md](01_problem_framing.md) | Problem, targets, constraints, what is out of scope |
| 2 | [02_stakeholder_needs.md](02_stakeholder_needs.md) | Needs N1 to N22 |
| 3 | [03_concept_of_operations.md](03_concept_of_operations.md) | A normal show, failures F1 to F14, link recovery |
| 4 | [04_context_and_interfaces.md](04_context_and_interfaces.md) | Context diagram, interfaces I1 to I11 |
| 5 | [05_modes_and_states.md](05_modes_and_states.md) | Modes of the emitter and of the pod |
| 6 | [06_pod_requirements.md](06_pod_requirements.md) | Pod requirements (system level) |
| 6 | [06_pod_firmware_requirements.md](06_pod_firmware_requirements.md) | Pod firmware (software) requirements, derived from the pod requirements |
| 6 | [06_emitter_requirements.md](06_emitter_requirements.md) | Emitter requirements (to be written) |
| 7 | [07_analysis.md](07_analysis.md) | Budgets, trade studies, risks (first draft) |

## How it is built

| File | What it holds |
| --- | --- |
| [radio_study.md](radio_study.md) | Decisions D1 to D17: band, modulation, link budget, codec, pod hardware, PCB rules, open points |
| [design_guidelines.md](design_guidelines.md) | Design intent of the pod board, component references |
| [Octave link model](../../CoolPackReceiver/Simulation/intrication_link/README.md) | Simulation of the radio link, with its trace and figures |

The scripts behind step 7 are in `CoolPackReceiver/Simulation/step7_python`, and the board in `CoolPackReceiver/HW/KiCAD`.

## Statuses

- **Decided**: stated on a project page or confirmed by Kenny on 24 or 25 December 2026.
- **Proposed**: added while drafting to fill a gap. To be confirmed or changed.
- **Approved**: proposed first, then accepted by Kenny.
- **TBD**: value or choice unknown. **TBC**: value known but not yet verified.

## Known mismatches, to fix

- [ ] **Microcontroller:** the schematic uses an STM32U595, which has no HSP. The radio study (D7, D17) needs an STM32U3B5.
- [ ] **Radio chip:** the schematic still has an nRF24L01+. The radio study needs a UHF tuner (D5), not chosen yet.
- [ ] **Step 7** uses older radio values; see the note at its top.
- [ ] **Search time:** steps 3 and 6 say 51 positions and 1.4 s. The channel plan now has 46 slots, so 1.2 s.
- [ ] **Number of pods:** steps 1 to 4 say up to four. The 8 × mono mode (D15) allows eight.

## Next step

Review the analysis and the Proposed items, then settle the tuner and the amplifier power. The emitter's requirements come after.
