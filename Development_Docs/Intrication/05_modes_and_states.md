# 5. Modes and states

[Back to the index](README.md)

Confirmed by Kenny on 25 December 2026 for both products (Decided). This section follows from the operations and failures in [section 3](03_concept_of_operations.md).

## Emitter

```mermaid
stateDiagram-v2
    [*] --> Off
    Off --> Boot: power on
    Boot --> Standby: no stored setup
    Boot --> Scan: stored setup
    Standby --> Scan: technician starts
    Scan --> Transmit: free channel found
    Scan --> Standby: no free channel
    Transmit --> Standby: technician stops or no spare channel free
    Standby --> Update: update requested
    Update --> Boot: update finished
```

| Mode | What the emitter does | UHF output |
| --- | --- | --- |
| Off | Nothing | Off |
| Boot | Starts, tests itself and loads its stored setup | Off |
| Standby | Accepts settings from the computer and shows the live spectrum scan | Off |
| Scan | Listens to the spectrum, shows the result to the technician, and selects a free channel and three spares | Off |
| Transmit | Sends the four mixes and the data channel, keeps the scan live and the three spares up to date, checks the channel in use, and changes it when needed or when the technician asks | On |
| Update | Installs new firmware | Off |
| Fault | Reports the fault; left by a restart | Off |

## Pod

```mermaid
stateDiagram-v2
    [*] --> Off
    Off --> Boot: power on
    Boot --> Unsynced: no stored sync
    Boot --> Search: stored sync
    Unsynced --> Sync: requested by control software
    Search --> Sync: requested by control software
    Receive --> Sync: requested by control software
    Sync --> Search: sync succeeded
    Search --> Receive: identification matched
    Receive --> Search: link lost
    Unsynced --> Update: update requested
    Search --> Update: update requested
    Update --> Boot: update finished
```

| Mode | What the pod does | Earphone output |
| --- | --- | --- |
| Off | Nothing, but can still charge | Silent |
| Boot | Starts, tests itself and loads its stored sync | Silent |
| Unsynced | Tells the performer that a sync is needed | Silent |
| Sync | Receives its frequency, mix and the emitter's identification sequence by USB-C | Silent |
| Search | Searches for its emitter, as described in section 3 | Silent, apart from the battery sounds |
| Receive | Plays its mix, covers very short losses with silence and follows announced channel changes | Mix |
| Update | Installs new firmware | Silent |
| Fault | Indicates the fault; left by a restart | Silent |

## Rules for both diagrams

- Off and Fault can be reached from every mode. They are left out of the diagrams to keep them readable.
- If a sync fails, the pod returns to the mode it was in before.
- A sync starts only when the control software requests it. Connecting the pod to a charger or another computer changes nothing.
- **Charging**, **USB audio** and **low battery** are not modes: they can be true at the same time as the modes above. USB audio carries sound only in Receive.
- The pod has no sleep mode, and Search never switches it off by itself. A pod that shuts down during a show would be worse than one that uses more battery.
