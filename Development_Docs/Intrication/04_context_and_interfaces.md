# 4. Context diagram and interfaces

[Back to the index](README.md)

## Context diagram

The emitter and pods form one box. The UHF audio link and its data channel are internal, so they do not appear as interfaces. Sync goes through the technician's computer, so it does appear.

```mermaid
flowchart LR
    CON["Mixing console"] -->|"8 analogue line channels (XLR)"| SYS
    TPC["Technician's computer"] <-->|"Ethernet: settings, channel choice, status, spectrum scan"| SYS
    TPC -->|"USB-C: pod sync"| SYS
    TECH["Technician"] -->|"installs, syncs pods"| SYS
    MAINS["Mains supply"] -->|"emitter power"| SYS
    CHG["USB-C charger"] -->|"pod charging"| SYS
    SYS(["Intrication: 1 emitter + up to 4 pods"])
    SYS -->|"stereo audio"| EAR["Earphones"]
    PERF["Performer"] <-->|"volume, indications, worn on belt"| SYS
    SYS -->|"USB-C: stereo audio"| PPC["Computer used with a pod"]
    RF["UHF spectrum: TV, other wireless audio"] <-->|"interference in, emissions out"| SYS
    REG["Regulations: EU, US, Canada, others"] -.->|"limits"| SYS
    ENV["Venue: distance, walls, bodies, climate"] -.->|"conditions"| SYS
```

## External interfaces

| ID | Unit | Interface | What crosses it | Status |
| --- | --- | --- | --- | --- |
| I1 | Emitter | Analogue audio input | Eight line-level channels on XLR | Decided; levels TBD |
| I3 | Emitter | Ethernet | Settings and forced channel changes from the computer; status and spectrum scan to the computer | Decided; software TBD |
| I4 | Emitter | Power input | Mains supply 12V DC 2A | Decided |
| I5 | Emitter | UHF spectrum | Listening before transmission, then emissions within the limits of every target country, with a live scan throughout | Decided |
| I6 | Pod | UHF spectrum | Interference from other transmitters | Decided |
| I7 | Pod | Earphone output | Stereo audio | Decided; connector and earphone impedance TBD |
| I8 | Pod | USB-C | Charging power in, stereo 24-bit / 48 kHz audio out to a computer, sync data in from the control software | Decided |
| I9 | Pod | Controls and indications | On/off and volume from the performer; link and battery state to the performer | Decided (N7, N9): one red LED (steady at 20 %, slow blink below 5 %, fast blink when something is wrong); two battery sounds; no screen for now |
| I10 | Pod | Belt attachment | Mechanical hold on the performer | Decided; design TBD |
| I11 | Both | Firmware update | New firmware, over Ethernet for the emitter and USB-C for the pod | Update decided (N21); ports proposed |
