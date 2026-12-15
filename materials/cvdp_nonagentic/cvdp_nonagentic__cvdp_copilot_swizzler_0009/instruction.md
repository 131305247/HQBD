Enhance the existing `swizzler` module by introducing an `operation_mode` interface, adding invalid‐mapping error detection, and ensuring stable outputs via a final bit‐reversal stage. The design now includes separate pipeline registers for swizzle, operation control, and final output, allowing more flexible data transformations while preserving signal integrity.

---

## Specifications

### 1. Operation Mode (`operation_mode`)

- **Purpose**  
  - Provide several common data transformations (passthrough, reverse, rotate, invert) on the swizzled data before final output.
- **Behavior**  
  - A 3-bit input (`operation_mode`) selects one of the following transformations:
    - `3'b000`: **Swizzle Only**  
      Outputs `swizzle_reg` directly without further modification.
    - `3'b001`: **Passthrough**  
      Behaves the same as `3'b000` in this design, preserving swizzled data.
    - `3'b010`: **Reverse**  
      Reverses bit positions of `swizzle_reg` (bit 0 ↔ bit `N-1`, etc.).
    - `3'b011`: **Swap Halves**  
      Takes the lower half of `swizzle_reg` and places it in the upper half, and vice versa.
    - `3'b100`: **Bitwise Inversion**  
      Flips each bit of `swizzle_reg` (e.g., `1010` → `0101`).
    - `3'b101`: **Circular Left Shift**  
      Left-shifts the entire register by 1 and wraps the MSB around to bit 0.
    - `3'b110`: **Circular Right Shift**  
      Right-shifts the entire register by 1 and wraps the LSB around to bit `N-1`.
    - `3'b111`: **Default / Same as Swizzle**  
      Applies no transformation beyond the swizzle.

---

### 2. Invalid‐Mapping Error Detection

- **Purpose**  
  - Identify cases where the mapping index exceeds the valid range of data lanes, thus producing an invalid result.
- **Behavior**  
  - The parameter `M = $clog2(N+1)` accommodates the ability to detect indices equal to `N`.  
  - Whenever `map_idx[i] ≥ N`, the module sets `temp_error_flag = 1`:
    - All swizzled data bits are driven to 0.
    - The error flag (`error_flag`) becomes `1` on the next clock.
  - Under valid conditions (`map_idx[i] < N` for all `i`), normal swizzling proceeds.

---

### 3. Swizzle and Config Control

- **Purpose**  
  - Map each output bit from an arbitrary input bit index, with optional immediate bit‐reversal controlled by `config_in`.
- **Behavior**  
  - **Swizzle Calculation:**  
    Each bit `i` of the temporary swizzle data is assigned `data_in[map_idx[i]]`.  
  - **`config_in = 1`:**  
    `processed_swizzle_data[i] = temp_swizzled_data[i]`  
    (straight mapping)  
  - **`config_in = 0`:**  
    `processed_swizzle_data[i] = temp_swizzled_data[N-1-i]`  
    (mirror the bits in place)

---

### 4. Final Bit Reversal

- **Purpose**  
  - Ensure the most significant bit in Verilog corresponds to the “leftmost” bit in external hex or binary representations.
- **Behavior**  
  - A final stage reindexes bits in `operation_reg` before driving `data_out`, such that `data_out[i] = operation_reg[N-1-i]`.  
  - This keeps the internal logic consistent for transformations while aligning the numerical output with typical MSB-left usage in testbenches or software.

---

### 5. Pipeline Registers

- **`swizzle_reg`**  
  - Captures the `processed_swizzle_data` each clock cycle.  
  - Combines with `error_reg` to hold the swizzle‐stage error status.
- **`operation_reg`**  
  - Applies the selected `operation_mode` to `swizzle_reg`.  
  - Updates each clock cycle or resets to 0 on reset.

---

### 6. Updated Inputs and Outputs

#### Inputs
- **`data_in [N-1:0]`**  
  Parallel data input lanes.  
- **`mapping_in [N*($clog2(N+1))-1:0]`**  
  Encoded mapping indices used to select which `data_in` bit drives each output lane.  
- **`config_in`**  
  Chooses whether to pass swizzled data directly (`1`) or reverse it immediately (`0`).  
- **`operation_mode [2:0]`**  
  Selects the final transformation to be applied to `swizzle_reg`.

#### Outputs
- **`data_out [N-1:0]`**  
  Final data output after swizzle, optional immediate reversal, and the selected operation mode.  
- **`error_flag`**  
  Asserts if any mapping index is invalid (`≥ N`), forcing `data_out` to all zero bits on that cycle.

---

### 7. Reset Behavior

- **Asynchronous or Synchronous Reset**  
  - When `reset` is asserted, all internal registers (`swizzle_reg`, `operation_reg`, `error_reg`, and `data_out`) clear to 0.  
  - Normal operation resumes once `reset` is deasserted.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
