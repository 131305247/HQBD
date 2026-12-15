Complete the given partial SystemVerilog code for an IR receiver module that decodes a 12-bit IR frame based on the protocol specification provided below. Ensure that the `ir_receiver` module implements the missing logic for decoding the IR signal based on the protocol specification and handles edge cases such as invalid timing and resets appropriately. 

---

### **IR(Infrared) Receiver Protocol Specification:**

#### **IR Receiver Frame Structure:**
| **Phase**        | **Description**                                                                 | **Timing**          |
|------------------|---------------------------------------------------------------------------------|---------------------|
| **Start Bit**    | The IR signal starts with a HIGH pulse of 2.4 ms.                               | 2.4 ms              |
| **Data Bits**    | The IR frame consists of 12 bits. Each bit is decoded as follows:               |                     |
|                  | - **0:** A LOW pulse of 0.6 ms followed by a HIGH pulse of 0.6 ms.              | 0.6 ms + 0.6 ms     |
|                  | - **1:** A LOW pulse of 0.6 ms followed by a HIGH pulse of 1.2 ms.              | 0.6 ms + 1.2 ms     |
| **End of Frame** | The frame ends after receiving the 12th bit.                                    |                     |

#### **Edge Cases:**

1. **Invalid Start Condition**:
   - If the start condition (2.4 ms low pulse) is not met within the expected time, the module should reset and wait for the next valid frame.

2. **Invalid Bit Timing**:
   - If the timing of any bit is invalid (e.g., the low pulse is not 0.6 ms or the high pulse is not 0.6 ms or 1.2 ms), the module should reset and wait for the next valid frame.

#### **Output Latency:**
- The output latency is **1 clock cycle** after the 12-bit decoding process is completed. Once the decoding process finishes, the decoded frame (`ir_frame_out`) and the validity signal (`ir_frame_valid`) will be HIGH for one clock cycle.
---

### **Example Operations:**

#### **Example 1: Valid Frame Decoding**
- **Input:** A valid IR signal with a 2.4 ms start bit followed by 12 data bits(LSB First after the start bit and MSB Last).
- **Expected Output:** The module successfully decodes the 12-bit frame, and `ir_frame_valid` is set to `1`.
```wavedrom
{
  "signal": [
    { "name": "reset_in", "wave": "1.0..................................", "node": "RESET" },
    { "name": "clk_in", "wave": "p....................................", "period": 0.1 },
    { "name": "ir_signal_in", "wave": "0.1...01010101.01.01010101.01.0101.0.", "node": "START" },
  
   { 
      "name": "ir_frame_out[11:0]", 
      "wave": ".x3................................4.", 
      "data": ["0x000", "0xB18", "0x123", "0x456"] 
    },
    { 
      "name": "ir_frame_valid", 
      "wave": "0..................................10", 
      "node": "VALID" 
    }
  ],
  "config": {
    "hscale": 1
  },
  "head": {
    "text": "IR Frame Structure: Start Bit, 12 Data Bits(000110001101), clk_in Frequency at 1.67KHz (0.6ms)"
  }
}
```

#### **Example 2: Invalid Frame Decoding**
- **Input:** An invalid IR signal with incorrect timing for the start bit or data bits.
- **Expected Output:** The module waits for the next valid frame, and `ir_frame_valid` is set to `0`.

---

### **Partial RTL Code:**
```systemverilog
module ir_receiver (
    input  logic        reset_in,       // Active HIGH reset
    input  logic        clk_in,         // System clock (100 KHz, 10us)
    input  logic        ir_signal_in,   // Input signal (IR)
    output logic [11:0] ir_frame_out,   // Decoded 12-bit frame
    output logic        ir_frame_valid  // Indicates validity of the decoded frame
);

    typedef enum logic [1:0] {idle, start, decoding, finish} ir_state;
    ir_state present_state, next_state;

    logic started; 
    logic decoded; 
    logic failed; 
    logic success;

    int cycle_counter; 
    int bit_counter;          

    logic [11:0] ir_frame_reg; 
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
            // Insert code here to decode the IR signal into 12-bit IR frame

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
