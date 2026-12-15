 Create SystemVerilog Assertions to verify the **functional correctness** of the `ir_receiver` module. The properties should ensure that:  

1. **Start Condition Timing**:  The `started` signal is asserted within **25 clock cycles** after `ir_signal_in` goes HIGH and `started` is LOW.  

2. **Decoding Starts Only if Started**:  The module transitions to the `decoding` state only if the `started` signal was previously asserted.  

3. **Frame Has Minimum Bits**:  The module transitions to the `finish` state only after capturing at least **12 bits** in the `decoding` state.  

4. **Output Valid in Finish State**:  The `ir_output_valid` signal is only asserted in the `finish` state.  

5. **Output Valid Not in Frame Space**:  The `ir_output_valid` signal is never asserted in the `frame_space` state.  

6. **Valid Device Address**:  The `ir_device_address_out` signal always has a valid value when `ir_output_valid` is asserted.  

Each assertion must provide a **detailed failure message**, including the current state, input signals, and relevant outputs for debugging purposes.  

---

### RTL Specification  

The `ir_receiver` module decodes an IR signal into a function code and device address. It operates based on a state machine and validates the input signal to ensure correct decoding.  

#### Module Name: `ir_receiver`


#### **Sony IR Frame Structure**  
| **Phase**         | **Description**                                                              | **Timing**          |
|-------------------|------------------------------------------------------------------------------|---------------------|
| **Start Bit**     | The frame begins with a **2.4 ms HIGH pulse**                                | 2.4 ms              |
| **Data Bits**     | The frame consists of **12 bits**. Each bit is encoded as follows:           |                     |
|                   | - **0:** A LOW pulse of **0.6 ms** followed by a HIGH pulse of **0.6 ms**.   | 0.6 ms + 0.6 ms     |
|                   | - **1:** A LOW pulse of **0.6 ms** followed by a HIGH pulse of **1.2 ms**.   | 0.6 ms + 1.2 ms     |
| **Frame Space**   | The frame ends after completing **45 ms** before the next frame starts.      | 45-2.4-(12 bit) ms  |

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

#### **Decoding Logic**
The module must:
   - Decode a 12-bit frame extracted from `FINISH` state
   - Extract:
     - **Function Code**: The lower 7 bits of the frame (`ir_function_code_out`).
     - **Device Address**: The upper 5 bits of the frame (`ir_device_address_out`).
   - Output a **valid signal** (`ir_output_valid`) indicating successful decoding.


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

#### IO Ports  

| Port Name                   | Direction| Size       | Description                                        |
|-----------------------------|----------|------------|----------------------------------------------------|
| `reset_in`                  | Input    | 1 bit      | Asynchronous Active-high reset                     |
| `clk_in`                    | Input    | 1 bit      | Positive Edge System clock (10 KHz, 100us)         |
| `ir_signal_in`              | Input    | 1 bit      | Input signal (IR)                                  |
| `ir_function_code_out[6:0]` | Output   | 7 bits     | Decoded output for different functions             |
| `ir_device_address_out[4:0]`| Output   | 5 bits     | Decoded device address                             |
| `ir_output_valid`           | Output   | 1 bit      | Indicates validity of the decoded frame            |


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
