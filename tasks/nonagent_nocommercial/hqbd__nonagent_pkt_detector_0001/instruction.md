Complete the provided partial Verilog code for the **`pkt_detector`** module to implement a state-machine-based packet detection system. The module identifies valid packets marked by specific `START_SYMBOL` and `END_SYMBOL` markers, processes incoming data, and updates detection flags and counters based on the packet header byte.

---

## Interface

### **Module Name**: `pkt_detector`

#### Parameters:
- **`PKT_CNT_WIDTH`**: This is a parameter defining the width of the packet counter; the default value is 4.

#### Inputs:
- **`clk`**: Positive-edge-triggered clock signal.
- **`reset`**: Active-low asynchronous reset.
- **`data_in`**: 8-bit input data stream.
- **`data_k_flag`**: Control signal indicating valid control symbols.

#### Outputs:
- **`pkt_count`**: Counter for the number of valid packets detected.
- **`pkt_data`**: 160-bit output holding the last valid packet.
- Detection flags for packet operation types:
  - **`mem_read_detected`**, **`mem_write_detected`**, **`io_read_detected`**, **`io_write_detected`**
  - **`cfg_read0_detected`**, **`cfg_write0_detected`**, **`cfg_read1_detected`**, **`cfg_write1_detected`**
  - **`completion_detected`**, **`completion_data_detected`**
- **`error_detected`**: Signal indicating invalid packet sequences.

---

## Design Overview

The **`pkt_detector`** module operates based on a finite state machine with the following states:
- **`S_IDLE`**: Waits for the start of a packet (`START_SYMBOL`) with `data_k_flag` asserted.
- **`S_ACTIVE`**: Accumulates 20 bytes into a shift register while processing the packet.
- **`S_WAIT_END`**: Validates the `END_SYMBOL` and checks the packet header for operations.
- **`S_ERROR`**: Flags invalid sequences and resets the packet accumulation.

The module extracts data from a shift register, updates packet counters, and raises detection flags based on the packet header byte.

---

## Instructions for Implementation

### Tasks:
1. **State Machine Completion**:
   - Implement transitions and output logic for `curr_state` and `nxt_state` based on the packet sequence.

2. **Packet Data Accumulation**:
   - Manage the shift register (`pkt_reg`) to store packet data.
   - Increment the byte counter (`byte_cnt`) and reset it appropriately.

3. **Packet Validation**:
   - Check the `END_SYMBOL` and update `pkt_data` and `pkt_count` upon packet completion.
   - Decode the packet header (`pkt_reg[31:24]`) to set detection flags.

4. **Error Handling**:
   - Flag invalid packets in the `S_ERROR` state.
   - Ensure robust recovery to `S_IDLE` for subsequent packets.

5. **Reset Behavior**:
   - Initialize all outputs and internal signals in their default states upon reset.

---

## Assumptions
- Input `data_in` is valid binary data, and `data_k_flag` indicates the validity of control symbols.
- The system operates synchronously with a single clock domain.

---

### Provided Partial Code
```verilog
module pkt_detector #(
    parameter PKT_CNT_WIDTH = 4
) (
    input  logic                       reset,
    input  logic                       clk,
    input  logic [7:0]                 data_in,
    input  logic                       data_k_flag,
    output logic [PKT_CNT_WIDTH - 1:0] pkt_count,
    output logic [159:0]               pkt_data,
    output logic                       mem_read_detected,
    output logic                       mem_write_detected,
    output logic                       io_read_detected,
    output logic                       io_write_detected,
    output logic                       cfg_read0_detected,
    output logic                       cfg_write0_detected,
    output logic                       cfg_read1_detected,
    output logic                       cfg_write1_detected,
    output logic                       completion_detected,
    output logic                       completion_data_detected,
    output logic                       error_detected
);

localparam [7:0] START_SYMBOL = 8'hFB;
localparam [7:0] END_SYMBOL   = 8'hFD;
localparam       PKT_BYTES    = 20;

typedef enum logic [1:0] {
    S_IDLE     = 2'b00,
    S_ACTIVE   = 2'b01,
    S_WAIT_END = 2'b10,
    S_ERROR    = 2'b11
} state_t;

state_t curr_state, nxt_state;

logic [7:0]    byte_cnt;
logic [159:0]  pkt_reg;

// State Register
always_ff @(posedge clk or negedge reset) begin
    if (!reset)
        curr_state <= S_IDLE;
    else
        curr_state <= nxt_state;
end

// Next State Logic
always_comb begin
    case (curr_state)
        S_IDLE: 
            if ((data_in == START_SYMBOL) && (data_k_flag == 1'b1))
                nxt_state = S_ACTIVE;
            else
                nxt_state = S_IDLE;

        S_ACTIVE: 
            if (byte_cnt == PKT_BYTES)
                nxt_state = S_WAIT_END;
            else
                nxt_state = S_ACTIVE;

        S_WAIT_END: 
            if (pkt_reg[159:152] == END_SYMBOL)
                nxt_state = S_IDLE;
            else
                nxt_state = S_ERROR;

        S_ERROR: 
            if ((data_in == START_SYMBOL) && (data_k_flag == 1'b1))
                nxt_state = S_ACTIVE;
            else
                nxt_state = S_ERROR;

        default: nxt_state = S_IDLE;
    endcase
end

// Insert logic to:
// 1. Update `byte_cnt` and `pkt_reg` during `S_ACTIVE`.
// 2. Validate the packet and update `pkt_data`, `pkt_count`, and flags in `S_WAIT_END`.
// 3. Set `error_detected` appropriately in `S_ERROR`.

endmodule
```

---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
