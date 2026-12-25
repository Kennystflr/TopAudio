# Intrication radio link, Octave model

Simulates the radio link between the emitter and a pod, from the bits to the lost frames, with the
values of the [radio study](../../../Development_Docs/Intrication/radio_study.md) (25 December 2026).

Design simulated: 4 sub-carriers of 0.66 MHz, QPSK 4/5 or 16-QAM 2/3, code K = 5, two emitter
antennas (Alamouti), one antenna on the pod, equaliser on the HSP of the STM32U3B5.

## Run it

Needs GNU Octave (tested with 9.4), no package. On a Mac: `brew install octave`.

    cd CoolPackReceiver/Simulation/intrication_link
    octave-cli --eval "main"              # a few minutes
    octave-cli --eval "main('full')"      # 15 to 20 minutes, for numbers to quote

Each run prints its trace, saves it in `trace.txt` and draws `fig1` to `fig6`.
The files here come from `main('full')`.

## Files

| File | What it does |
|---|---|
| `params.m` | Every design value, with its origin: [study] or [assumed]. **Change things here.** |
| `main.m` | Runs everything in order, prints the trace, draws the figures |
| `test_model.m` | Compares each block with theory |
| `build_frame.m` | Bits -> code -> symbols -> pilots -> two antennas (Alamouti) |
| `fec_encode.m`, `fec_decode.m`, `trellis.m` | Convolutional code and Viterbi decoder |
| `map_bits.m`, `demap_llr.m` | QPSK / 16-QAM mapping and soft bits |
| `receive_frame.m` | Channel and frequency estimation, Alamouti combining |
| `equalise.m` | Equaliser as the HSP would run it: real matrices, 32-bit floats |
| `equalise_ref.m` | Same equaliser in complex double precision, used as a check |
| `hsp_cost.m` | Estimated load of the equaliser on the HSP |
| `compare_equalisers.m` | Study that chose the equaliser, result in `compare_equalisers_trace.txt` |
| `sim_fer.m` | Fast model: lost frames against signal-to-noise ratio |
| `sim_waveform.m` | Complete model: four sub-carriers, amplifier, echoes, ADC |
| `link_budget.m`, `fading.m`, `sim_show.m` | Distance, walking performer, 30-minute show |

## A good order to understand it (inside Octave)

1. Read `params.m`, then `build_frame.m`.
2. `P = params('QPSK',5,2); sim_fer(P, 5:10, 'awgn', 'ideal', 2000);` : noise only.
3. Same line with `'real'` instead of `'ideal'` : what estimation and hardware errors cost.
4. Same line with `10:5:30` and `'rayleigh'`, then `params('QPSK',5,1)` : what the second antenna brings.
5. Change `P.delayRms` in `params.m` : what echoes do.

## What the model leaves out

- Start-up, search for a lost channel, frame synchronisation.
- Real timing recovery: only a fixed leftover error (`P.timingErr`).
- Header and codec: a lost frame counts as silence until the next 10 ms group.
- Interference from TV or other emitters, phase noise of the oscillators (only inside `P.evm`).
- The 30-minute show uses fades only; the distortion by echoes is studied separately.
- Fades of the two emitter antennas are independent, which needs enough distance between them.
- The echo model has no direct path, so it is on the harsh side.
