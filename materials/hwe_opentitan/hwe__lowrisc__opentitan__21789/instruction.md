## Description
In the OpenTitan I2C IP, the target-mode acquisition FIFO (ACQ FIFO) stores one entry for the address byte seen after START, one entry for each received write-data byte, and one entry for the terminating STOP condition. With the current 64-entry depth, the target-mode receive path cannot hold longer write transactions entirely in hardware.

## Expected Behavior
The I2C target-mode receive path should let firmware drain the ACQ FIFO after the write transaction has finished, not while it is still on the bus. Any single write transaction whose address entry, data bytes, and terminating STOP entry require more than 64 ACQ entries should still reach STOP and remain available for later software processing. This includes standards-compliant long writes such as an SMBus (System Management Bus) Block Write, and it is already observable on smaller cases such as an 80-byte write payload, which requires 82 ACQ entries in OpenTitan's encoding.

## Actual Behavior
If a controller sends a target-mode write whose total ACQ entries exceed the current 64-entry FIFO depth, the ACQ FIFO fills before the STOP condition can be recorded. The I2C target then stretches the serial clock line (SCL) and waits for software to free FIFO space, so the transaction does not complete unless firmware services the ACQ FIFO during the write itself.

## Trigger Condition
The bug is triggered in the OpenTitan I2C IP's target-mode ACQ FIFO / receive path when firmware does not read the ACQ FIFO until after STOP and the controller issues a sufficiently long single write, so that address + payload + STOP require more than 64 ACQ entries.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
