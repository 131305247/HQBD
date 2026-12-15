## Description
In the OpenTitan SPI Device IP, the status bits `STATUS.rxf_full` and `STATUS.txf_empty` are derived from asynchronous FIFO state sampled in the SPI serial-clock domain and synchronized into the system clock domain. After reset is released, these bits can remain unknown until the first external SPI serial clock (SCK) edge arrives.

## Expected Behavior
Immediately after reset, even if no SPI transaction has started and SCK is idle, the system-visible FIFO status must already be valid and deterministic: `STATUS.rxf_full` must indicate that the receive FIFO is not full, and `STATUS.txf_empty` must indicate that the transmit FIFO is empty. These reset values must not depend on a first SCK edge occurring after reset.

## Actual Behavior
If reset is deasserted while SCK remains idle, the synchronized FIFO status presented on the system side can stay X/unknown instead of settling to the reset values. Software or reset-time checks that read these status bits before any SCK activity can therefore observe invalid RX/TX FIFO state.

## Affected Function
This affects the SPI Device IP's asynchronous RX/TX FIFO status reporting path, specifically the logic that makes the receive-FIFO-full and transmit-FIFO-empty indicators visible in the system clock domain.

## Trigger Condition
The bug appears when the SPI Device leaves reset while the internal system clock is running but the external SPI serial clock (SCK) has not produced any edges yet.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
