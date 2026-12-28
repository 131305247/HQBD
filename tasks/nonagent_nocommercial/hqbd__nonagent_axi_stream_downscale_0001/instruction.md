Complete the given partial SystemVerilog code for an AXI stream data digital circuit conversion that supports downscaling for single-channel input data from a higher 16-bit width to a smaller width of 8-bits. 

Design Specification of `axis_resize` module:
Interface:
Inputs:
- `clk` (1-bit): Global Clock signal.
- `resetn` (1-bit): An active-low synchronous reset signal. When asserted, this signal resets the internal flip-flops, forcing the output to a known state.
- `s_valid` (1-bit): Indicates that the slave is driving a valid transfer.
- `s_data` (16-bits, [15:0] ): This is the primary payload data from AXI slave.
- `m_ready` (1-bit): indicates that the slave can accept a transfer in the current cycle.

Output:
- `s_ready` (1-bit): Indicates that the slave can accept a transfer in the current cycle.
- `m_valid` (1-bit): Indicates that the master is driving a valid transfer.
- `m_data` (8-bits, [7:0] ): This is the primary payload data to AXI master.


### Description of AXI stream data downsizer Functionality:

The `axis_resize` module is designed to downscale single-channel input data from a wider bus to a narrower bus. As a result, a single transaction from the slave must be split into two transactions on the master to complete the operation.

**Reset Behavior (resetn):**
- When the` resetn` signal is de-asserted (active low):
- All flip-flops in the encoder are reset to a known state (typically logic low).
- The `m_data` signal is held at a known value (e.g., all zeroes) while the reset is active.

---

## **Task: Complete the SystemVerilog Implementation**

Using the provided specifications, complete the following SystemVerilog template. Ensure correctness, proper syntax and synthesizability.  


```

module axis_resize (


  input                                           clk,          //Global clock signal: Signals are sampled on the rising edge of clk
  input                                           resetn,       //The global reset signal: resetn is synchronous active-LOW reset.

  input                                           s_valid,      //The s_axis_valid signal indicates that the slave is driving a valid transfer.
  output  reg                                     s_ready,      //The s_axis_ready indicates that the slave can accept a transfer in the current cycle.
  input       [15:0]  s_data,                                   //The s_axis_data is the primary payload data from slave.

  output  reg                                     m_valid,      //The m_axis_valid indicates that the master is driving a valid transfer.
  input                                           m_ready,      //The m_axis_ready indicates that the slave can accept a transfer in the current cycle.
  output  reg [7:0] m_data                                      //The m_axis_data is the primary payload data to master.
);

//insert your implementation here

endmodule


```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
