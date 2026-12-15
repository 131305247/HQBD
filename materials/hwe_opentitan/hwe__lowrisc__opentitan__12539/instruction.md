## Description
The OpenTitan SPI Host (Serial Peripheral Interface host) IP executes a transfer as a sequence of segments. When clock phase 1 (`CPHA=1`) is used, the end of the final segment can be mishandled: the last bit of that segment is not sampled correctly.

## Expected Behavior
For a `CPHA=1` transfer, the active segment must remain in progress until its final data bit has been sampled on the correct serial clock (`SCK`) edge. The data captured for the final segment must match the bits present on the SPI data lines, including the last bit.

## Actual Behavior
With `CPHA=1`, the final sampling point at the end of a segment can be mis-timed, so the last bit of the final segment is captured incorrectly.

## Affected Function
This affects the SPI Host IP's `CPHA=1` segment-completion timing and sampling logic.

## Trigger Condition
The bug is triggered when the SPI Host runs a transfer with `CPHA=1` and reaches the boundary where the final bit of the final segment should be sampled.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
