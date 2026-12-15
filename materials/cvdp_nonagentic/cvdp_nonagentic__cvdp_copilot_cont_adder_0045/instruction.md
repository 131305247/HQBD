The RTL module **`cont_adder`** takes in a stream of signed data samples on each clock cycle and adds them together. It can work in two different ways:  
- **Window-based**: Add up a fixed number of samples (given by `window_size`).  
- **Threshold-based**: Keep adding until the total sum is bigger than or smaller than one of the threshold values.

The module outputs the final total (`sum_out`), an average (`avg_out` if in window-based mode), and three signals showing if the total sum is above or below each threshold.

---

## 1. Clock and Reset

- **`clk`**: The module updates its internal registers on the rising edge of this clock.
- **`reset`**: This is an asynchronous reset. When it goes high, all internal registers go back to their default values, and the module returns to the `IDLE` state immediately.

---

## 2. Parameters

1. **`DATA_WIDTH`** (default = 32)  
   - Number of bits for data input, output, and the internal sum.

2. **`THRESHOLD_VALUE_1`** (default = 50)  
3. **`THRESHOLD_VALUE_2`** (default = 100)  
4. **`THRESHOLD_VALUE_3`** (default = 150)  
   - These are signed values that the final sum may pass above or below.

5. **`ACCUM_MODE`** (default = 0)  
   - `0`: Threshold-based approach (use thresholds to stop adding).  
   - `1`: Window-based approach (use `window_size` to stop after a certain number of samples).

6. **`WEIGHT`** (default = 1)  
   - Each incoming sample is multiplied by this value before it is added to the sum.

7. **`SAT_MAX`** (default = (2^(DATA_WIDTH-1)) - 1)  
   - Highest positive value the sum can reach.

8. **`SAT_MIN`** (default = -(2^(DATA_WIDTH-1)))  
   - Lowest negative value the sum can reach.

---

## 3. I/O Signals

### 3.1 Inputs

- **`clk`**  (1-bit)
  The system clock. Internal registers update on its rising edge.

- **`reset`**  (1-bit)
  Asynchronous reset (active high). Clears everything and goes to `IDLE`.

- **`accum_clear`**  (1-bit)
  When this goes high, the module clears its internal sum and goes back to `IDLE`.

- **`enable`**  (1-bit)
  When high, the module is allowed to take data samples and add them to the sum.

- **`data_in`** (signed, `DATA_WIDTH` bits)  
  The incoming data sample.

- **`data_valid`**  (1-bit)
  When high, shows that `data_in` is ready and can be used.

- **`window_size`** (16 bits)  
  Number of samples to collect if `ACCUM_MODE` is 1 (window-based).

### 3.2 Outputs

- **`sum_out`** (signed, `DATA_WIDTH` bits)  
  Shows the total sum of all collected samples when finished.

- **`avg_out`** (signed, `DATA_WIDTH` bits)  
  Shows the average of all collected samples if `ACCUM_MODE` is 1; otherwise, it is zero.

- **`threshold_1`**, **`threshold_2`**, **`threshold_3`**  (1-bit)
  Each goes high if the final sum is larger in magnitude than the respective threshold value (`THRESHOLD_VALUE_1`, `THRESHOLD_VALUE_2`, `THRESHOLD_VALUE_3`).

- **`sum_ready`**  (1-bit)
  Goes high for one clock cycle when `sum_out` and `avg_out` hold the final values.

- **`busy`**  (1-bit)
  Goes high while the module is in the middle of adding samples.

---

## 4. Internal Signals

1. **`state`**  
   - An internal state register with three possible states:  
     - `IDLE`  
     - `ACCUM`  
     - `DONE`  

2. **`sum_accum`** (signed, `DATA_WIDTH` bits)  
   - Stores the running total.

3. **`sample_count`** (16 bits)  
   - Counts how many valid samples have been used (for `ACCUM_MODE == 1`).

4. **`weighted_in_reg`** (signed, `DATA_WIDTH` bits)  
   - Temporarily holds `data_in * WEIGHT`.

5. **`new_sum`** (signed, `DATA_WIDTH` bits)  
   - The total before it is checked against saturation limits.

6. **`sat_sum`** (signed, `DATA_WIDTH` bits)  
   - The total after applying maximum/minimum saturation.

---

## 5. State Machine and Operation

1. **`IDLE`**  
   - The module does not add any data.  
   - `sum_accum` and `sample_count` are both zero.  
   - If `enable` and `data_valid` are high, the module moves to `ACCUM`.

2. **`ACCUM`**  
   - On each clock cycle, if `data_valid` is high and `enable` is still high, the module:  
     - Multiplies the incoming sample by `WEIGHT`.  
     - Adds it to `sum_accum`, checking for `SAT_MAX` and `SAT_MIN`.  
     - Increases `sample_count` by 1.  
   - **Window-based (if `ACCUM_MODE` is 1):**  
     - The module keeps going until `sample_count` is the same as or bigger than `window_size`, then moves to `DONE`.  
   - **Threshold-based (if `ACCUM_MODE` is 0):**  
     - The module keeps going until the total sum is bigger in magnitude than any threshold value, then moves to `DONE`.

3. **`DONE`**  
   - The final total is placed on `sum_out`.  
   - If `ACCUM_MODE` is 1, `avg_out` is calculated by dividing `sum_accum` by `sample_count`. Otherwise, `avg_out` is zero.  
   - `sum_ready` goes high for one clock cycle to show that `sum_out` and `avg_out` have valid data.  
   - Each `threshold_x` output goes high if the total sum is above or below that threshold value.  
   - After this, the module goes back to `IDLE` with `sum_accum` and `sample_count` set to zero.

---

Perform an **area optimization** by focusing on modifying the combinational logic and sequential logic. Ensure that:

- The optimized design retains **functional equivalence** and **latency** as the original module.
- The interface module should remain the same.
- The modifications lead to a measurable **reduction in area**, specifically in **wires** and **cells**.
- The minimum reduction threshold must be **19%** to be considered an improvement for wires and **22%** for cells.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
