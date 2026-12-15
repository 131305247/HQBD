Complete the provided **SystemVerilog** code for a parameterized rounding module that implements **IEEE-compliant rounding operations**. The design must support multiple rounding modes for a fixed-point input of `WIDTH` bits, generating an output rounded according to the specified logic. Include additional functionality to detect precision loss (`inexact`), overflow (`cout`), and rounding direction (`r_up`). Ensure the design is fully combinational.

---

### **Specifications**:

#### **Inputs**:
- **`in_data`**: 
  - Data type: Fixed-point, `logic [WIDTH-1:0]` 
  - Description: The input value to be rounded.
  - Constraints: WIDTH is an integer parameter with, a minimum value of `2`. Default: `24`.

- **`sign`**: 
  - Data type: `logic` (1 bit)
  - Description: Sign bit indicating the polarity of the input (`0 = positive`, `1 = negative`).

- **`roundin`**:
  - Data type: `logic` (1 bit)
  - Description: Indicates if rounding is required.

- **`stickyin`**:
  - Data type: `logic` (1 bit)
  - Description: Indicates precision loss in trailing bits.

- **`rm`**:
  - Data type: `logic [2:0]`
  - Description: Rounding mode selection.
  - Supported Modes:
    - **`RNE` (Round to Nearest, Even)**: `3'b000`
    - **`RTZ` (Round Toward Zero)**: `3'b001`
    - **`RUP` (Round Toward Positive Infinity)**: `3'b010`
    - **`RDN` (Round Toward Negative Infinity)**: `3'b011`
    - **`RMM` (Round to Nearest Maximum Magnitude)**: `3'b100`

#### **Outputs**:
- **`out_data`**: 
  - Data type: `logic [WIDTH-1:0]`
  - Description: Rounded output value.

- **`inexact`**:
  - Data type: `logic` (1 bit)
  - Description: Indicates precision loss due to rounding.

- **`cout`**:
  - Data type: `logic` (1 bit)
  - Description: Detects overflow in the rounding operation.

- **`r_up`**:
  - Data type: `logic` (1 bit)
  - Description: Indicates if rounding up occurred.

---

### **Behavior**:

1. **Combinational Design**:
   - The design must be entirely combinational with no sequential elements or dependencies on clock/reset signals.

2. **Edge Cases**:
   - If `rm` specifies an unsupported mode (i.e., values other than `3'b000` to `3'b100`), the design should default to no rounding (equivalent to `RTZ` behavior).

3. **Precision Loss Detection**:
   - Set `inexact = 1` if either `roundin` or `stickyin` is `1`.

4. **Overflow Handling**:
   - Set `cout = 1` if the rounded value exceeds the representable `WIDTH` range.

5. **Rounding Modes**:
   - **RNE**: Round to the nearest value, with ties resolved by rounding to the nearest even.
   - **RTZ**: Truncate the fractional part without rounding up.
   - **RUP**: Round towards positive infinity (ceiling behavior).
   - **RDN**: Round towards negative infinity (floor behavior).
   - **RMM**: Round away from zero, regardless of sign.

---

### **Example Scenarios**:

1. **RNE (Round to Nearest, Even)**:
   - **Inputs**: 
     - `in_data = 24'b000000000000000000010101`
     - `rm = 3'b000`, `roundin = 1`, `stickyin = 1`
   - **Outputs**: 
     - `out_data = 24'b000000000000000000011000`
     - `inexact = 1`, `cout = 0`, `r_up = 1`

2. **RTZ (Round Toward Zero)**:
   - **Inputs**: 
     - `in_data = 24'b111111111111111111110110`
     - `rm = 3'b001`, `roundin = 0`, `stickyin = 1`
   - **Outputs**: 
     - `out_data = 24'b111111111111111111110110`
     - `inexact = 1`, `cout = 0`, `r_up = 0`

3. **Unsupported `rm` Value**:
   - **Inputs**:
     - `in_data = 24'b011111111111111111111111`
     - `rm = 3'b101`, `roundin = 1`, `stickyin = 0`
   - **Outputs**:
     - `out_data = 24'b011111111111111111111111`
     - `inexact = 0`, `cout = 0`, `r_up = 0`

---

### **Partial Code Skeleton**:

```systemverilog
module rounding #(
  parameter WIDTH = 24
)(
  input logic  [WIDTH-1:0] in_data      , // Input value for rounding
  input logic              sign    , // Indicates sign of input (1: negative, 0: positive)
  input logic              roundin , // Round bit
  input logic              stickyin, // Sticky bit for precision
  input logic  [2:0]       rm      , // Rounding mode
  output logic [WIDTH-1:0] out_data     , // Rounded output
  output logic             inexact , // Indicates precision loss
  output logic             cout    , // Carry-out_data signal
  output logic             r_up      // Indicates rounding up
);

  
  localparam RNE = 3'b000; 
  localparam RTZ = 3'b001; 
  localparam RUP = 3'b010; 
  localparam RDN = 3'b011; 
  localparam RMM = 3'b100; 

  logic rounding_up;

  always_comb begin
    case (rm)
      RNE: rounding_up = /* Insert logic here */;
      RTZ: rounding_up = /* Insert logic here */;
      RUP: rounding_up = /* Insert logic here */;
      RDN: rounding_up = /* Insert logic here */;
      RMM: rounding_up = /* Insert logic here */;
      default: rounding_up = 1'b0; // Default to no rounding
    endcase

  end

  // Output assignments
  assign out_data = /* Insert logic here */;
  assign inexact = /* Insert logic here */;
  assign cout = /* Insert logic here */;
  assign r_up = /* Insert logic here */;

endmodule
```

---

### **Task Requirements**:
1. Implement the missing logic for rounding modes.
2. Provide proper tie-breaking for `RNE` mode.
3. Ensure synthesizability (no initial blocks, latches, etc.).

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
