# TopAudio
Ensemble d'appareils audio sans fils ...

The first system is **Intrication**: wireless in-ear monitoring for the stage. One emitter sends its own mix to each performer's belt pod, in the 470–608 MHz band, with 5 ms of latency or less and a target cost of $150 per pod.

## Where the project stands

*26 December 2026*

| Part | State |
| --- | --- |
| System requirements of the pod | Written |
| Radio link | Studied and simulated |
| Pod hardware | [Specification drafted](Development_Docs/Intrication/08_hardware_specification.md), parts proposed, review on 27 December. The schematic restarts from zero |
| Pod firmware | [Requirements drafted](Development_Docs/Intrication/06_pod_firmware_requirements.md), review on 28 December. No code yet |
| Emitter | Requirements to be written, after the pod |

## Where to find what

| Folder | What it holds |
| --- | --- |
| [Development_Docs/Intrication](Development_Docs/Intrication/README.md) | **Start here.** Specification, requirements, radio study, analysis and hardware choices |
| [Development_Docs](Development_Docs/Useful_Links.md) | Useful links and older notes |
| `Development_Docs/Datasheetes`, `CoolPackReceiver/HW/*.pdf` | Component datasheets, kept on Kenny's computer and ignored by git |
| `CoolPackReceiver/HW/KiCAD` | Schematic and board of the pod. **Empty for now** |
| `CoolPackReceiver/Soft` | Firmware of the pod. **Empty for now** |
| [CoolPackReceiver/Simulation/intrication_link](CoolPackReceiver/Simulation/intrication_link/README.md) | Octave model of the radio link, with its traces and figures |
| `CoolPackReceiver/Simulation/step7_python` | Python scripts behind the step 7 analysis, each with its trace |

Tickets stay in Notion. Every other document lives here: the Notion pages are no longer updated.

## Run the simulations

With [GNU Octave](https://octave.org) (on a Mac: `brew install octave`):

    cd CoolPackReceiver/Simulation/intrication_link
    octave-cli --eval "main"        # the whole radio link, a few minutes
    octave-cli --eval "antennas"    # one or two antennas, about 10 minutes

The Python scripts of step 7 need `numpy`. Each trace file holds the output to expect.

## Earlier version

The first board (STM32U595, nRF24L01+) and its firmware are not used any more. They are in the git branch `backup/pre-clean-slate`.
