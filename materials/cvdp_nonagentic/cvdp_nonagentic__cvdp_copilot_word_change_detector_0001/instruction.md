Complete the given partial SystemVerilog code for a synchronous Word_Change_Pulse module using a hierarchical design structure with Bit_Change_Detector modules as the basic building blocks.

The Word_Change_Pulse module detects changes in any bit of the input data word and generates pulses for the following:
- A word-level pulse (word_change_pulse) one clock cycle after any change is detected in data_in.
- A pattern match pulse (pattern_match_pulse) when the masked input data matches a latched pattern defined by match_pattern. The pattern can be dynamically latched with latch_pattern.

## Interface

### 1. Module: `Word_Change_Pulse`

**Parameters:**
- `DATA_WIDTH`: Specifies the bit width of the input data word `data_in`. Default is 8. It must be a positive integer greater than or equal to 1.

**Inputs:**
- `clk`: Clock signal for synchronizing operations. The design is synchronized to the positive edge of this clock.
- `reset`:ctive-high asynchronous reset signal to initialize the module.
- `[DATA_WIDTH-1:0]data_in`: Input data word whose changes are to be detected.
- `[DATA_WIDTH-1:0] mask`: Mask signal to enable/disable change detection per bit (1 = detect changes, 0 = ignore changes)
- `[DATA_WIDTH-1:0] match_pattern`: Pattern to compare against the (masked) input data word.
- `enable`: Active-high signal, which enables the module’s operation.
- `latch_pattern`: When high, latches the current match_pattern into an internal register.

**Outputs:**
- `word_change_pulse`: Output signal that pulses high one clock cycle after any bit in data_in changes.
- `pattern_match_pulse`: Pulses high to indicate the masked input data word matches the latched pattern.
- `[DATA_WIDTH-1:0] latched_pattern`: Register that holds the latched pattern for comparison

### 2. Module: `Bit_Change_Detector`

**Inputs:**
- `clk`: Clock signal. The bit storage is synchronized to the positive edge of this clock.
- `reset`:ctive-high asynchronous reset signal to initialize the module.
- `bit_in`: Single-bit input to detect changes.

**Outputs:**
- `change_pulse`: Pulse signal indicating a change in the input bit.

## Design Overview

### 1. **Bit_Change_Detector Module**

The `Bit_Change_Detector` module detects changes in a single bit. It compares the current value with the previous value stored. If a change is detected, it immediately generates a pulse.

### 2. **Word_Change_Pulse Module**

The `Word_Change_Pulse` module monitors each bit of the input data word by using multiple Bit_Change_Detector instances, one for each bit. Each Bit_Change_Detector watches for changes in its respective bit and signals when a change occurs. The module applies a mask to determine which bits should be actively monitored for changes. When any of the masked bits change, the word_change_pulse is triggered to indicate that a change has been detected. Additionally, the module can latch a specific pattern when the latch_pattern signal is high, and it continuously compares the masked input data against this latched pattern. If the masked input matches the latched pattern, a pattern_match_pulse is generated. The entire operation is controlled by an enable signal, allowing the monitoring functionality to be turned on or off as needed. The module also includes a reset mechanism to initialize or clear all internal states and outputs.

## Assumptions
- The `data_in` input is glitch free and synchronous with the `clk` signal.
- Valid binary inputs are provided; no need to handle invalid inputs.

```
module Word_Change_Pulse#(
    parameter DATA_WIDTH = 8 // Default word width
) (
    input  wire                  clk,               // Clock signal for synchronizing operations
    input  wire                  reset,             // Reset signal to initialize the module
    input  wire [DATA_WIDTH-1:0] data_in,           // Input data, width defined by parameter DATA_WIDTH
    input  wire [DATA_WIDTH-1:0] mask,              // Mask signal to enable/disable change detection for each bit
    input  wire [DATA_WIDTH-1:0] match_pattern,     // Pattern to match for generating the pulse
    input  wire                  enable,            // Enable signal to allow module operation
    input  wire                  latch_pattern,     // Signal to latch the match pattern
    output reg                   word_change_pulse, // Output signal indicating a change in any bit of data_in
    output reg                   pattern_match_pulse, // Output signal indicating a match with the pattern
    output reg [DATA_WIDTH-1:0]  latched_pattern    // Latched pattern for comparison
);

    wire [DATA_WIDTH-1:0] change_pulses;

    reg [DATA_WIDTH-1:0] masked_data_in;
    reg [DATA_WIDTH-1:0] masked_change_pulses;
    reg                  match_detected;

    genvar i;

             // Insert code here to instantiate Bit_Change_Detector modules

    endgenerate

       always @(posedge clk or posedge reset) begin
        if (reset) begin
            masked_data_in <= {DATA_WIDTH{1'b0}};
            masked_change_pulses <= {DATA_WIDTH{1'b0}};
            word_change_pulse <= 1'b0;
            match_detected <= 1'b0;
            pattern_match_pulse <= 1'b0;
            latched_pattern <= {DATA_WIDTH{1'b0}};
        end else if (enable) begin
            // Insert code here to latch pattern if latch_pattern is asserted
            // Insert code here to mask data_in, detect changes, and generate word_change_pulse
            // Insert code here to compare masked data_in with latched_pattern & mask for pattern_match_pulse
        end else begin
            // Insert code here to handle the case when 'enable' is low
        end
    end
   
endmodule


// Bit_Change_Detector Module
module Bit_Change_Detector (
   input  wire clk,          // Clock signal
    input  wire reset,       // Reset signal to initialize the module
    input  wire bit_in,      // Single bit input to detect changes
    output reg  change_pulse // Pulse signal indicating a change in the input bit
);


    reg bit_in_d;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
             // Insert code here to initialize bit_in_d and change_pulse
        end else begin
             // Insert code here to update the previous state
        end
    end
  
    always @(*) begin
        // Insert code here to generate change_pulse when a change is detected
    end
endmodule
```



## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
