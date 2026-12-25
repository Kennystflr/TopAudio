# Design guidelines

[Back to the index](README.md)

The idea is to carry a maximum of features while limiting the cost.

- Pods are charged in USB-C. The same USB-C plug is usable as a sound interface and for the sync with the control software.
- The first emitter has eight analogue XLR inputs. AES50 is kept for a future emitter variant, and a screen for a future pod variant.
- The first step is the design of the pods.

## Pod board

Each pod is a single board, about the size of a card deck (63 × 88 mm), with two zones:

- **RF and analog zone:** receives the radio signal and feeds it to the microcontroller's own ADCs. Standard FR-4 is enough at 470–608 MHz.
- **Digital and power zone:** a microcontroller and its peripherals are the intelligence of the pod. It does the demodulation, using FIR filters, and handles battery management.

The placement, grounding and routing rules are in the [radio study](radio_study.md#pcb-and-routing-guidelines).

## Component references

- FPGA for the emitter: [AMD XC7A15T-3FTG256E](https://www.mouser.fr/fr/ProductDetail/AMD-Xilinx/XC7A15T-3FTG256E?qs=sGAEpiMZZMsWE4XtJSx%252BsXiPMpKsjmJthvpJ6ENRfXklfzAVlA%252BeYQ%3D%3D)
- Audio codec: [TI TLV320DAC3203](https://www.ti.com/lit/ds/symlink/tlv320dac3203.pdf)
