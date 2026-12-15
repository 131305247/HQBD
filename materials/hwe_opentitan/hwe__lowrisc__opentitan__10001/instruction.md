## Description
Within the OpenTitan flash controller (`flash_ctrl`), direct reads issued on the host interface can return different data than reads of the same programmed flash words performed through the flash software-controller operation path. Here, a host direct read is a host-side memory-mapped read of flash contents, while a software-controller read is a read started through the flash controller's programmed read operation.

## Expected Behavior
For programmed flash words, each host direct read must return the same word that is stored in flash, and it must match the value returned by the flash software-controller read path for the same address. This must remain true when host direct reads are issued back to back without waiting for each read to complete, both when region scrambling is disabled and when region scrambling is enabled.

## Actual Behavior
The back-to-back host direct read sequence is unreliable when scrambling is enabled for the accessed region. A typical failure is that the first host direct read matches the software-controller readback, but a later host direct read in the same sequence returns different data even though the flash contents were not changed.

## Affected Function
The affected functionality is the flash controller host direct-read path for programmed flash data, especially when its results are compared against the flash software-controller read path under back-to-back read traffic.

## Trigger Condition
The issue is triggered by issuing consecutive host direct reads to programmed flash words without inserting idle time or waiting for earlier reads to finish, in a configuration where scrambling is enabled for the accessed flash region.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
