## Description
In the OpenTitan AES (Advanced Encryption Standard) hardware module, entering a fatal alert can still leave non-fatal operational state visible through the STATUS and TRIGGER registers. These registers expose the progress of the AES engine and software-issued requests such as START, KEY_IV_DATA_IN_CLEAR, DATA_OUT_CLEAR, and PRNG_RESEED, which requests reseeding of the module's pseudo-random number generators.

## Expected Behavior
When a fatal alert is active, the AES module must blank non-fatal operational state instead of exposing it. Specifically, STATUS.IDLE, STATUS.STALL, STATUS.OUTPUT_LOST, STATUS.OUTPUT_VALID, and STATUS.INPUT_READY must be forced to 0, and any pending TRIGGER requests START, KEY_IV_DATA_IN_CLEAR, DATA_OUT_CLEAR, and PRNG_RESEED must be cleared so they are no longer observable after the fatal alert.

## Actual Behavior
After a fatal alert, STATUS bits such as IDLE, INPUT_READY, STALL, OUTPUT_VALID, and OUTPUT_LOST can still reflect the interrupted state of the AES engine, and TRIGGER state can remain observable as well. This leaks information about what the AES module was doing when the fatal fault occurred.

## Affected Function
This affects the AES control logic that drives the STATUS and TRIGGER register outputs for the AES hardware module.

## Trigger Conditions
The issue appears when fault injection or another fatal condition raises a fatal alert while the AES module is in a non-default operational state or while a trigger request is pending. For example, if the module is idle, stalled, ready for input, holding valid output, reporting lost output, or carrying a START, KEY_IV_DATA_IN_CLEAR, DATA_OUT_CLEAR, or PRNG_RESEED request at the moment of the fatal alert, the post-alert register view still exposes that residual state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
