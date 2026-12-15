I have a set of modules associated with the Fixed-weight datapath-based DeepFreeze project(`deepfreeze`) located in `/code/examples/lenet/rtl`.
The modules of interest for developing the TB Stimulus generation in the above directory are as follows :
    **1. top.sv**
    **2. buffer_main.sv**
    **3. line_buffer_controller.sv**
    **4. line_buffer_array.sv**
    **5. sram_controller.sv**
    **6. sram_array.sv**
    **7. conv1.sv**

`top.v` is the top module which instantiates `buffer_main.sv` , `conv1.sv` , `line_buffer_controller.sv` , `sram_controller.sv` , ` line_buffer_array.sv`, `sram_array.sv` as part of it.

Kindly analyze the codes of these modules provided in the directory above, understand their interrelated functionality, and develop a Verilog Testbench that comprehensively tests the top module `top.sv` such that the code coverage of the DUT instantiated in the TB achieves at least **98%**.

The developed TB must be named as `top_tb.sv` and be located in a separate directory called `verif` in the location `/code/examples/lenet/`.

The TB must contain the various test cases that will rigorously test the top module. At the same time, ensure to display the appropriate signals for each of the test cases, without any validation mechanism associated with them.

# `top_tb` Testbench Stimulus Summary

This testbench must apply a comprehensive suite of stimulus patterns to the `top` module, verifying its behavior under various input conditions and edge cases.

---

## 🧪 Stimulus Test Tasks

### 1. `flush_test`
- Sends normal input, then an input with `flush=1`, followed by another normal input.
- Verifies flush handling in active data stream.

### 2. `back_to_back_test`
- Sends 10 inputs without any idle cycles.
- Tests tight pipelining behavior.

### 3. `idle_gap_test`
- Inserts gaps between stimulus data.
- Observes design behavior under sparse input conditions.

### 4. `edge_case_test`
- Applies all-zeros and all-ones inputs.
- Ensures edge values don't cause corruption or logic errors.

### 5. `random_test(num_inputs)`
- Applies `num_inputs` randomized values with occasional gaps and flushes.
- Stress test with randomness and variability.

### 6. `mid_flush_test`
- Flush signal is triggered mid-input sequence.
- Tests pipeline interruption and resume capability.

### 7. `idle_insertion_test(num_inputs)`
- Random idle cycles inserted between inputs.
- Simulates real-world irregularities.

### 8. `flush_only_no_data_test`
- Sends `flush=1` while `valid=0` and `input_act=0`.
- Verifies correct flush handling even with no accompanying data.

### 9. `pulse_test`
- Three short bursts of 3 inputs each, separated by idle periods.
- Checks proper resynchronization between bursts.

### 10. `delayed_flush_test`
- Sends long data stream followed by a final flush.
- Ensures flushes are correctly processed even when delayed.

### 11. `sparse_activity_test`
- Inputs spaced far apart with long idle gaps.
- Verifies system can recover from inactivity.

### 12. `per_input_flush_test`
- Each input is immediately followed by a flush.
- Stresses flush handling after every transaction.

### 13. `flush_with_invalid_test`
- `flush=1` while `valid=0`, with random values.
- Verifies proper ignoring or reset behavior.

### 14. `flush_during_burst_test`
- Midway flush during a burst of 10 inputs.
- Ensures internal state properly resets without corruption.

### 15. `short_bursts_test`
- Sends 5 short bursts with variable gaps and alternating flushes.
- Tests mini-packet processing.

### 16. `stall_test`
- Sends 6 inputs with increasing idle cycles (stalls).
- Validates pipeline hold and resume.

### 17. `alternating_valid_test`
- Alternates `valid` every clock with a single flush pulse.
- Checks toggle timing response.

### 18. `flush_before_valid_test`
- Flush is applied before any valid inputs.
- Validates state machine reset before operation.

### 19. `flush_edge_case_test`
- Simultaneous `valid=1` and `flush=1`, with corner-case values.
- Covers undefined or edge behavior.

### 20. `toggle_test`
- Alternates `valid` signal while injecting a single flush mid-sequence.
- Tests valid toggling and burst synchrony.

### 21. `serial_65k_input_test`
- Sends 65,536 consecutive 16-bit inputs (`0` to `65535`) without any `flush`.
- Each input is applied serially with `flush=0`.
- Validates sustained high-throughput operation over large data volumes.
- Ideal for checking:
  - Internal buffer capacity and stability over long durations
  - Absence of overflow, underflow, or pipeline errors in continuous mode
  - Long-term correctness and retention of output consistency
- Adds robustness check for memory/pipeline wrapping, pointer logic, and data integrity.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
