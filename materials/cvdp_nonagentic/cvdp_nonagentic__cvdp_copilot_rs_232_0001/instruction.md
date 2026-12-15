Complete the given partial SystemVerilog RTL code for the **RS232 Transmitter Module**. The module implements a RS232 Transmitter designed to handle serial data transmission with configurable parameters for clock frequency and baud rate. The module ensures reliable communication by generating a serial data stream with start, data, and stop bits. It also includes an internal state machine to manage the transmission process and a baud rate generator for precise timing control.

The module operates with the following configurable parameters:
- **CLOCK_FREQ**: The system clock frequency (default: 100MHz).
- **BAUD_RATE**: The baud rate for transmission (default: 115200).
- **BAUD_ACC_WIDTH**: The width of the baud rate accumulator (default: 16 bits).
- **REG_INPUT**: Determines if the input data is registered (default: 1).

### Module Interfaces
#### Inputs:
1. **clock**: The main clock signal for the module.
2. **reset_neg**: Active-low reset signal to initialize or reset the transmitter.
3. **tx_datain_ready**: Indicates that new data is ready for transmission.
4. **Present_Processing_Completed**: Signals that the current processing is complete, resetting internal state and registers.
5. **tx_datain**: 8-bit input data to be transmitted.

#### Outputs:
1. **tx_transmitter**: The UART serial data output line. It assembles the start bit, 8 data bits, and stop bit into a serial stream.
2. **tx_transmitter_valid**: An active-high signal that indicates the transmitter is busy (i.e., data is being transmitted).

### Internal Operation
- **State Machine**: The module implements a state machine with 4-bit states to manage different stages of transmission:
  - **Idle State**: Awaits `tx_datain_ready` to begin transmission.
  - **Start State**: Sends the start bit (low level).
  - **Data States (Bit 0–7)**: Sequentially transmits the 8 data bits, one per state.
  - **Stop State**: Sends the stop bit (high level), signaling the end of transmission.

- **Baud Rate Generator**: A submodule calculates the timing for each bit using the `CLOCK_FREQ` and `BAUD_RATE` parameters. It produces a `baud_pulse` signal to synchronize the transmission process.

### Special Features
1. **Pause and Resume**: The module can pause transmission if `Present_Processing_Completed` is asserted and resumes without restarting the entire sequence.
2. **Glitch-Free Output**: Ensures stable and reliable signal transitions for the UART output.

```verilog
module copilot_rs_232 (
    clock,
    reset_neg,
    tx_datain_ready,
    Present_Processing_Completed,
    tx_datain,
    tx_transmitter,
    tx_transmitter_valid
);
    // Parameters
    parameter HIGH = 1'b1;
    parameter LOW = 1'b0;
    parameter CLOCK_FREQ = 100000000; // 100MHz
    parameter BAUD_RATE = 115200;     // Default baud rate
    parameter REG_INPUT = 1;
    parameter BAUD_ACC_WIDTH = 16;

    // Inputs
    input reset_neg;
    input clock;
    input tx_datain_ready;
    input Present_Processing_Completed;
    input [7:0] tx_datain;

    // Outputs
    output tx_transmitter;
    output tx_transmitter_valid;

    // Internal signals
    reg tx_transmitter;
    wire baud_pulse;

    // Instantiate the Baud Rate Generator
    baud_rate_generator #(
        .BAUD_ACC_WIDTH(BAUD_ACC_WIDTH),
        .CLOCK_FREQ(CLOCK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_gen (
        .clock(clock),
        .reset_neg(reset_neg),
        .enable(tx_transmitter_valid),
        .baud_pulse(baud_pulse)
    );

    // Insert code here for Transmitter State Machine
    

    // Insert code here for the Output Multiplexer
  

    // Assemble Start, Data, and Stop Bits
    always @ (posedge clock or negedge reset_neg) begin
        if (reset_neg == LOW) begin
            tx_transmitter <= HIGH;
        end else if (Present_Processing_Completed == HIGH) begin
            tx_transmitter <= HIGH;
        end else begin
            tx_transmitter <= (State < 4) | (State[3] & MuxBit); // Glitch-free output
        end
    end

endmodule

// Baud Rate Generator Module
module baud_rate_generator #(
    parameter CLOCK_FREQ = 100000000, // 100MHz
    parameter BAUD_RATE = 115200, // Default baud rate
    parameter BAUD_ACC_WIDTH = 16
)
 (
    input clock,
    input reset_neg,
    input enable,
    output reg baud_pulse
);


    // Internal signals
    wire [BAUD_ACC_WIDTH:0] baud_inc;
    reg [BAUD_ACC_WIDTH:0] baud_acc;

    // Calculate the baud increment value
    assign baud_inc = ((BAUD_RATE << (BAUD_ACC_WIDTH - 4)) + (CLOCK_FREQ >> 5)) / (CLOCK_FREQ >> 4);

 // Insert code here for the baud rate generator 

endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
