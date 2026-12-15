Create a **SystemVerilog testbench checker** with detailed stimulus to test using checker and to validate the `sync_pos_neg_edge_detector` module by applying exhaustive test scenarios and verifying the correctness of its **edge detected** output. The testbench should ensure:

- Comprehensive **input stimulus** generation covering all possible cases.
- **Correctness verification** of the edge detected output.
- **Checker generation** to confirm all relevant scenarios are tested.

---
## **Instantiation**
Name the instance of the RTL as `dut`.

## **RTL Inputs & Expected Outputs with behavioral Definitions**

### Inputs:
- `i_clk`: Clock signal (active on rising edge).
- `i_rstb`: Asynchronous reset signal (active low).
- `i_detection_signal`: Glitch-free, debounced signal whose edges are to be detected.

### Outputs:
- `o_positive_edge_detected`: Asserted for one clock cycle when a positive edge is detected on `i_detection_signal`.
- `o_negative_edge_detected`: Asserted for one clock cycle when a negative edge is detected on `i_detection_signal`.

### Behavioral Definition
- When the module detects a **positive edge** (rising transition) on `i_detection_signal`, the output `o_positive_edge_detected` should be asserted high for **one clock cycle**.
- When the module detects a **negative edge** (falling transition) on `i_detection_signal`, the output `o_negative_edge_detected` should be asserted high for **one clock cycle**.
- The design assumes that `i_detection_signal` is **glitch-free and debounced**, so no additional debouncing logic is required.

### Reset Behavior
- When the asynchronous reset (`i_rstb`) is active (low), all outputs (`o_positive_edge_detected` and `o_negative_edge_detected`) should be reset to `0`, and internal state should be cleared.
- When the reset is de-asserted, normal edge detection should resume.

## Stimulus and checker Generation

- **Reset Asserted (Cycle 0):**  
  - `i_rstb` = 0, `i_detection_signal` = 0  
  - Expect both outputs = 0

- **Release Reset with Input Low (Cycle 1):**  
  - `i_rstb` → 1, `i_detection_signal` = 0  
  - No edge yet, both outputs = 0

- **Hold Input Low (Cycles 2–3):**  
  - `i_detection_signal` = 0  
  - No edges, both outputs remain 0

- **Positive Edge (Cycle 4):**  
  - `i_detection_signal` → 1 (0→1)  
  - Expect `o_positive_edge_detected` = 1 for one cycle, `o_negative_edge_detected` = 0

- **Hold Input High (Cycles 5–6):**  
  - `i_detection_signal` = 1  
  - No further edges, both outputs = 0

- **Negative Edge (Cycle 7):**  
  - `i_detection_signal` → 0 (1→0)  
  - Expect `o_positive_edge_detected` = 0, `o_negative_edge_detected` = 1 for one cycle

- **Hold Input Low (Cycles 8–9):**  
  - `i_detection_signal` = 0  
  - Both outputs = 0

- **Back-to-Back Edges (Cycles 10–11):**  
  - Cycle 10: `i_detection_signal` = 0 → 1  
    - Expect `o_positive_edge_detected` = 1  
  - Cycle 11: `i_detection_signal` = 1 → 0  
    - Expect `o_negative_edge_detected` = 1

- **Asynchronous Reset During Low (Cycle 12):**  
  - `i_rstb` → 0 (reset asserted), `i_detection_signal` = 0  
  - Expect outputs = 0

- **Stay in Reset (Cycle 13):**  
  - `i_rstb` = 0, `i_detection_signal` = 0  
  - Outputs remain 0

- **Release Reset (Cycle 14):**  
  - `i_rstb` → 1, `i_detection_signal` = 0  
  - No edges, outputs = 0

- **Positive Edge After Reset (Cycle 15):**  
  - `i_detection_signal` = 0 → 1  
  - Expect `o_positive_edge_detected` = 1, `o_negative_edge_detected` = 0

- **Short Pulse (Cycle 16):**  
  - `i_detection_signal` = 1 → 0  
  - Expect `o_positive_edge_detected` = 0, `o_negative_edge_detected` = 1

- **Final Stable Condition (Cycle 17+):**  
  - `i_detection_signal` = 0, `i_rstb` = 1  
  - Outputs remain 0

## Simulation
- Reset the dut and initialize inputs.
- Apply the test cases sequentially.
- Log errors if any discrepancies are found between dut outputs and the model using `$error`.

## Deliverables
Provide the complete SystemVerilog testbench code with:
1. dut instantiation.
2. Implement a behavioral model to replicate the expected functionality.
3. Test scenarios validating the dut against the expected behavior.
4. Compare the outputs from the DUT with the model using checkers
5. Log messages indicating pass/fail status for each test case.
---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
