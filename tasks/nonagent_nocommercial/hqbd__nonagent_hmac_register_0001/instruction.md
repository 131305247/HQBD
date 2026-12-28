Complete the given partial SystemVerilog code for the `hmac_reg_interface` module to provide a simplified register interface for configuring and interacting with HMAC (Hash-based Message Authentication Code) computation. The design supports register read/write operations and maintains a valid signal indicating the availability of valid HMAC data.

---

## Parameter Definitions

| Parameter      | Default Value | Description                                   | Constraints                                                               |
|----------------|---------------|-----------------------------------------------|---------------------------------------------------------------------------|
| `DATA_WIDTH`   | 8             | Data width for input and output data.         | Must be at least 2 and even values (2, 4, 6, 8, etc)                      |
| `ADDR_WIDTH`   | 8             | Address width for input addresses.            | Must be at least 4.                                                       |

---

## Port Definitions

# Module Ports Description

| Port Name       | Direction | Width                | Description                                                                                                     |
|-----------------|-----------|----------------------|-----------------------------------------------------------------------------------------------------------------|
| `clk`           | Input     | 1                    | Clock signal.                                                                                                   |
| `rst_n`         | Input     | 1                    | Active-low reset signal.                                                                                        |
| `write_en`      | Input     | 1                    | Write enable signal.                                                                                            |
| `read_en`       | Input     | 1                    | Read enable signal.                                                                                             |
| `addr`          | Input     | `ADDR_WIDTH`         | Address of the register to read/write, which can take any value from 0 to 2\*\*ADDR_WIDTH - 1.                  |
| `wdata`         | Input     | `DATA_WIDTH`         | Data to be written to the specified register, which can take any value within its width.                        |
| `rdata`         | Output    | `DATA_WIDTH`         | Data read from the specified register, containing values previously written by `wdata` or reset values (zeros). |
| `hmac_valid`    | Output    | 1                    | Flag indicating valid HMAC computation data.                                                                    |
| `hmac_key_error`| Output    | 1                    | Flag indicating that the HMAC key does not follow the correct format.                                           |


---

## Local Parameters

| Name        | Value               | Description                                  |
|-------------|---------------------|----------------------------------------------|
| `NUM_REGS`  | `2**ADDR_WIDTH`     | Number of registers available in the module. |

---

## Functional Description

### Finite State Machine (FSM)

The FSM manages transitions between states based on the input signals and the current state. The logic for determining the next state is implemented combinationally, while the actual state transition occurs sequentially on the rising clock edge.

### States and Transitions

1. **`IDLE`**:
   - Waits for the `write_en` signal.
   - Transitions to `ANALYZE` if `write_en` is asserted, otherwise remains in `IDLE`.

2. **`ANALYZE`**:
   - Checks the Most Significant Bit (MSB) of `wdata`.
   - Transitions to `XOR_DATA` if the MSB of `wdata` is 1, otherwise transitions to `WRITE`.

3. **`XOR_DATA`**:
   - Performs the XOR operation on `wdata`.
   - Always transitions to `WRITE`.

4. **`WRITE`**:
   - Writes the processed data to the appropriate register.
   - Transitions to `IDLE` if `write_en` is asserted again, otherwise transitions to `LOST`.

5. **`LOST`**:
   - Represents a state where no consecutive write operation occurs.
   - Transitions to `CHECK_KEY` if `read_en` is asserted; otherwise remains in `LOST`.

6. **`CHECK_KEY`**:
   - Checks the validity of the HMAC key.
   - Transitions to `TRIG_WAIT` if the key is valid; otherwise transitions back to `WRITE`.

7. **`TRIG_WAIT`**:
   - Waits for the `i_wait_en` signal to be de-asserted, otherwise, remains on the same state.
   - If both `hmac_data` and `hmac_key` are non-zero, transitions to `IDLE`.
   - Otherwise, transitions back to `WRITE`.

### HMAC Key Validation (Combinational Logic)
1. **Pattern Check**:  
   - 2 MSB and 2 LSB of the key are verified against expected values (zeros).
   - If the pattern matches, the key is valid.
2. **Error Flag**:  
   - If the key is valid, no error is flagged.  
   - If the key format is incorrect, an error flag is raised.

### Data Processing
- Data processing applies a transformation to `wdata` in the `XOR_DATA` state. It performs an XOR operation with a pair of `2'b01` for every 2 bits of `wdata`.

### Sequential Write Logic
- Data is written to registers during the `WRITE` state.
- Special handling for HMAC key and data registers at addresses `0` and `1`.
- `hmac_valid` should be asserted only during `WRITE` state.

### Sequential Read Logic
- Data is read from registers if `read_en` is active and FSM is not in the `WRITE` state.
- Special handling for HMAC key and data registers at addresses `0` and `1`.

## Reset Behavior
- On reset (`rst_n` low), `hmac_key` and `hmac_data` are reset to 0, the outputs `r_data` and `hmac_valid` are cleared to zero and the State of FSM returns to IDLE.

## Edge Cases:
- `write_en` and `read_en` should not be asserted at the same cycle, therefore if at cycle 1 write_en = 1, then read_en = 0, and vice-versa.

## Latency

- **Write Operation:**
  - The latency is four clock cycles from the first rising edge of `write_en`.

- **Read Operation:**
  - The latency is one clock cycle as the read operation is not directly tied to the FSM.
  - However, the read operation is only performed when `write_en` is deasserted.

---
```systemverilog
module hmac_reg_interface #( 
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8  
) (
    input  logic                  clk,       
    input  logic                  rst_n,     
    input  logic                  write_en,  
    input  logic                  read_en,   
    input  logic [ADDR_WIDTH-1:0] addr,      
    input  logic [DATA_WIDTH-1:0] wdata,     
    input  logic                  i_wait_en,
    output logic [DATA_WIDTH-1:0] rdata,     
    output logic                  hmac_valid,
    output logic                  hmac_key_error
);

    // Number of registers
    localparam NUM_REGS = 1 << ADDR_WIDTH;
    localparam [DATA_WIDTH-1:0] XOR = {(DATA_WIDTH/2){2'b01}};

    // FSM States
    typedef enum logic [2:0] {
        IDLE     = 3'b000,
        ANALYZE  = 3'b001,
        XOR_DATA = 3'b010,
        WRITE    = 3'b011,
        LOST     = 3'b100,
        CHECK_KEY= 3'b101,
        TRIG_WAIT= 3'b110
    } state_t;

    state_t current_state, next_state;

    // Registers
    logic [DATA_WIDTH-1:0] registers [NUM_REGS-1:0];

    // HMAC data
    logic [DATA_WIDTH-1:0] hmac_key;
    logic [DATA_WIDTH-1:0] hmac_data;

    logic [DATA_WIDTH-1:0] xor_data;

   // Insert the FSM Logic here

   // Insert the XOR logic and Key analysis here

   // Insert the Write Logic Operation here

   // Insert the Read Logic Operation here


endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
