# 3. Concept of operations

[Back to the index](README.md)

## Where it is used

Any kind of venue, up to 100 m from emitter to pod in open air and at least 30 m behind two thin walls, with people in the path. The UHF band is shared with television and other wireless audio equipment, so free channels differ from one place to the next. The pod works from −10 to +50 °C, close to competing products, and survives a 1.5 m drop. Protection against sweat and rain is TBD.

## A normal show

1. **Prepare.** Pods are charged over USB-C.
2. **Connect.** The technician places the emitter and connects the console by XLR and a computer by Ethernet.
3. **Configure.** From the computer, the technician assigns the eight input channels to four stereo mixes.
4. **Find a channel.** The emitter listens to the spectrum, chooses a free channel and starts transmitting. The technician can see the scan and choose another channel. The scan stays live as long as the emitter is running.
5. **Sync.** The technician connects each pod to the computer by USB-C and chooses its mix in the control software. The pod receives its frequency, its mix and the emitter's identification sequence, then starts playing.
6. **Soundcheck.** Each performer plugs in their earphones, sets their volume and walks the stage.
7. **Perform.** Audio plays continuously. If the emitter has to change frequency, it announces the change in advance on its data channel and the pods follow.
8. **Finish.** Pods are switched off and recharged, and the technician stops the emitter.

## Using a pod with a computer

The performer connects the pod to a computer by USB-C. The computer sees an audio input and can record the mix the pod receives. The pod keeps playing in the earphones and can charge at the same time.

## When things go wrong

In this version, pods cannot report anything to the emitter. The technician therefore sees the state of the emitter only, and each pod has to inform its own wearer.

| ID | Situation | Expected behaviour | Status |
| --- | --- | --- | --- |
| F1 | Very short loss of signal | The pod covers the gap with silence | Decided |
| F2 | Longer loss of signal | The pod goes silent, starts searching for the emitter at once and resumes by itself. If the loss lasts more than 5 s, its red LED blinks fast | Decided |
| F3 | Interference on the channel in use | The emitter removes its own signal from what it receives, detects what remains, announces which of its three spare channels it will use, then moves | Decided; threshold −60 dBm |
| F4 | A pod is out of range during a frequency change | The pod looks for the identification sequence it stored at sync, first on the last channel and the three spares, then in the whole band. No new sync is needed | Decided |
| F5 | No free channel is found, before or during a show | The emitter does not transmit, or stops transmitting, and informs the technician | Decided |
| F6 | Emitter loses power, then restarts | Pods go silent without noise. The emitter restores its setup, checks the spectrum and resumes without the computer. If the channel has changed, F4 applies | Decided |
| F7 | Console signal is lost | Pods stay locked and silent, and the emitter informs the technician | Informing decided (N15); rest proposed |
| F8 | Computer or Ethernet link is lost | The emitter continues with its current settings. No pod can be synced until the computer is back | Decided |
| F9 | Pod battery is low | At 20 % charge, the pod plays a sound and its red LED lights steadily. Below 5 %, it plays a different sound and the red LED blinks slowly. When the battery is empty, it switches off without noise | Decided |
| F10 | Very loud input, for example feedback | The pod limits the earphone level to 10 mW per ear, in hardware | Decided |
| F11 | A pod is synced to the wrong mix | A new sync replaces the previous one | Decided |
| F13 | Another Intrication set is used nearby | The pod ignores any emitter whose identification sequence is not the one it stored | Decided |
| F14 | A performer reports interference that the emitter has not detected | The technician looks at the spectrum scan and forces a channel change. The emitter announces it like an automatic one | Decided |

## Keeping and recovering the link

**What makes it possible (Decided).** The emitter has a data channel that carries its identification sequence, announces channel changes and constantly shares three spare channels, kept up to date by the live scan. It is sent inside each mix's signal and marked by a specific header. Each pod stores this sequence at its first sync, so it can recognise its own emitter anywhere in the band.

**When a pod loses the signal**

1. The pod goes silent, without a click (Decided).
2. It starts searching at once: the last channel first, then the three announced spares, then the rest of the band (Decided).
3. While it searches the rest of the band, it checks the last channel again about every 0.1 s (Proposed). If the loss lasts more than 5 s, its red LED blinks fast (Decided).
4. At every step, it accepts only the stored identification sequence (Decided).
5. Once the emitter is found, the pod returns to its own mix and fades the sound back in (Decided).

**Search time (estimate).** At an assumed 20 ms per channel, the last channel and the three spares take about 0.08 s, so the pod finds its emitter about 0.1 s after a missed channel change. If the emitter is on none of them, the search covers about 51 more positions on a fixed 2.7 MHz grid. It then takes about 1.4 s in total, including the repeated checks of the last channel.

**What the emitter must respect (Approved).** It only moves to a channel that it has already announced as a spare, even when the technician forces the change. After a restart, it tries its last channel and spares first. The full search is then needed only in rare cases.

**When the emitter checks its own channel.** The emitter knows exactly what it transmits. It uses correlation to find its own signal in what it receives and removes it. Whatever remains above the noise comes from someone else, known or unknown (Decided). This has two limits:

- Its own signal is very strong at its own receiver. For example, 50 mW (17 dBm) with an assumed 25 dB between the transmit and receive paths arrives at about −8 dBm. While the emitter transmits, a channel counts as occupied from −60 dBm (Decided), so it must remove at least 52 dB, plus some margin (estimate). Distortion and phase noise in the transmitter limit what can be reached, so it must be measured. Very short silent gaps in the transmission are the fallback (Proposed).
- The emitter hears the channel from its own position. It can miss interference that is only strong near a pod, so the technician can see the spectrum scan and force a channel change from the computer (Decided). The emitter refuses channels outside the allowed band (Decided).

**When the emitter chooses a channel before the show.** It is silent, so it can hear weaker signals: a channel counts as free below −90 dBm (Decided). If none is that quiet, the emitter takes the quietest one below −60 dBm and warns the technician. F5 applies only if there is none (Proposed).
