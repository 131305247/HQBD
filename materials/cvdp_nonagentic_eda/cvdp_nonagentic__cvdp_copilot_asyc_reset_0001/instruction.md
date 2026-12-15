Can you generate SystemVerilog assertions to validate the behavior and specifications of the `async_reset` module based on the design specifications provided? Below are the module details and design requirements for assertion development.

---

### Specifications

#### **Module IO Specifications**
- **Inputs**:
  - `clk`: Positive edge-triggered clock signal.
  - `reset`: Asynchronous reset signal (active-high). When asserted, it initializes the module.
  
- **Outputs**:
  - `release_reset_o`: Indicates when the reset can be safely released (asserted when `cnt_q < 8`).
  - `gate_clk_o`: Controls clock gating (asserted when `(cnt_q < 14)` and `(cnt_q != 0)`).
  - `cnt_q`: a 5-bit counter that decrements to zero when reset is de-asserted.

#### **Design Specifications**
The circuit takes an asynchronous reset as input, which is synchronized to the clock (`clk`) domain. The circuit drives two critical output signals:

1. **`release_reset_o`**: This signal indicates when it is safe to deassert the reset for the rest of the circuit.
2. **`gate_clk_o`**: This signal gates the clock to the rest of the circuit.

The design must meet the following specifications:
- **Reset Deassertion Safety**:
  - The reset should only be released if the asynchronous reset input (`reset`) has been de-asserted (driven low) for at least 5 cycles.
- **Clock and Reset Tree Timing**:
  - The clock tree time is 7 cycles, while the reset tree time is 8 cycles. These timing requirements must be accounted for in the logic driving `release_reset_o` and `gate_clk_o`.

---

### Assertion Requirements

1. **Asynchronous Reset Behavior**:
   - Validate that the counter (`cnt_q`) initializes to `5'h11` (decimal 17) when the asynchronous `reset` is asserted.

2. **Reset Synchronization**:
   - Ensure that the reset is held low for at least 5 cycles before deasserting the `release_reset_o` signal.

3. **Counter Behavior**:
   - Verify that the counter decrements correctly until it reaches 0.
   - Ensure that the counter does not decrement below 0.

4. **Output Signal Validation**:
   - Validate the correct behavior of `release_reset_o` (asserted when reset deassertion conditions are satisfied).
   - Verify the correct behavior of `gate_clk_o` (asserted when `(cnt_q < 14)` and `(cnt_q != 0)`).

---

### RTL Code (Without Assertions)

```systemverilog
module async_reset (
  input   logic        clk,
  input   logic        reset,

  output  logic        release_reset_o,
  output  logic        gate_clk_o,
  output  logic [4:0]  cnt_q  
);

  // --------------------------------------------------------
  // Asynchronous reset and counter logic
  // --------------------------------------------------------
  always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
      cnt_q <= 5'h11; // Initialize to 17
    end else begin
      if (cnt_q > 0) begin
        cnt_q <= cnt_q - 1;
      end else begin
        cnt_q <= cnt_q; // Hold at 0
      end
    end
  end

  // --------------------------------------------------------
  // Output assignments
  // --------------------------------------------------------
  assign gate_clk_o      = (cnt_q < 5'hE) && (cnt_q != 0); // (cnt_q < 14) && (cnt_q != 0)
  assign release_reset_o = (cnt_q < 5'h8);                  // (cnt_q < 8)

endmodule
```

---

Can you add SystemVerilog assertions to this RTL design to validate all specified behaviors? Please ensure assertions provide clear error messages for simulation failures and follow industry standards for concise, effective verification.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
