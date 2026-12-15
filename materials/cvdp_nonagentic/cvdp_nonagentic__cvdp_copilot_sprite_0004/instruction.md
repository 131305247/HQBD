Complete the given partial SystemVerilog code for a finite state machine (FSM) that controls sprite memory operations, referred to as the `sprite_controller_fsm` module. The FSM coordinates the writing and reading of sprite pixel data to and from memory. Below are the specifications and instructions to complete the module with additional details about signal generation, state transitions, counter sizes, and initial/reset values.

## Parameters

| **Parameter**         | **Description**                               | **Default Value** | **Constraint**                                                               |
|-----------------------|-----------------------------------------------|-------------------|------------------------------------------------------------------------------|
| `MEM_ADDR_WIDTH`      | Bit-width for memory addresses                | 16                | $(MEM\\_ADDR\\_WIDTH \geq \lceil \log_2(N\\_ROM) \rceil )$                   |
| `PIXEL_WIDTH`         | Bit-width for pixel color data                | 24                | Fixed at 24.                                                                 |
| `SPRITE_WIDTH`        | Horizontal size of the sprite (in pixels)     | 16                | Must divide `N_ROM` evenly, and must be less than or equal to `sqrt(N_ROM)`. |
| `SPRITE_HEIGHT`       | Vertical size of the sprite (in pixels)       | 16                | Calculated as `N_ROM / SPRITE_WIDTH`.                                        |
| `WAIT_WIDTH`          | Bit-width for the wait cycle counter          | 4                 | None.                                                                        |
| `N_ROM`               | Number of memory addresses available          | 256               | Must be one of: `256`, `512`, `1024`.                                        |
| `X_WIDTH`             | Bit-width for horizontal sprite coordinates   | 4                 | Calculated as `log2(SPRITE_WIDTH)`.                                          |
| `Y_WIDTH`             | Bit-width for vertical sprite coordinates     | 4                 | Calculated as `log2(SPRITE_HEIGHT)`.                                         |

## Ports

| **Port**              | **Direction** | **Size**                | **Description**                                         | **Constraint**                     |
|-----------------------|---------------|-------------------------|---------------------------------------------------------|------------------------------------|
| `clk`                 | Input         | 1 bit                   | Clock signal, active on the rising edge                 | None                               |
| `rst_n`               | Input         | 1 bit                   | Active-low reset, triggered on the falling edge         | None                               |
| `i_wait`              | Input         | `WAIT_WIDTH` bits       | Wait time in cycles                                     | Must not exceed `2^WAIT_WIDTH - 1` |
| `rw`                  | Output        | 1 bit                   | Read/write control signal (`1` for write, `0` for read) | None                               |
| `write_addr`          | Output        | `MEM_ADDR_WIDTH` bits   | Address for writing data into memory                    | Must be within `N_ROM`             |
| `write_data`          | Output        | `PIXEL_WIDTH` bits      | Pixel data to write into memory                         | None                               |
| `x_pos`               | Output        | `X_WIDTH` bits          | X-coordinate of the current pixel being processed       | None                               |
| `y_pos`               | Output        | `Y_WIDTH` bits          | Y-coordinate of the current pixel being processed       | None                               |
| `pixel_out`           | Input         | `PIXEL_WIDTH` bits      | Pixel data read from memory                             | None                               |
| `done`                | Output        | 1 bit                   | Signal indicating the FSM has completed its task        | None                               |

## FSM States and Transitions

The `sprite_controller_fsm` operates as a finite state machine with the following states:

### 1. **IDLE**
   - **Actions**:
     - Resets all counters:
       - `addr_counter`: `MEM_ADDR_WIDTH` bits, reset to `0`.
       - `data_counter`: `PIXEL_WIDTH` bits, reset to `0`.
       - `wait_counter`: `WAIT_WIDTH` bits, reset to `0`.
     - Sets `rw` to `0` (read mode).
     - `done` goes to `0`.
   - **Transition**:
     - Moves to `INIT_WRITE` on the next clock cycle after reset is deasserted.

### 2. **INIT_WRITE**
   - **Actions**:
     - Prepares for write operations by initializing:
       - `addr_counter` to `0`.
       - `write_data` to `24'hFF0000`.
       - Sets `rw` to `1` (write mode).
   - **Transition**:
     - Moves to the **WRITE** state.

