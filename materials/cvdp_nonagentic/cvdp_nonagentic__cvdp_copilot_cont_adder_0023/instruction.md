Enhance the existing RTL module `continuous_adder` to support advanced features for configurable accumulation and threshold monitoring. The enhanced design provides better flexibility and parameterization to meet a wide range of application requirements. The updated module incorporates the following specifications:

---

## Specifications

### 1. Dual Threshold Values

- **Configurable Thresholds:**
  - Introduce two configurable threshold parameters:
    - `THRESHOLD_VALUE_1` (Default: 50)
    - `THRESHOLD_VALUE_2` (Default: 100)

- **Threshold Signals:**
  - Trigger separate output signals when the accumulated sum crosses the corresponding thresholds:
    - `threshold_1(1-bit)`: High (`1`) when the accumulated sum crosses `THRESHOLD_VALUE_1` (either positive or negative).
    - `threshold_2(1-bit)`: High (`1`) when the accumulated sum crosses `THRESHOLD_VALUE_2` (either positive or negative).

- **Support for Positive and Negative Thresholds:**
  - The module supports both positive and negative threshold values, allowing it to detect when the accumulated sum exceeds a threshold in either direction.

---

### 2. Configurable Accumulation Modes

Introduce a new parameter, `ACCUM_MODE` (Default: 0), to dictate the accumulation behavior:

- **`ACCUM_MODE = 0` (Threshold-Based Continuous Accumulation):**
  - **Behavior:**
    - Accumulate input values continuously.
    - When the accumulated sum crosses `THRESHOLD_VALUE_1` or `THRESHOLD_VALUE_2`, the module:
      - Sets the corresponding threshold signal (`threshold_1` or `threshold_2`) high.
      - Outputs the accumulated sum via `sum_out[DATA_WIDTH-1:0]`.
      - Sets `sum_ready(1-bit)` high (`1`).

- **`ACCUM_MODE = 1` (Window-Based Accumulation with Averaging):**
  - **Behavior:**
    - Accumulate input values over a fixed number of samples, defined by the `window_size` input.
    - When the `sample_count` reaches `window_size`, the module:
      - Outputs the accumulated sum via `sum_out`.
      - Calculates and outputs the average via `avg_out[DATA_WIDTH-1:0]`.
      - Sets `sum_ready` high (`1`).
      - Resets the accumulator (`sum_accum[DATA_WIDTH-1:0]`) and `sample_count[15:0]` to zero.
    - Threshold signals (`threshold_1`, `threshold_2`) are also updated based on the accumulated sum.

---
### 3. Weighted Inputs

- **Input Weighting:**
  - Add a parameter `WEIGHT` (Default: 1) to apply a multiplicative weight to each input value (`data_in`) before accumulation.
  - The weighted input is calculated as:
    ```
    weighted_input = data_in * WEIGHT
    ```
---

### 4. Output Average Over Window

- **Average Calculation (Mode 1 Only):**
  - When operating in **Window-Based Mode** (`ACCUM_MODE = 1`), compute the average of the accumulated values over the defined `window_size`.
  - The average is calculated as:
    ```
    avg_out = sum_accum / window_size
    ```
    where `sum_accum` is the total accumulated sum of weighted input values over the window.

- **Output Signal:**
  - `avg_out` is updated when `sample_count` reaches `window_size`.
  - when `reset` is high, `avg_out` is set to zero.
---

### 5. Enhanced Parameterization

Support the following parameters for design flexibility:

- **`DATA_WIDTH`** (Default: 32):
  - Configurable bit-width of the input and output data.
  - Determines the width of `data_in`, `sum_out`, `avg_out`, and internal accumulators.

- **`SIGNED_INPUTS`** (Default: 1):
  - Enables signed or unsigned operations.
  - `1` for signed arithmetic (supports positive and negative values).
  - `0` for unsigned arithmetic (positive values only).

- **`WEIGHT`** (Default: 1):
  - Configurable weight for input data.
  - Can be positive or negative, depending on application requirements.

---

### 6. Continuous Accumulation Without Reset

