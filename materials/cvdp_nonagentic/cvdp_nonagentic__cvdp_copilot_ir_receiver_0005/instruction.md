Complete the given partial SystemVerilog code for an IR receiver module that decodes a 12-bit IR frame transmitted by a Sony remote control. The module must decode the frame, extract the function code and device address, and output their corresponding values and a valid signal. The design must adhere to the Sony IR protocol, handle invalid or incomplete frames, and manage the frame space between consecutive transmissions.

---

### **Sony IR Protocol Specification**


#### **Sony IR Frame Structure**  
| **Phase**         | **Description**                                                              | **Timing**          |
|-------------------|------------------------------------------------------------------------------|---------------------|
| **Start Bit**     | The frame begins with a **2.4 ms HIGH pulse**                                | 2.4 ms              |
| **Data Bits**     | The frame consists of **12 bits**. Each bit is encoded as follows:           |                     |
|                   | - **0:** A LOW pulse of **0.6 ms** followed by a HIGH pulse of **0.6 ms**.   | 0.6 ms + 0.6 ms     |
|                   | - **1:** A LOW pulse of **0.6 ms** followed by a HIGH pulse of **1.2 ms**.   | 0.6 ms + 1.2 ms     |
| **Frame Space**   | The frame ends with a **45 ms space** before the next frame starts.          | 45 ms               |

#### **States in the State Machine**

1. **IDLE**:
   - Waits for the start bit. If the start condition is detected, it transitions to the `START` state.

2. **START**:
   - Validates the **2.4 ms HIGH pulse** to confirm the start bit.
   - On successful detection, transition to the `DECODING` state; otherwise, transition back to `IDLE` on failure.

3. **DECODING**:
   - Decodes the 12-bit data by detecting each bit’s HIGH and LOW timing.
   - Distinguishes between `0` and `1` based on pulse widths. When all 12 bits are decoded, transitions to the `FINISH` state.

4. **FINISH**:
   - Extract the 12-bit IR Frame from the received IR signal.
   - Asserts the valid signal and outputs the decoded data. Then transitions to the `FRAME_SPACE` state.

5. **FRAME_SPACE**:
   - Monitors the 45 ms frame space. If the space duration completes, transition back to `IDLE`.
---
#### **Decoding Logic**
The module must:
   - Decode a 12-bit frame extracted from `FINISH` state
   - Extract:
     - **Function Code**: The lower 7 bits of the frame (`ir_function_code_out`).
     - **Device Address**: The upper 5 bits of the frame (`ir_device_address_out`).
   - Output a **valid signal** (`ir_output_valid`) indicating successful decoding.
---

#### **Function decoding Table Commands **
Command is the LSB 7-bit Information received in 12-bit frame.
| **Command (decimal)** | **Function**    | **ir_function_code_out** |
|-----------------------|-----------------|--------------------------|
| `0`                   | digit 1         | `7'b000_0001`            |
| `1`                   | digit 2         | `7'b000_0010`            |
| `2`                   | digit 3         | `7'b000_0011`            |
| `3`                   | digit 4         | `7'b000_0100`            |
| `4`                   | digit 5         | `7'b000_0101`            |
| `5`                   | digit 6         | `7'b000_0110`            |
| `6`                   | digit 7         | `7'b000_0111`            |
| `7`                   | digit 8         | `7'b000_1000`            |
| `8`                   | digit 9         | `7'b000_1001`            |
| `9`                   | digit 0         | `7'b000_0000`            |
| `16`                  | channel +       | `7'b001_1111`            |
| `17`                  | channel -       | `7'b010_1111`            |
| `18`                  | volume +        | `7'b011_1111`            |
| `19`                  | volume -        | `7'b100_1111`            |
| `20`                  | mute            | `7'b101_1111`            |
| `21`                  | power           | `7'b110_1111`            |
| `22`                  | pause           | `7'b111_1111`            |

---

#### **Address Decoding Table**
Address is the MSB 5-bit Information received in 12-bit frame.
| **Address** | **Device**      | **ir_device_address_out** |
|-------------|-----------------|---------------------------|
| `0`         | TV              | `5'b00001`                |
| `1`         | HDMI1           | `5'b00010`                |
| `2`         | USB             | `5'b00100`                |
| `3`         | HDMI2           | `5'b01000`                |
| `4`         | VCR             | `5'b10000`                |

---

#### **Output Latency:**
- The output latency is **3 clock cycles** after the 12-bit decoding process is completed. Once the decoding process finishes, the decoded outputs (`ir_function_code_out`, `ir_device_address_out`) and the validity signal (`ir_output_valid`) will be HIGH for one clock cycle.

---
#### **Example Operations**

#### **Example 1: Valid Frame Decoding**  
- **Input**: 
  - A valid IR signal with a **2.4 ms start bit**, followed by 12 valid data bits (`12'b001000010110`). 
- **Expected Output**: 
  - `ir_function_code_out = 7'b1111111`, `ir_device_address_out = 5'b10000`, `ir_output_valid = 1`.

#### **Example 2: Valid Frame Decoding**  
- **Input**: 
  - A valid IR signal with a **2.4 ms start bit**, followed by 12 valid data bits (`12'b000000010000`). 
- **Expected Output**: 
  - `ir_function_code_out = 7'b0011111`, `ir_device_address_out = 5'b00001`, `ir_output_valid = 1`.

---

### **Partial RTL Code**

```systemverilog
module ir_receiver (
    input  logic        reset_in,               // Active HIGH reset
    input  logic        clk_in,                 // System clock (10 KHz, 100us)
    input  logic        ir_signal_in,           // Input signal (IR)
    output logic [6:0]  ir_function_code_out,   // Decoded output for different functions
    output logic [4:0]  ir_device_address_out,  // "00001": TV, "00010":HDMI1, "00100":USB, "01000":HDMI2, "10000": VCR
    output logic        ir_output_valid         // Indicates validity of the decoded frame
);

    typedef enum logic [2:0] {idle, start, decoding, finish, frame_space} ir_state;
    ir_state present_state, next_state;

    logic started;
    logic decoded;
    logic failed;
    logic success;
    logic frame_full;
    logic ir_frame_valid;

    int cycle_counter;
    int frame_space_counter;
    int bit_counter;

    logic [11:0] ir_frame_reg;
    logic [11:0] ir_frame_out;
    logic stored;

    always_ff @(posedge clk_in or posedge reset_in) begin
        if (reset_in)
            present_state <= idle;
        else
            present_state <= next_state;
    end

    always_comb begin
        case (present_state)
            idle: begin
                if (ir_signal_in == 1 && started == 0)
                    next_state = start;
                else
                    next_state = idle;
            end
            start: begin
                if (ir_signal_in == 0 && started == 1)
                    next_state = decoding;
                else if (failed == 1)
                    next_state = idle;
                else
                    next_state = start;
            end
            decoding: begin
                if (decoded == 1)
                    next_state = finish;
                else if (failed == 1)
                    next_state = idle;
                else
                    next_state = decoding;
            end
            finish: begin
                if (success == 1)
                    next_state = frame_space;
                else
                    next_state = finish;
            end

            // Insert code for decoding and frame space logic here
        
    

endmodule
```

---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
