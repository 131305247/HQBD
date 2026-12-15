Modify the RTL code to enhance the `barrel_shifter` module with additional functionalities, including advanced error signaling for detailed diagnostics and a new conditional bit manipulation mode for selective bit-level operations. 

---

## **New Functionalities Added**

### **1. Advanced Error Signaling**

- **Description**:
  - The `error` output has been enhanced from a single-bit signal to a **2-bit signal**, enabling detailed error diagnostics.
  - The `error` signal now encodes specific error types:
    - **`2'b00`**: No Error
    - **`2'b01`**: Invalid Mode
    - **`2'b10`**: Out-of-Range Shift
    - **`2'b11`**: Reserved for future use

- **Error Conditions**:
  - **Invalid Mode**:
    - Triggered if `mode` is not in the defined range (`3'b000` to `3'b111`).
  - **Out-of-Range Shift**:
    - Triggered if `shift_bits` is greater than or equal to `data_width`.

---

### **2. Conditional Bit Manipulation Mode**

- **New Mode**:
  - **`3'b111`**: Conditional Bit Manipulation
    - Introduces a mode to perform selective bit-level operations based on an input condition vector.

- **Description**:
  - Allows toggling, setting, or clearing specific bits in `data_in` based on the `condition` input and `bit_op_type`.

- **Inputs for Bit Manipulation**:
  - **`condition`**: A `data_width`-bit vector specifying which bits to manipulate.
  - **`bit_op_type`**: A 2-bit signal defining the operation:
    - **`2'b00`**: Toggle bits where `condition[i] = 1`
    - **`2'b01`**: Set bits to `1` where `condition[i] = 1`
    - **`2'b10`**: Clear bits to `0` where `condition[i] = 1`

- **Behavior**:
  - The output `data_out` is modified based on the selected operation type:
    - **Toggle**: `data_out = data_in ^ condition`
    - **Set**: `data_out = data_in | condition`
    - **Clear**: `data_out = data_in & ~condition`

- **Error Handling**:
  - If `bit_op_type` is invalid (e.g., `2'b11`), the module sets `error = 2'b01`.

---

## **Examples of New Functionalities**

### **Advanced Error Signaling**

#### **Scenario 1: Out-of-Range Shift**
- **Inputs**:
  - `data_in = 16'h1234`
  - `shift_bits = 16`
  - `mode = 3'b000` (Logical Shift)
- **Operation**:
  - `shift_bits` exceeds `data_width`.
- **Outputs**:
  - `data_out = 16'h0000`
  - `error = 2'b10` (Out-of-Range Shift)

#### **Scenario 2: Invalid Mode**
- **Inputs**:
  - `data_in = 16'h1234`
  - `mode = 3'b110` (Reserved Mode)
- **Operation**:
  - `mode` is invalid for the current configuration.
- **Outputs**:
  - `data_out = 16'h0000`
  - `error = 2'b01` (Invalid Mode)

---

### **Conditional Bit Manipulation**

#### **Scenario 1: Toggle Bits**
- **Inputs**:
  - `data_in = 16'b1010101010101010`
  - `condition = 16'b1111000011110000`
  - `bit_op_type = 2'b00` (Toggle)
  - `mode = 3'b111`
- **Operation**:
  - Toggle bits in `data_in` where `condition[i] = 1`.
- **Outputs**:
  - `data_out = 16'b0101101010101010`
  - `error = 2'b00` (No Error)

#### **Scenario 2: Set Bits**
- **Inputs**:
  - `data_in = 16'b1010101010101010`
  - `condition = 16'b1111000011110000`
  - `bit_op_type = 2'b01` (Set)
  - `mode = 3'b111`
- **Operation**:
  - Set bits in `data_in` where `condition[i] = 1`.
- **Outputs**:
  - `data_out = 16'b1111101011111010`
  - `error = 2'b00` (No Error)

#### **Scenario 3: Clear Bits**
- **Inputs**:
  - `data_in = 16'b1010101010101010`
  - `condition = 16'b1111000011110000`
  - `bit_op_type = 2'b10` (Clear)
  - `mode = 3'b111`
- **Operation**:
  - Clear bits in `data_in` where `condition[i] = 1`.
- **Outputs**:
  - `data_out = 16'b0000101000001010`
  - `error = 2'b00` (No Error)

#### **Scenario 4: Invalid Operation Type**
- **Inputs**:
  - `data_in = 16'b1010101010101010`
  - `condition = 16'b1111000011110000`
  - `bit_op_type = 2'b11` (Invalid)
  - `mode = 3'b111`
- **Operation**:
  - Invalid operation type for bit manipulation.
- **Outputs**:
  - `data_out = 16'h0000`
  - `error = 2'b01` (Invalid Operation)

---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
