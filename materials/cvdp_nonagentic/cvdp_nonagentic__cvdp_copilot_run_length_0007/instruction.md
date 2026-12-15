The current  run_length module serves as the foundation for single-stream run-length encoding. It encapsulates the logic for tracking the length of consecutive identical values in a single binary data stream. This module is parametrized to allow flexibility in defining the maximum run length (DATA_WIDTH).

# Modification Requirements
Modify the RTL design to ensure proper parameterized handling of run-length encoding across multiple data streams. Each input stream's run length is tracked independently based on the stream_enable signal. The module outputs the run lengths, the corresponding data values, and validity flags when a valid run length is available. The updated module must meet the following requirements:

## Module Name
The module must be named **parallel_run_length**.

## Parameters
- **DATA_WIDTH**:Defines the maximum run length for each stream. It must be a positive integer greater than or equal to 1, with a default value of 8
 
- **NUM_STREAMS**: Specifies the number of parallel input streams, with a default value of 4.

## Inputs
- **clk**: Clock signal (rising edge-triggered).
- **reset_n**: Active-low asynchronous reset signal. The module initializes all outputs and internal registers to default states when asserted.
- **data_in [NUM_STREAMS-1:0]**: Parallel input data streams.
- **stream_enable [NUM_STREAMS-1:0]**: Enables run-length tracking for individual streams.

## Outputs
- **data_out [NUM_STREAMS-1:0]**: Outputs the last value of each data stream when a valid run length is computed.
- **run_value [(NUM_STREAMS * ($clog2(DATA_WIDTH)+1)) - 1:0]**: Outputs the run length for each stream.
- **valid [NUM_STREAMS-1:0]**: Indicates when a new run length is available for each stream.

## Run-Length Calculation

- Each stream’s run length is tracked independently.
- If the current input value for a stream matches its previous value, the run-length counter increments.
- If the input value changes, the current run length is output, and the counter resets to 1 for the new value.

## Maximum Run Length Handling

- The run-length counter for each stream increments until it either encounters a new data value or reaches `DATA_WIDTH`.
- When a run length reaches `DATA_WIDTH`, that run length must be immediately output, and the run counter must reset to 1 if the same data value continues, effectively starting a new run.

## Validity and Output Generation

- The valid output for a stream is asserted whenever a run length is available, either due to reaching `DATA_WIDTH` or due to encountering a new data value.
- When `valid[i]` is asserted, `data_out[i]` must hold the corresponding data value for the run that just ended, and `run_value` must reflect the length of that run.
- On cycles where no run terminates, `valid[i]` remains low for that stream.

## Stream Enable Behavior

- When `stream_enable[i]` is deasserted, the run-length logic and outputs for that stream must reset or remain at default values. No valid run lengths should be reported for a disabled stream.
- When `stream_enable[i]` is reasserted, that stream’s run-length logic should resume as if starting fresh.

## Timing Requirements

1. Operations are synchronous with the clock signal.
2. Reset behavior is asynchronous.

## Constraints and Edge Cases

1. **Input Constraints**:
    - Valid input data streams consist of binary values (`0` or `1`).

2. **Boundary Conditions**:
    - When the run length exceeds `DATA_WIDTH`, the counter saturates at `DATA_WIDTH`, and the corresponding run length is output.
    - On reset, the module clears all counters, outputs, and flags.

3. **Invalid Runs**:
    - If the input data is not stable for a full clock cycle, behavior is undefined.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
