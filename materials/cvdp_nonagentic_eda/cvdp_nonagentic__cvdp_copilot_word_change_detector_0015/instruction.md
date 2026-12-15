Can you generate SystemVerilog assertions to validate the behavior and specifications of the `Word_Change_Pulse` module based on the design specifications provided? Below are the module details and design requirements for assertion development.

## Interface

**Parameters:**
- `DATA_WIDTH`: Specifies the bit width of the input data word `data_in`. Default is 8. It must be a positive integer greater than or equal to 1.

**Inputs:**
- `clk`: Clock signal for synchronizing operations. The design is synchronized to the positive edge of this clock.
- `reset`:Active-high asynchronous reset signal to initialize the module.
- `data_in [DATA_WIDTH-1:0]`: Input data word whose changes are to be detected.
- `mask [DATA_WIDTH-1:0]`: Mask signal to enable/disable change detection per bit (1 = detect changes, 0 = ignore changes)
- `match_pattern [DATA_WIDTH-1:0]`: Pattern to compare against the (masked) input data word.
- `enable (1-bit)`: Active-high signal, which enables the module’s operation.
- `latch_pattern (1-bit) `: When high, latches the current match_pattern into an internal register.

**Outputs:**
- `word_change_pulse (1-bit)`: Output signal that pulses high one clock cycle after any bit in data_in changes.
- `pattern_match_pulse (1-bit)`: Pulses high to indicate the masked input data word matches the latched pattern.
- `latched_pattern [DATA_WIDTH-1:0]`: Register that holds the latched pattern for comparison

# Design Specifications

The `Word_Change_Pulse` module monitors each bit of the input data word by using multiple Bit_Change_Detector instances, one for each bit. Each Bit_Change_Detector watches for changes in its respective bit and signals when a change occurs. The module applies a mask to determine which bits should be actively monitored for changes. When any of the masked bits change, the word_change_pulse is triggered to indicate that a change has been detected. Additionally, the module can latch a specific pattern when the latch_pattern signal is high, and it continuously compares the masked input data against this latched pattern. If the masked input matches the latched pattern, a pattern_match_pulse is generated. The entire operation is controlled by an enable signal, allowing the monitoring functionality to be turned on or off as needed. The module also includes a reset mechanism to initialize or clear all internal states and outputs.

# Assertion Requirements

Develop a set of SystemVerilog assertions to validate the following behaviors:

## 1. Word Change Pulse Assertion
- Ensures that `word_change_pulse` is triggered whenever there is a change in the `data_in` signal while the module is active.
- The change detection is applied only to the bits that are enabled by the mask.
- When a valid bit transition occurs, the assertion checks whether the `word_change_pulse` is generated within one clock cycle.

## 2. Pattern Match Assertion
- `pattern_match_pulse` is correctly generated when the `data_in` signal matches the latched pattern, considering only the bits enabled by the mask.
- The assertion ensures that when the masked `data_in` equals the masked `latched_pattern`, the `pattern_match_pulse` is asserted within one clock cycle.

## 3. No Pulse When Disabled
- Ensures that no pulses are generated when the module is disabled.
- It checks that both `word_change_pulse` and `pattern_match_pulse` remain de-asserted when the module is not active.

Can you add SystemVerilog assertions to this RTL design to validate all specified behaviors? Please ensure assertions provide clear error messages for simulation failures and follow industry best practices for concise and effective verification.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