- **Accumulation Behavior:**
  - The accumulator (`sum_accum`) **does not reset** when thresholds are crossed in **Threshold-Based Mode** (`ACCUM_MODE = 0`).
  - The module continues to accumulate inputs, allowing for cumulative monitoring over time.

- **Reset Conditions:**
  - The accumulation (`sum_accum`) is reset to zero only under the following conditions:
    - When `reset` is high.
    - In **Window-Based Mode** (`ACCUM_MODE = 1`) after the window size is reached and outputs are updated.

---

### 7. Added New Inputs and Outputs

#### Inputs:

- **`data_in`**:
  - Input data stream.
  - Width is defined by `DATA_WIDTH`.
  - Can be signed or unsigned based on `SIGNED_INPUTS`.

- **`data_valid`(1 bit signal)**:
  - Indicates that `data_in` is valid and should be processed.
  - When high (`1`), the module processes `data_in`.

- **`window_size[15:0]`** (Used only in `ACCUM_MODE = 1`):
  - Defines the number of samples over which to accumulate and compute the average.
  - Width is 16 bits (`[15:0]`).
  - Ignored in `ACCUM_MODE = 0`.

#### Outputs:

- **`sum_out`**:
  - The accumulated sum output.
  - Updated when a threshold is crossed (`ACCUM_MODE = 0`) or when the window size is reached (`ACCUM_MODE = 1`).

- **`avg_out`** (Valid only in `ACCUM_MODE = 1`):
  - The average of accumulated values over the window.
  - Calculated as `avg_out = sum_accum / window_size`.
  - Set to zero in other modes or when `reset` is high.

- **`threshold_1`**:
  - High (`1`) when the accumulated sum crosses `THRESHOLD_VALUE_1` (positive or negative).
  - Remains high as long as the accumulated sum exceeds the threshold.

- **`threshold_2`**:
  - High (`1`) when the accumulated sum crosses `THRESHOLD_VALUE_2` (positive or negative).
  - Remains high as long as the accumulated sum exceeds the threshold.

- **`sum_ready`**:
  - Indicates that `sum_out` (and `avg_out` in `ACCUM_MODE = 1`) is valid and can be read.
  - High (`1`) when the sum is output.
  - Set to zero in other cycles.

---

### 8. Internal Signals

#### sum_accum
- **Internal accumulator register.**
- Stores the accumulated sum of weighted inputs.
- Continues to accumulate unless reset is asserted or in Window-Based Mode after the window size is reached.

#### weighted_input
- **The result of multiplying data_in by WEIGHT.**
- Calculated as `weighted_input = data_in * WEIGHT`.

#### sample_count (Used only in ACCUM_MODE = 1)
- **Counts the number of samples accumulated.**
- Resets to zero when `window_size` is reached.

#### threshold_1_comb, threshold_2_comb
- **Combinational signals used to detect when thresholds are crossed.**
- `threshold_1_comb` is high when `sum_accum >= THRESHOLD_VALUE_1` or `sum_accum <= -THRESHOLD_VALUE_1`.
- `threshold_2_comb` is high when `sum_accum >= THRESHOLD_VALUE_2` or `sum_accum <= -THRESHOLD_VALUE_2`.

#### sum_ready_reg
- **Internal signal indicating that sum_out (and avg_out) should be updated.**
- Set based on threshold crossing or window size being reached.

---

### 9. Latency

#### Continuous Mode (ACCUM_MODE = 0)
- **Latency:** 1 clock cycle after threshold crossing.

##### Explanation
- When the accumulated sum crosses a threshold, `sum_ready` is set high in the next clock cycle, and `sum_out` is updated.
- The accumulator continues to accumulate without resetting.

#### Window-Based Mode (ACCUM_MODE = 1)
- **Latency:** `window_size` clock cycles.

##### Explanation
- The accumulated sum and average are output only after `window_size` valid samples have been processed.
- The accumulator and sample count reset after outputting.

---

### 10. Examples

#### Example 1: ACCUM_MODE = 0 (Threshold-Based Continuous Accumulation)

