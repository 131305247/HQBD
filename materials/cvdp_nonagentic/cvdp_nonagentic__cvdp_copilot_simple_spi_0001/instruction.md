Complete the given Verilog module to implement a state machine for a Serial Peripheral Interface (SPI). The module should handle data transmission in a serial format from a 16-bit input vector (`i_data_in`) using an SPI protocol. The design must include proper state transitions, signal handling, and timing synchronization to ensure accurate data transmission. Additional control inputs and status outputs must be incorporated as specified below to provide enhanced functionality and robustness.

---

## Specifications

### Inputs
1. **`i_clk`** (1-bit, Input):  
   - System clock signal for synchronous operations.  

2. **`i_rst_b`** (1-bit, Input):  
   - Active-low asynchronous reset. Upon activation, the system must reset all internal states and outputs.  

3. **`i_data_in`** (16-bit, Input):  
   - Input data vector to be serialized and transmitted through the SPI bus.  

4. **`i_enable`** (1-bit, Input):  
   - Control signal to enable or disable the block.  
     - High (`1`): The block operates normally, and data transmission occurs.  
     - Low (`0`): The block resets to the idle state, disabling transmission.  

5. **`i_fault`** (1-bit, Input):  
   - Indicates a fault condition. If asserted, the FSM transitions to an error state, halts all activity, and drives outputs to safe defaults.  

6. **`i_clear`** (1-bit, Input):  
   - Forces the FSM to immediately clear the current transaction, clear counters, and transition to the idle state.  

---

### Outputs
1. **`o_spi_cs_b`** (1-bit, Output):  
   - Active-low SPI chip select signal to indicate the start and end of a transmission. Default is logic high when idle.  

2. **`o_spi_clk`** (1-bit, Output):  
   - SPI clock signal for synchronizing data transfers. The clock signal toggles during transmission. Default is logic low when idle or disabled.  

3. **`o_spi_data`** (1-bit, Output):  
   - Serialized SPI data output derived from the `i_data_in` input vector. Default is logic low when idle or disabled.  

4. **`o_bits_left`** (5-bit, Output):  
   - Tracks the number of bits remaining to be transmitted during the SPI session. Default is `0x10` (all bits remaining).  

5. **`o_done`** (1-bit, Output):  
   - Pulses high for exactly one clock cycle when a transaction is successfully completed or the FSM transitions to an error state.  

6. **`o_fsm_state`** (2-bit, Output):  
   - Reflects the internal FSM state for external monitoring:  
     - `00` = Idle  
     - `01` = Transmit  
     - `10` = Clock Toggle  
     - `11` = Error 

---

## Behavioral Requirements

1. **FSM States**:  
   - **Idle** (`00`): Initialize SPI signals (`o_spi_cs_b = 1`, `o_spi_clk = 0`) and wait for `i_enable = 1` to begin transmission.  
   - **Transmit** (`01`): Activate SPI signals (`o_spi_cs_b = 0`), load the MSB of `i_data_in` into `o_spi_data`, and start shifting the bits out sequentially.  
   - **Clock Toggle** (`10`): Toggle `o_spi_clk` to latch `o_spi_data` externally, decrement `o_bits_left`, and determine if more bits remain to be transmitted. If all bits are sent, assert `o_done` and transition to Idle.  
   - **Error** (`11`): Entered upon assertion of `i_fault`. All SPI outputs are driven to safe values (`o_spi_cs_b = 1`, `o_spi_clk = 0`, `o_spi_data = 0`,`o_done`=0,`o_bits_left=10`), and the FSM remains here until cleared or reset.  

2. **Control Signals**:  
   - **Enable (`i_enable`)**:  
     - If asserted (`1`): FSM proceeds through normal transmission states (`Transmit` and `Clock Toggle`).  
     - If deasserted (`0`): FSM immediately transitions to Idle and resets all active outputs.  
   - **Clear (`i_clear`)**:  
     - When asserted, FSM immediately transitions to Idle, resetting all counters and outputs regardless of the current state.  

3. **Done Signal (`o_done`)**:  
   - Asserted (high) for one clock cycle upon successful completion of transmission.

4. **FSM State Output (`o_fsm_state`)**:  
   - Reflects the current FSM state in real-time for external monitoring.  

## Verilog Code

```verilog

module spi_fsm (
    input  wire         i_clk,       // System clock
    input  wire         i_rst_b,     // Active-low async reset
    input  wire [15:0]  i_data_in,   // Parallel 16-bit data to transmit
    input  wire         i_enable,    // Enable block
    input  wire         i_fault,     // Fault indicator
    input  wire         i_clear,     // Forces FSM to clear/idle
    
    output reg          o_spi_cs_b,  // SPI chip select (active-low)
    output reg          o_spi_clk,   // SPI clock
    output reg          o_spi_data,  // Serialized SPI data out
    output reg [4:0]    o_bits_left, // Bits left to transmit
    output reg          o_done,      // Single-cycle pulse when done or error
    output reg [1:0]    o_fsm_state  // FSM state for external monitoring
);

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
