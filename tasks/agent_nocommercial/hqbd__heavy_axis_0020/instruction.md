The `axis_mux` module located at `/code/src/axis_mux.v` is designed to implement a selectable AXI4-Stream multiplexer. It receives multiple AXI stream inputs in parallel and forwards a single, complete frame from the chosen input to the output, adhering to AXI stream protocol handshakes and frame boundaries. The selection mechanism should only switch between inputs at the start of a new frame, and the output must faithfully represent the selected input’s packet contents.

However, during functional verification, the module consistently exhibits **severe stream corruption**, data mismatches, and protocol violations. The output stream does not reflect the payloads of the selected input ports, and frame control signals are mishandled or ignored entirely. This behavior persists across a wide range of valid input scenarios.

* * *

### Test Case Summary

**Test: Valid AXI Stream Frame on Port 0**

| field           | Expected | Actual             |
|-----------------|----------|--------------------|
| `tdata`         | 0xAB     | 0xFF               |
| `tvalid`        | 1        | 1(But always High) |
| `tready`        | 1        | 1                  |
| `tlast`         | 1        | 0                  |
| `tuser`         | 1        | 0                  |
| `select`        | 0        | 0                  |
| `frame content` | [0xAB]   | [0xFF, 0xFF]       |

Additional Observations:

*   Output data is not sourced from the selected input, but appears to be a constant or corrupted value.
    
*   The interface emits multiple output words even when the input contains only a single beat.
    
*   Frame completion signals such as `tlast` and sideband signals like `tuser` are not properly propagated.
    
*   The module continues emitting invalid output even after input data has completed.
    

* * *

 **Task**  
Locate the RTL at `/code/src/axis_mux.v`

Apply the following corrective actions:

*  Remove all logic that unintentionally alters output signals through inversion or masking prior to final assignment.
    
*  Replace unsafe or logically incorrect datapath operations used during output selection and temporary storage transfers.
   
*  Ensure intermediate storage registers properly capture and hold data across handshake boundaries, particularly when the output is stalled.
    
*  Correct reset handling to cleanly initialize internal state and ensure no output is driven until a valid input frame is selected and started.
    
*  Reestablish strict frame-level locking to ensure the input selection remains fixed for the entire duration of a frame.
    
*  Ensure readiness signaling is only asserted for the currently selected input and only during active frame reception.
    

* * *
All test cases must pass, including proper forwarding of single and multiple beat frames, accurate output of `tdata`, `tlast`, and `tuser`, and stable behavior during backpressure and mid-frame select changes.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
