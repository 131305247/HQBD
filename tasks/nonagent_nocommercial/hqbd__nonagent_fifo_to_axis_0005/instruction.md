Enhance the existing `ping_pong_fifo_2_axi_stream` RTL module by introducing **flush** and **pause** control functionalities, improving internal data handling, and ensuring stable outputs.

---

## Specifications

### 1. Flush Control (`i_flush`)  
- **Purpose:**  
  - Allows the module to reset its state and clear any pending transactions immediately.  
- **Behavior:**  
  - When `i_flush` is asserted:
    - The state machine transitions to the `IDLE` state.
    - All internal registers, including `block_size_reg`, `data_count`, and `fifo_data_valid`, are cleared.
    - Output signals (`o_axi_valid`, `o_axi_last`, `o_block_fifo_act`, etc.) are set to default values.
    - The module stops any ongoing operations and discards pending data.  

---

### 2. Pause Control (`i_pause`)  
- **Purpose:**  
  - Temporarily suspends data transmission without resetting the state machine or clearing internal states.  
- **Behavior:**  
  - In the `SEND_AXI` state, when `i_pause` is asserted:
    - Data transmission to the AXI output (`o_axi_valid`, `o_axi_data`, and `o_axi_user`) is halted.
    - The state machine remains in the `SEND_AXI` state, retaining its current state.
    - Once `i_pause` is deasserted, data transmission resumes without loss of data.  

---

### 3. Enhanced State Management  
The updated state machine now handles the following states:  

- **`IDLE` State:**
  - The module waits for the FIFO to indicate readiness (`i_block_fifo_rdy`).  
  - Upon readiness:
    - The module activates the FIFO (`o_block_fifo_act`).
    - The block size is captured (`block_size_reg`).
    - Transitions to the `READ_FIFO` state.

- **`READ_FIFO` State:**
  - The module requests data from the FIFO (`o_block_fifo_stb`).  
  - Once data is latched, it transitions to the `SEND_AXI` state.  
  - Data validity is indicated using the internal signal `fifo_data_valid`.

- **`SEND_AXI` State:**
  - Data is sent to the AXI interface when:
    - `fifo_data_valid` is asserted.
    - AXI ready signal (`i_axi_ready`) is active.
    - `i_pause` is not asserted.  
  - If `i_pause` is asserted, the state machine holds in `SEND_AXI` and suspends transmission until `i_pause` is deasserted.
  - If the last data word is sent (`data_count >= block_size_reg`), the module asserts `o_axi_last` and transitions back to `IDLE`.

- **Flush Handling:**  
  - At any state, if `i_flush` is asserted:
    - The state machine immediately transitions to `IDLE`.
    - Internal registers and pending transactions are reset.

---

### 4. Improved Data Handling  
- **Intermediate Data Register (`fifo_data_reg`):**
  - Stores the data word read from the FIFO for AXI transmission.
- **Data Validity Flag (`fifo_data_valid`):**
  - Indicates when valid data is available for transmission.  
- **Pending Data Indicator (`data_pending`):**
  - Tracks when the module is waiting for the next data word from the FIFO.  

---

### 5. Signal Stability  
- To prevent undefined states (`X` or `Z`) on outputs:  
  - All output signals (`o_axi_user`, `o_axi_valid`, `o_axi_last`, `o_block_fifo_act`, `o_block_fifo_stb`) are assigned default values (`0`) at the start of each clock cycle.  
  - `o_axi_user` is explicitly set to `0` when no valid data is being transmitted.

---

### 6. Updated Inputs and Outputs  

#### Inputs:  
- **`i_flush`:** Forces immediate reset of the state machine and clears pending operations.  
- **`i_pause`:** Temporarily suspends AXI data transmission without affecting internal states.  
- **`i_block_fifo_rdy`:** Indicates FIFO readiness for data transfer.  
- **`i_block_fifo_size [23:0]`:** Specifies the size of the data block to be transmitted.  
- **`i_block_fifo_data [(DATA_WIDTH + 1)-1:0]`:** Data word read from the FIFO.  
- **`i_axi_user [3:0]`:** AXI user signal input.  
- **`i_axi_clk`:** Clock signal.  
- **`i_axi_ready`:** AXI ready signal indicating readiness to accept data.

#### Outputs:  
- **`o_block_fifo_act`:** Indicates the module is actively reading from the FIFO.  
- **`o_block_fifo_stb`:** Strobe signal requesting data from the FIFO.  
- **`o_axi_valid`:** Indicates valid data is available on the AXI interface.  
- **`o_axi_data [DATA_WIDTH-1:0]`:** Data word sent to the AXI interface.  
- **`o_axi_last`:** Indicates the last data word in the block.  
- **`o_axi_user [3:0]`:** User signal passed to the AXI interface.
---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
