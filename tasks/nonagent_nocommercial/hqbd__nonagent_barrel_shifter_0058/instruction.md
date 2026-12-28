Modify the `barrel_shifter` module to incorporate the following enhanced functionality. This includes adding new modes, parity calculations, and improved control mechanisms.

---

### **Changes to Modes**

#### **1. Expansion of the `mode` Signal**

- The `mode` input is expanded to allow up to 8 operation modes.
- The following modes are now supported:
    - **`3'b000`**: Logical Shift (Existing functionality).
    - **`3'b001`**: Arithmetic Shift (Existing functionality with sign preservation for right shifts).
    - **`3'b010`**: Rotate (Existing functionality for left and right rotations).
    - **`3'b011`**: Masked Shift (Logical shift combined with an AND operation using the `mask` input).
    - **`3'b100`**: Arithmetic Addition/Subtraction (New mode for basic arithmetic operations).
    - **`3'b101`**: Priority Encoder (New Functionality).
    - **`3'b110`**: Modulo Arithmetic Addition/Subtraction (New Functionality).
    - **`3'b111`**: Not supported 

#### **2. Details of New Modes**

1. **Arithmetic Addition/Subtraction (`3'b100`)**:
    
    - Performs basic arithmetic operations between `data_in` and `shift_bits`.
    - The operation is determined by the `left_right` signal:
        - **Addition**: If `left_right=1`, compute `data_out = data_in + shift_bits`.
        - **Subtraction**: If `left_right=0`, compute `data_out = data_in - shift_bits`.
    - This mode is purely arithmetic, without any wrapping or overflow handling:
        - If the result exceeds the range of `data_width`, the overflowed value is truncated to fit into the bit width of `data_out`.

2. **Priority Encoder (`3'b101`)**:
    
    - Determines the position of the highest set bit (`1`) in the `data_in` input.
    - Outputs the bit position in binary through `data_out`.
    - If `data_in` has no bits set (`0`), the output defaults to `0`.

3. **Modulo Arithmetic (`3'b110`)**:
    
    - Performs addition or subtraction with modulo wrapping to ensure the result is always within the range `[0, data_width-1]`.
    - **Modulo Addition**: `(data_in + shift_bits) % data_width`.
    - **Modulo Subtraction**: `(data_in - shift_bits) % data_width`.
    - The `left_right` signal controls the operation:
        - `left_right=1`: Addition.
        - `left_right=0`: Subtraction.

---

### **Parity Calculation**

- Parity determines whether the number of `1`s in a binary value is **even** or **odd**.
- **Even Parity**: The number of `1`s is even, and `parity_out=0`.
- **Odd Parity**: The number of `1`s is odd, and `parity_out=1`.

#### **Added Features for Parity Calculation**

1. **Enable Signal for Parity Calculation (`enable_parity`)**:
    
    - When `enable_parity=1`, the module computes the parity for the `data_out` value.
    - If `enable_parity=0`, parity calculation is disabled, and `parity_out=0`.

2. **How Parity is Calculated**:
    
    - Parity is computed as the XOR of all bits in `data_out`:  
        `parity_out = ^data_out`.

---

### **Control Enhancements**

#### **1. Enable Signal (`enable`)**

- Introduced a new `enable` input to control the module’s operation.
- Behavior:
    - If `enable=0`, the module retains the previous `data_out` value and sets `parity_out=0`.
    - If `enable=1`, the module performs the selected operation based on the `mode` and other inputs.

#### **2. Error Detection for Invalid Shift Bits**

- Added logic to detect and handle invalid shift operations:
    - If `shift_bits >= data_width`, the `error` signal is set to `1`.
    - In this case, `data_out` is set to `0` to indicate an invalid operation.

---

### **Examples for the Modifications**

#### **Arithmetic Addition/Subtraction (`3'b100`)**
- **Scenario**: Adding or subtracting `shift_bits` to/from `data_in`.
- **Inputs**:
  - `data_in = 0x0010 (binary: 0001 0000) (16 in decimal)`:
  - `shift_bits = 8`
  - `left_right = 1` (Addition)
- **Operation**: `data_out = data_in + shift_bits = 16 + 8 = 24`
- **Output**:
  - `data_out = 0x0018` (binary: 0001 1000)

#### **Priority Encoder (`3'b101`)**
- **Scenario**: Finding the position of the highest set bit in `data_in`.
- **Inputs**:
  - `data_in = 0x0840 (binary: 0000 1000 0100 0000)`
- **Operation**: The highest set bit is at position 11 (starting from 0 at the least significant bit).
- **Output**:
  - `data_out = 0x000B (binary: 0000 0000 0000 1011)`

#### **Modulo Arithmetic (`3'b110`)**
- **Scenario**: Performing modulo addition or subtraction to keep the result within `[0, data_width-1]`.
- **Inputs**:
  - `data_in = 0x0010 (16 in decimal)`
  - `shift_bits = 5`
  - `DATA_WIDTH = 16`
  - `left_right = 1` (Addition)
- **Operation**: `(data_in + shift_bits) % DATA_WIDTH = (16 + 5) % 16 = 5`
- **Output**:
  - `data_out = 0x0005`

#### **Parity Calculation**
- **Scenario**: Determining even or odd parity of `data_out`.
- **Inputs**:
  - `data_in = 0x1234 (binary: 0001 0010 0011 0100)`
  - `shift_bits = 4`
  - `mode = 3'b000` (Logical Shift Left)
  - `enable_parity = 1`
- **Intermediate Output**:
  - After shifting: `data_out = 0x2340 (binary: 0010 0011 0100 0000)`
- **Operation**:
  - Count the number of `1`s in `data_out`: `4`.
  - Even number of `1`s indicates even parity.
- **Output**:
  - `parity_out = 0` (Even parity)

#### **Invalid Shift Amount**
- **Scenario**: The module detects that `shift_bits` is equal to `data_width`, which is invalid for a shift operation.
- **Inputs**:
  - `data_in = 0x1234` (binary: `0001 0010 0011 0100`)
  - `shift_bits = 16` (invalid, as `shift_bits >= data_width`)
  - `mode = 3'b000` (Logical Shift)
  - `left_right = 1` (Shift Left)
  - `enable = 1` (Enable the operation)
  - `enable_parity = 1` (Enable parity calculation)

- **Operation**:
  - The `error` signal is set to `1` to indicate an invalid operation.
  - `data_out` is set to all zeros (`0000`), as per the error handling mechanism.
  - Parity calculation is skipped (or outputs `0`) since `data_out` is invalid.

- **Outputs**:
  - `data_out = 0x0000` (binary: `0000 0000 0000 0000`)
  - `parity_out = 0` (default, as parity calculation is skipped for invalid operations)
  - `error = 1` (error flag is set)

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
