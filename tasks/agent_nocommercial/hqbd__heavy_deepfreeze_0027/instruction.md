You’ll find the `line_buffer_controller` module in `/code/examples/synthetic_mnet_0.25/synthetic_mnet_025_rtl_w2_a8/line_buffer_controller.sv`

The verification team has identified multiple functional Bugs in the line_buffer_controller.sv RTL.

**Task:**  
- Analyze the `line_buffer_controller.sv` RTL and identify and fix logic bugs.

# Directives to Improve `line_buffer_controller` RTL Module -

When running the design with the current RTL implementation, the following issues were observed in signal behavior, synchronization, and logical organization:

---

## 1. Row Completion Synchronization

**Expected:**

- The `padrow_complete` signal should assert one cycle after the `row_complete` pulse, using a single register stage to minimize logic depth while preserving synchronization accuracy.

**Actual:**

- `padrow_complete` is always HIGH due to both `row_complete_D1` and `row_complete_D2` being statically assigned to `1'b1`.

---

## 2. Counter Reset and Progression

**Expected:**

- On reset or `padrow_complete`, `col_ptr` and `init_col_ptr` should be initialized to the value of `PAD`, while `global_col_ptr` should preserve its value unless explicitly reset for pad region timing.

**Actual:**

- `col_ptr` is reset to `3'd7`, `init_col_ptr` to `3'd6`, and `global_col_ptr` to `8'h00`, with no dependency on `PAD`.

---

## 3. Column Pointer Advancement

**Expected:**

- `col_ptr` should wrap from `KER_SIZE-1` back to 0 when `valid` is HIGH, and `init_col_ptr` should increment only up to `KER_SIZE-1`, staying stable afterward.

**Actual:**

- `col_ptr` and `init_col_ptr` are assigned to themselves and never increment.

---

## 4. Left Padding Mask Generation

**Expected:**

- The `left_pad_mask` should dynamically shift as the convolution window slides over the left-padded region, progressively deactivating HIGH bits as more valid data enters.

**Actual:**

- `left_pad_mask` is assigned a static all-ones value when `PAD > 0`.

---

## 5. Right Padding Trigger and Mask

**Expected:**

- The `right_pad_valid` signal should be asserted only after the main data region ends (e.g., `global_col_ptr == INPUT_X_DIM - PAD - 1`) and for `KER_SIZE` cycles afterward. The `right_pad_mask` should dynamically shift to indicate how many zeros are being padded at the tail.

**Actual:**

- `right_pad_valid` is hardcoded to `1'b1`, `right_pad_mask` is hardcoded to all-ones, and `right_pad_en` is always enabled.

---

## 6. Global Column Pointer Behavior

**Expected:**

- The `global_col_ptr` should increment only on valid cycles and not reset with every `padrow_complete`, allowing it to track convolution progress into right padding.

**Actual:**

- `global_col_ptr` is reset on every `padrow_complete` and never incremented.

---

## 7. Parameter Validation

**Expected:**

- A design-time check should ensure `PAD <= KER_SIZE` to avoid invalid left/right pad masking or buffer overflow in hardware.

**Actual:**

- No parameter validation is present.

---

**Deliverables:**  
  - Corrected RTL code with all functional fixes.  

**Your task**:

- Locate the buggy RTL at `/code/examples/synthetic_mnet_0.25/synthetic_mnet_025_rtl_w2_a8/line_buffer_controller.sv`.
- Fix the RTL so that all the bugs outlined above are resolved.
- Place the corrected `line_buffer_controller.sv` in `/code/examples/synthetic_mnet_0.25/synthetic_mnet_025_rtl_w2_a8/`.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