#### Scenario
In this mode, the module accumulates input values continuously and does not reset the accumulator when thresholds are crossed. This allows for cumulative monitoring over time.

#### Parameters
- **DATA_WIDTH:** 16
- **THRESHOLD_VALUE_1:** 50
- **THRESHOLD_VALUE_2:** 100
- **SIGNED_INPUTS:** 1
- **ACCUM_MODE:** 0
- **WEIGHT:** 1

#### Inputs Over Time
- **data_valid:** Always 1 (data is valid in every cycle)
- **data_in:** `[10, 20, 30, 40, 50]` // Input values over time

#### Step-by-Step Calculations

##### Cycle 1
- **Input:** `data_in = 10`
- **Weighted Input:** `10 * 1 = 10`
- **New Sum:** `sum_accum + weighted_input = 0 + 10 = 10`
- **Threshold Checks:**
  - `threshold_1_comb:` `10 >= 50` or `10 <= -50 ⇒ False`
  - `threshold_2_comb:` `10 >= 100` or `10 <= -100 ⇒ False`
- **Outputs:**
  - `threshold_1 = 0`
  - `threshold_2 = 0`
  - `sum_ready = 0`
  - `sum_out` remains unchanged
- **Update Registers:**
  - `sum_accum` updated to `10`

##### Cycle 2
- **Input:** `data_in = 20`
- **Weighted Input:** `20 * 1 = 20`
- **New Sum:** `10 + 20 = 30`
- **Threshold Checks:**
  - `threshold_1_comb:` `30 >= 50` or `30 <= -50 ⇒ False`
  - `threshold_2_comb:` `30 >= 100` or `30 <= -100 ⇒ False`
- **Outputs:**
  - `threshold_1 = 0`
  - `threshold_2 = 0`
  - `sum_ready = 0`
  - `sum_out` remains unchanged
- **Update Registers:**
  - `sum_accum` updated to `30`

##### Cycle 3
- **Input:** `data_in = 30`
- **Weighted Input:** `30 * 1 = 30`
- **New Sum:** `30 + 30 = 60`
- **Threshold Checks:**
  - `threshold_1_comb:` `60 >= 50` or `60 <= -50 ⇒ True`
  - `threshold_2_comb:` `60 >= 100` or `60 <= -100 ⇒ False`
- **Outputs:**
  - `threshold_1 = 1`
  - `threshold_2 = 0`
  - `sum_ready = 1`
  - `sum_out = 60`
- **Update Registers:**
  - `sum_accum` updated to `60` (continues accumulating)

##### Cycle 4
- **Input:** `data_in = 40`
- **Weighted Input:** `40 * 1 = 40`
- **New Sum:** `60 + 40 = 100`
- **Threshold Checks:**
  - `threshold_1_comb:` `100 >= 50` or `100 <= -50 ⇒ True`
  - `threshold_2_comb:` `100 >= 100` or `100 <= -100 ⇒ True`
- **Outputs:**
  - `threshold_1 = 1`
  - `threshold_2 = 1`
  - `sum_ready = 1`
  - `sum_out = 100`
- **Update Registers:**
  - `sum_accum` updated to `100`

##### Cycle 5
- **Input:** `data_in = 50`
- **Weighted Input:** `50 * 1 = 50`
- **New Sum:** `100 + 50 = 150`
- **Threshold Checks:**
  - `threshold_1_comb:` `150 >= 50` or `150 <= -50 ⇒ True`
  - `threshold_2_comb:` `150 >= 100` or `150 <= -100 ⇒ True`
- **Outputs:**
  - `threshold_1 = 1`
  - `threshold_2 = 1`
  - `sum_ready = 1`
  - `sum_out = 150`
- **Update Registers:**
  - `sum_accum` updated to `150`

#### Example 2: ACCUM_MODE = 1 (Window-Based Accumulation with Averaging)

##### Scenario
In this mode, the module accumulates input values over a fixed number of samples (`window_size`) and outputs the sum and average when the window size is reached. The accumulator resets after outputting.

