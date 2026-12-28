## Description
OpenTitan relies on the Ibex CPU's enhanced Physical Memory Protection (ePMP) reset state to provide a secure default access policy before the mask ROM writes any PMP Control and Status Registers (CSRs). In the affected implementation, when OpenTitan-specific custom PMP reset values are enabled, deasserting reset still leaves the PMP configuration in the architectural all-zero state: no ROM entry is present, no Memory-Mapped I/O (MMIO) window is defined, and the machine security configuration (`mseccfg`) policy bits remain cleared.

## Expected Behavior
Immediately after reset, before any boot code modifies the PMP CSRs, the hardware reset state must already expose the OpenTitan reset policy. PMP entry 2 must describe the ROM window `0x0000_8000-0x0000_FFFF` as a locked NAPOT (Naturally Aligned Power Of Two) read/execute region. PMP entries 10 and 11 must form a TOR (Top Of Range) MMIO window from `0x4000_0000` up to `0x4201_0000` with read/write permission. The `mseccfg` register must reset to `RLB=1`, `MMWP=1`, `MML=0`, where RLB is Rule Locking Bypass, MMWP is Machine Mode Whitelist Policy, and MML is Machine Mode Lockdown. With that reset state, machine-mode accesses outside the declared reset-time regions are blocked until software intentionally reconfigures PMP.

## Actual Behavior
After reset, the PMP reset state is effectively empty: the relevant PMP entries remain OFF, their reset addresses stay at zero, and `mseccfg` remains `RLB=0`, `MMWP=0`, `MML=0`. As a result, the ROM and MMIO regions are not predeclared in hardware, and unmatched machine-mode accesses are still allowed until later software writes the PMP CSRs.

## Affected Functionality
The affected functionality is the OpenTitan-specific ePMP reset-default path for the Ibex CPU, namely the hardware-provided PMP state that should be visible immediately after reset and before mask ROM initialization runs.

## Trigger Condition
The bug is triggered immediately after reset deassertion in builds that enable PMP and OpenTitan's custom Ibex PMP reset values, before the mask ROM or test ROM programs any PMP/ePMP CSRs.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