### 3. **WRITE**
   - **Actions**:
     - Writes pixel data into memory sequentially:
       - Updates `write_addr` with the current value of `addr_counter`.
       - Sets `write_data` to the value of `data_counter`.
       - Increments:
         - `addr_counter` by `1` until all sprite data is written.
         - `data_counter` by `1` in sync with `addr_counter`.
     - Signal Generation:
       - `write_addr = addr_counter`.
       - `write_data = data_counter`.
       - `rw = 1` (write mode).
   - **Transition**:
     - Moves to the **INIT_READ** state when `addr_counter` equals `N_ROM - 1`.

### 4. **INIT_READ**
   - **Actions**:
     - Prepares for read operations:
       - Resets `addr_counter` to `0`.
       - Sets `rw` to `0` (read mode).
   - **Transition**:
     - Moves to the **READ** state.

### 5. **READ**
   - **Actions**:
     - Reads data from memory (`pixel_out`) using `addr_counter`.
     - The horizontal (`x_pos`) and vertical (`y_pos`) positions within the sprite are calculated using **bit slicing** from the `addr_counter`.
     - **`x_pos` Calculation**:
        - `x_pos` represents the horizontal position within the sprite.
        - It is derived from the lower `X_WIDTH` bits of `addr_counter`. These bits correspond to the range of positions within the width of the sprite.
        - This ensures that `x_pos` can range from `0` to `SPRITE_WIDTH - 1`.
     - **`y_pos` Calculation**:
        - `y_pos` represents the vertical position within the sprite.
        - It is derived from the next `Y_WIDTH` bits of `addr_counter`, starting immediately after the bits used for `x_pos`.
       - This ensures that `y_pos` can range from `0` to `SPRITE_HEIGHT - 1`.

- The `addr_counter` is incremented after each calculation to prepare for the next position in the sprite.
     - Increments `addr_counter` until all sprite data is read.
   - **Signal Generation**:
     - `rw = 0` (read mode).
     - `write_addr = addr_counter` (reused for read operations).
     - `x_pos` and `y_pos` are wrapped as described above.
   - **Transition**:
     - Moves to the **WAIT** state when `addr_counter` equals `N_ROM - 1`.

### 6. **WAIT**
   - **Actions**:
     - Waits for a specified number of cycles (`i_wait`):
       - Increments `wait_counter` on each clock cycle.
   - **Signal Generation**:
     - `wait_counter` increments from `0` until it reaches `i_wait`.
   - **Transition**:
     - Moves to the **DONE** state after `wait_counter` be equal `i_wait`.

### 7. **DONE**
   - **Actions**:
     - `done` goes to `1` for one clock cycle.
   - **Transition**:
     - Returns to the **IDLE** state on the next clock cycle.

---

## Signal Generation Details

| **Signal**        | **Source/Formula**                                   |
|-------------------|------------------------------------------------------|
| `rw`              | `1` in `WRITE`, `0` in all other states.             |
| `write_addr`      | `addr_counter`.                                      |
| `write_data`      | `data_counter` (or `24'hFF0000` in `INIT_WRITE`).    |
| `x_pos`           | `addr_counter % SPRITE_WIDTH`. Masked to width.      |
| `y_pos`           | `addr_counter / SPRITE_WIDTH`. Masked to width.      |

The partial RTL is as follow:

```verilog
module sprite_controller_fsm#(
   parameter MEM_ADDR_WIDTH = 16,
   parameter PIXEL_WIDTH = 24,
   parameter SPRITE_WIDTH = 16,
   parameter SPRITE_HEIGHT = 16,
   parameter WAIT_WIDTH    = 4,
   parameter N_ROM         = 256
)(
   input  logic clk,
   input  logic rst_n,
   input  logic [WAIT_WIDTH-1:0] i_wait,
   output logic rw,                             
   output logic [MEM_ADDR_WIDTH-1:0] write_addr,
   output logic [PIXEL_WIDTH-1:0] write_data,   
   output logic [SPRITE_WIDTH-1:0] x_pos,       
   output logic [SPRITE_HEIGHT-1:0] y_pos,      
   input  logic [PIXEL_WIDTH-1:0] pixel_out,    
   output logic done                            
);

 typedef enum logic [2:0] {
       IDLE,
       INIT_WRITE,
       WRITE,
       INIT_READ,
       READ,
       WAIT,
       DONE
   } state_t;

   state_t current_state, next_state;

   logic [MEM_ADDR_WIDTH-1:0] addr_counter; 
   logic [PIXEL_WIDTH-1:0] data_counter;    
   logic [WAIT_WIDTH-1:0] wait_counter;     

  // Insert the FSM code here

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