##### Parameters
- **DATA_WIDTH:** 16
- **THRESHOLD_VALUE_1:** 50
- **THRESHOLD_VALUE_2:** 100
- **SIGNED_INPUTS:** 1
- **ACCUM_MODE:** 1
- **WEIGHT:** 2 // Input weighting factor
- **window_size:** 5

##### Inputs Over Time
- **data_valid:** Always 1 (data is valid in every cycle)
- **data_in:** `[5, 10, 15, 20, 25]` // Input values over time

##### Step-by-Step Calculations

###### Cycle 1
- **Input:** `data_in = 5`
- **Weighted Input:** `5 * 2 = 10`
- **New Sum:** `sum_accum + weighted_input = 0 + 10 = 10`
- **Sample Count:** 1
- **Threshold Checks:**
  - `threshold_1_comb:` `10 >= 50` or `10 <= -50 ⇒ False`
  - `threshold_2_comb:` `10 >= 100` or `10 <= -100 ⇒ False`
- **Outputs:**
  - `threshold_1 = 0`
  - `threshold_2 = 0`
  - `sum_ready = 0`
  - `sum_out` remains unchanged
  - `avg_out` remains `0`
- **Update Registers:**
  - `sum_accum` updated to `10`
  - `sample_count` incremented to `1`

###### Cycle 2
- **Input:** `data_in = 10`
- **Weighted Input:** `10 * 2 = 20`
- **New Sum:** `10 + 20 = 30`
- **Sample Count:** 2
- **Threshold Checks:**
  - `threshold_1_comb:` `30 >= 50` or `30 <= -50 ⇒ False`
  - `threshold_2_comb:` `30 >= 100` or `30 <= -100 ⇒ False`
- **Outputs:**
  - `threshold_1 = 0`
  - `threshold_2 = 0`
  - `sum_ready = 0`
  - `sum_out` remains unchanged
  - `avg_out` remains `0`
- **Update Registers:**
  - `sum_accum` updated to `30`
  - `sample_count` incremented to `2`

###### Cycle 3
- **Input:** `data_in = 15`
- **Weighted Input:** `15 * 2 = 30`
- **New Sum:** `30 + 30 = 60`
- **Sample Count:** 3
- **Threshold Checks:**
  - `threshold_1_comb:` `60 >= 50` or `60 <= -50 ⇒ True`
  - `threshold_2_comb:` `60 >= 100` or `60 <= -100 ⇒ False`
- **Outputs:**
  - `threshold_1 = 1`
  - `threshold_2 = 0`
  - `sum_ready = 0`
  - `sum_out` remains unchanged
  - `avg_out` remains `0`
- **Update Registers:**
  - `sum_accum` updated to `60`
  - `sample_count` incremented to `3`

###### Cycle 4
- **Input:** `data_in = 20`
- **Weighted Input:** `20 * 2 = 40`
- **New Sum:** `60 + 40 = 100`
- **Sample Count:** 4
- **Threshold Checks:**
  - `threshold_1_comb:` `100 >= 50` or `100 <= -50 ⇒ True`
  - `threshold_2_comb:` `100 >= 100` or `100 <= -100 ⇒ True`
- **Outputs:**
  - `threshold_1 = 1`
  - `threshold_2 = 1`
  - `sum_ready = 0`
  - `sum_out` remains unchanged
  - `avg_out` remains `0`
- **Update Registers:**
  - `sum_accum` updated to `100`
  - `sample_count` incremented to `4`

###### Cycle 5
- **Input:** `data_in = 25`
- **Weighted Input:** `25 * 2 = 50`
- **New Sum:** `100 + 50 = 150`
- **Sample Count:** 5 (Window size reached)
- **Threshold Checks:**
  - `threshold_1_comb:` `150 >= 50` or `150 <= -50 ⇒ True`
  - `threshold_2_comb:` `150 >= 100` or `150 <= -100 ⇒ True`
- **Outputs:**
  - `threshold_1 = 1`
  - `threshold_2 = 1`
  - `sum_ready = 1`
  - `sum_out = 150`
  - `avg_out = 150 / 5 = 30`
- **Update Registers:**
  - `sum_accum` reset to `0`
  - `sample_count` reset to `0`

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
