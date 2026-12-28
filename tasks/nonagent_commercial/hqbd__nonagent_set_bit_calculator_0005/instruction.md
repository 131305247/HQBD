Create a **SystemVerilog testbench checker** with detailed stimulus to test using checker and to validate the `SetBitStreamCalculator` module by applying exhaustive test scenarios and verifying the correctness of its **o_set_bit_count** output. The testbench should ensure:

- Comprehensive **input stimulus** generation covering all possible cases.
- **Checker Generation** of the set bit output.
- **Coverage measurement** to confirm all relevant scenarios are tested.

---
## **Instantiation**
Name the instance of the RTL as `dut`.

## **RTL Inputs & Outputs**

### Inputs:
- i_bit_in (1 bit): The single-bit stream input.
- i_clk (1 bit): Clock signal for synchronization.
- i_ready (1 bit): Synchronous signal that enables bit counting when asserted (1).
- i_rst_n (1 bit): Active-low asynchronous reset signal.

### Outputs:
- o_set_bit_count (p_max_set_bit_count_width bits): Total count of 1 bits received in the bitstream since the last reset or i_ready assertion. If the count exceeds the maximum value (2^p_max_set_bit_count_width - 1), it saturates.

## RTL Assumptions and Constraints
1. The bit count updates only when i_ready is high and i_bit_in is sampled on the rising edge of i_clk.
2. The count halts and retains its value when i_ready deasserts.
3. The count resets to 0 when:
   - i_rst_n is asserted low (asynchronous reset).
   - i_ready asserts again after being deasserted.
4. It saturates at this maximum value if the count exceeds 2^p_max_set_bit_count_width - 1.
5. The 1st bit after i_ready goes high will be ignored for set bit calculation.

### Behavioral Definitions
1. When i_rst_n is low, the o_set_bit_count must asynchronously reset to 0.  
2. On the positive edge of i_clk, if i_ready is high, o_set_bit_count increments by 1 for each i_bit_in that is 1, up to the saturation limit.  
3. When i_ready transitions from low to high, the o_set_bit_count resets to 0.  

### Parameters
- p_max_set_bit_count_width (default = 8): The maximum bit-width of o_set_bit_count. This limits the count value to 2^p_max_set_bit_count_width - 1.

## Stimulus and checker Generation

1. **Power-Up & Reset**
   - Start with all signals in default/inactive states: `i_bit_in=0, i_ready=0, i_rst_n=1`.
   - Assert `i_rst_n` low, then deassert it; confirm `o_set_bit_count=0`.

2. **Basic Counting**
   - Transition `i_ready` from 0→1; ignore the first bit after this transition.
   - Apply a sequence of `i_bit_in` (0s and 1s).
   - Observe `o_set_bit_count` increments on every rising edge of `i_clk` for `i_bit_in=1`.

3. **Deassert `i_ready` Mid-Count**
   - While counting, set `i_ready=0`.
   - Confirm `o_set_bit_count` stops updating.
   - Reassert `i_ready=1` and verify the count resets to 0 (ignore the first bit again).

4. **Asynchronous Reset During Counting**
   - With `i_ready=1` and count > 0, drive `i_rst_n=0`.
   - `o_set_bit_count` must instantly reset to 0.
   - Deassert reset (`i_rst_n=1`) and ensure normal operation resumes.

5. **Saturation Check**
   - Use a reduced width (e.g., `p_max_set_bit_count_width=4`).
   - Send more than 15 consecutive `1`s.
   - Verify the count stops at 15 and remains saturated.

6. **Repeated On-Off of `i_ready`**
   - Toggle `i_ready` on/off multiple times in one run.
   - Each time `i_ready` goes high, the counter resets and ignores the first bit.

7. **Random/Stress Testing**
   - Randomly toggle `i_bit_in` (0/1) and `i_ready`.
   - Occasionally assert `i_rst_n` low.
   - Check for correct count, resets, and saturation across random patterns.

8. **Edge Case: Short & Quick Pulses**
   - Drive `i_ready=1` for only a clock or two, then quickly back to 0.
   - Use brief pulses of `i_rst_n` to confirm immediate reset response.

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
