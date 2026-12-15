Modify the already existing axi_tap module with a mechanism to detect and handle transaction timeouts in an AXI interface. This enhancement ensures that the system can respond appropriately when a transaction is not complete within a specified time limit. This is essential for maintaining system robustness and preventing hangs due to unresponsive slaves or masters.

**Design Specification**:
The AXI interface will be updated with timeout detection logic for both read and write transactions. A timeout timer will be introduced to track the duration of transactions. If the transaction is not complete within the set period, it will trigger a timeout flag, and additional error handling will be executed.

**Inputs/Outputs**:
- **Timeout Timer**: A counter that tracks the duration of a transaction.
- **Timeout Threshold**: A configurable input port that determines the allowed duration for a transaction before it is considered a timeout.
- **Timeout Flag**: An output signal indicating whether a timeout occurred during a transaction.
- **Transaction Error Handling**: Logic to handle errors when a timeout is detected, such as retrying the transaction or aborting.

**Functionality**:

1. **Timeout Timer**:
   - For each transaction (both read and write), a timer will start when the transaction begins (i.e., when the `valid` signal is asserted).
   - The timer will increment based on the clock and reset to zero when the transaction is completed (i.e. when the response is valid, and the handshake is completed).
   - If the timer reaches the configured `TIMEOUT_THRESHOLD` before the transaction completes, the `timeout_flag` will be asserted.

2. **Timeout Flag**:
   - When a transaction timeout occurs, the `timeout_flag` will be asserted.
   - The flag will remain high until the system handles the timeout (such as through an error handling mechanism or a reset).
   - The timeout flag can trigger a system alert, log, or error code.


**Timeout Handling Scenarios**:
1. **Read Transactions**:
   - The timeout logic will start when the read address (`AR`) channel is valid.
   - If the corresponding read response (`R`) channel is not received within the allowed time, the timeout flag will be triggered.

2. **Write Transactions**:
   - The timeout logic will start when the write address (`AW`) channel is valid.
   - If the corresponding write response (`B`) channel is not received within the allowed time, the timeout flag will be triggered.

**Configuration**:
- The timeout duration (`TIMEOUT_THRESHOLD`) should be a port to allow for flexibility at run time. It can be set based on system requirements (e.g., `TIMEOUT_THRESHOLD = 1000 cycles`).

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
