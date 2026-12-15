Complete the provided SystemVerilog code named `sync_muller_c_element`, which implements a synchronous Muller C-element - a fundamental circuit in used to compute the logical consensus of its inputs, outputting 1 only when all inputs are 1 and 0 only when all inputs are 0, while maintaining its state otherwise. This module processes input signals through a configurable pipeline and produces a single-bit output based on the state of the inputs in the final pipeline stage.

Below are the specifications for the incomplete parts of the module:

---

## Module Specifications

### Clock Synchronization
- The module operates on the **positive edge of the clock (`clk`)**. All sequential logic, including reset behavior, pipeline updates, and output computation, must be synchronized with the rising edge of `clk`.

### Reset Behavior
- The module uses a **synchronous active-high reset (`srst`)**. When reset is asserted:
  1. The pipeline and the output are reset to `0`.
  2. After reset is released, the pipeline starts processing new input signals.

### Clock Enable (`clk_en`) and Output Relation
- The clock enable signal (`clk_en`) directly affects the pipeline stages and, consequently, the output signal:
  1. When `clk_en` is **high**, input data propagates through the pipeline, and the output (`out`) is updated based on the inputs in the final pipeline stage.
  2. When `clk_en` is **low**, the pipeline retains its current state, and the output remains unchanged, regardless of changes in the input signals.
  3.  Changes to the input signals while `clk_en` is low are ignored by the pipeline.

### Clear (`clr`)
- The clear signal (`clr`) provides an additional method to reset the pipeline and output:
  1. When `clr` is asserted, all pipeline stages and the output (`out`) are cleared to `0`.

### Pipeline Behavior
- The module processes the inputs through a pipeline with a configurable depth (`PIPE_DEPTH`):
  1. The first stage of the pipeline captures the input signals when `clk_en` is high.
  2. Each subsequent stage propagates data from the previous stage.
  3. If `clk_en` is low, the pipeline retains its current state.
  4. **Minimum `PIPE_DEPTH`**: The pipeline must have a minimum depth of 1.

### Output Logic
- The module generates a single-bit output (`out`) based on the state of the inputs in the **final stage** of the pipeline:
  1. The output is set to `1` if all bits of the input propagated to the final pipeline stage are high.
  2. The output is set to `0` if all bits of the input propagated to the final pipeline stage are low.
  3. Otherwise, the output retains its previous state.

### Latency
- The total latency of the module is **`PIPE_DEPTH + 1` clock cycles**:
  1. The pipeline takes `PIPE_DEPTH` cycles to propagate input signals to the final stage.
  2. An additional clock cycle is required for the output to reflect the state of the final pipeline stage.

---

## Logic to Complete

1. **Pipeline Logic**:
   - Implement the logic for propagating inputs through the pipeline stages.
   - Ensure the first stage captures the input signals, and subsequent stages propagate data correctly.
   - Retain pipeline values when `clk_en` is low.

2. **Output Logic**:
   - Implement the computation of the output signal based on the state of the inputs in the final pipeline stage.

```
module sync_muller_c_element #(
  parameter NUM_INPUT  = 2, // Number of input signals
  parameter PIPE_DEPTH = 1  // Number of pipeline stages
) (
  input  logic                  clk   , // Clock signal
  input  logic                  srst  , // Synchronous reset signal
  input  logic                  clr   , // Clear pipeline and output
  input  logic                  clk_en, // Clock enable signal
  input  logic  [NUM_INPUT-1:0] inp   , // Input signals (NUM_INPUT-width vector)
  output logic                  out     // Output signal
);

  // Pipeline to store intermediate states of inputs
  logic [(PIPE_DEPTH*NUM_INPUT)-1:0] pipe;
  genvar i;

  // Generate block for pipeline implementation
  generate
      // Insert code here for pipeline logic
  endgenerate

  // Insert code here for Output logic

endmodule


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
