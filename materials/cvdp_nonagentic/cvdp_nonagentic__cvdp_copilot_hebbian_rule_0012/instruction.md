Modify the RTL module `hebb_gates` to enhance its functionality by integrating a Testing FSM alongside the existing Training FSM. This allows for a complete pipeline that trains the weights and bias using Hebbian learning and validates the trained model using predefined test vectors.

## Design Specification
The modified `hebb_gates` module introduces the following enhancements:

## 1. Testing FSM
 - Introduces a new FSM to test the trained weights and bias against predefined test vectors.
 - Ensures outputs are validated against expected results and tracks the performance metrics.
## 2. Testing Vector Integration
 - Includes predefined vectors for inputs and expected outputs stored as arrays (`test_inputs_x1`, `test_inputs_x2`, `test_expected_outputs`). Each array has a depth of 16, with each location storing a 4-bit value.
 - Provides support for gate-specific testing scenarios (`gate_select`).
## 3. Microcode Sequencer
 - Implements a microcode-based control mechanism for the Testing FSM:
      - Microcode ROM: Contains instructions for FSM transitions and control logic.
      - Instruction Decoding: Decodes control signals and transitions based on the current state.
## Additions and Enhancements
## Training FSM Enhancements
- State Transition Logic: Extended state logic to prepare for testing upon completion of training (`S10` state transitions to testing FSM). The training FSM implements a hardcoded control unit
## Control Signals:
 - `clr_en`(1-bit), `cap_en`(1-bit), `delta_en`(1-bit), and `sum_en`(1-bit) manage data flow and computation during training.
 - `done`(1-bit) indicates the completion of training. Flag for the Testing FSM to start.
## Testing FSM
### Abstract Testing Algorithm :
- Initialize all status variables (`test_done`, `test_result`, `test_output`) to zero.
- Set `test_index` to a predefined starting point based on the value of `gate_select` ( 0, 4, 8, or 12).
- Use the current `test_index` to fetch inputs (`test_x1`, `test_x2`) and the `expected_output`from their respective arrays.
- Compute `test_calc` using the formula (`w1` * `test_x1`) + (`w2` * `test_x2`) + `bias`.
- Set `test_output` to 1 if `test_calc` > 0; otherwise, set it to -1.
- Compare `test_output` with `expected_output`:
     - If they match, increment `test_result`
- Mark `test_done` if the `test_index` reaches its terminal value associated with a gate.

## State Management:
- States for initialization, fetching test vectors, calculating test outputs, and verifying results. The Testing FSM implements a microcode control unit.
## Status Signals:
 - `test_done`(1-bit): An ACTIVE HIGH Indicates the end of the testing phase. Initialized to 4'b0000 during a No Operation condition.
 - `test_index`(4-bit,[3:0]): Tracks the index of the current test vector.Initialized to 4'b0000 during a No Operation condition.
 - `test_result`(4-bit,[3:0]): Counts the number of correct matches between `test_output` and `expected_output`.Initialized to 4'b0000 during a No Operation condition.
## Microcode Control Logic
- Microcode ROM: Contains predefined instructions for managing testing FSM transitions and actions. The ROM contains a total of 5 locations, with each location holding a 16-bit Instruction Word.
  Instruction Fields(16-bit,[15:0]):
      -  `test_next_state`(4-bit , [15:12]): Next state of the Testing FSM.
      -  `test_action`(4-bit,[11:8]): Control actions (e.g., fetching vectors, performing calculations).
      -   The lower 8-bits ([7:0]) are filled with 0s for future enhancement.
## Functional Testing Integration
## Calculation Logic:
- Combines weights, bias, and inputs to compute test output using the formula:
                    `test_calc` = (`w1` * `test_x1`) + (`w2` * `test_x2`) + `bias`
- Output thresholding determines the sign of `test_output` (4'd1 or -4'd1).
## Comparison Logic:
- Compares `test_output` with `expected_output` for accuracy tracking.
## Updated Outputs
## Testing FSM Outputs:
- `test_present_state`(4-bit,[3:0]): Current state of the Testing FSM. On negedge of `rst`, it is initialized to 4'b0000.
- `test_output`(4-bit,[3:0]): Calculated output during testing. Initialized to 4'b0000 during a No Operation condition.
- `test_result`(4-bit,[3:0]): Count of correct matches.Initialized to 4'b0000 during a No Operation condition.
- `test_done`(1-bit): An ACTIVE HIGH Indicates testing completion.Initialized to 1'b0 during a No Operation condition.
## Predefined Testing Vectors
- Includes arrays for inputs (`test_inputs_x1`, `test_inputs_x2`) and expected outputs (`test_expected_outputs`).
- Test cases handle scenarios for each gate (`gate_select`).
## Design Considerations
## Backward Compatibility:
- Retains the original interface for training, ensuring compatibility with existing use cases.
## State Transition Robustness:
- Clear delineation between training and testing phases via state management.
## Scalability:
- Modular design allows easy extension of test vectors and microcode instructions.
## Diagnostic Outputs:
- Additional outputs like `test_result` and `test_done` provide detailed feedback during testing.
## Example Flow
- Let us take an example of Training and Testing an OR gate using the bipolar inputs(-1,1)
- Let us consider the inputs `a` = 4'b0001 , `b` = 4'b0001
- The `expected_output` =  4'b0001
### Training Phase:
- The target for the given input vector is 4'b0001
- After 11 iterations, we get the values of weights and bias as follows :
          `w1` = 4'b0010 , `w2` = 4'b0010 , `bias` = 4'b0010
### Testing Phase:
- After 6 iterations, we get , `test_calc` = w1 * test_x1 + w2 * test_x2 + bias = 4'b0010 *4'b0001 + 4'b0010 * 4'b0001 +4'b0010
                                                              = 4'b0010 + 4'b0010 + 4'b0010 = 4'b0110
                                              Since `test_calc` is > 0 ,  we get `test_output` = 4'b0001

Since the **expected_output** of the **Testing_Phase** matches with the **target** in the **Training_Phase** , it indicates the module has been **correctly trained**

Example Waveform :
```wavedrom
   {
  "signal": [
    {"name": "clk", "wave": "p..............."},
    {"name": "rst", "wave": "0...1...........", "data": []},
    {"name": "start", "wave": "0...1...........", "data": []},
    {"name": "a[3:0]", "wave": "0...3...........", "data": ["4'd1"]},
    {"name": "b[3:0]", "wave": "0...3...........", "data": ["4'd1"]},
    {"name": "gate_select[1:0]", "wave": "x...3...........", "data": ["2'b00"]},
    {"name": "w1[3:0]", "wave": "0...............", "data": ["4'd2"]},
    {"name": "w2[3:0]", "wave": "0...............", "data": []},
    {"name": "bias[3:0]", "wave": "0...............", "data": []},
    {"name": "present_state[3:0]", "wave": "0...3.4.5.6....7", "data": ["4'd0","4'd1","..","4'd10","4'd0"]},
    {"name": "expected_output[3:0]", "wave": "0...3...........", "data": ["4'd1"]},
    {"name": "test_output[3:0]", "wave": "0..............4", "data": ["4'd1"]},
    {"name": "test_done", "wave": "0...............", "data": []},
    {"name": "test_present_state[3:0]", "wave": "0.........345.67", "data": ["4'd0","4'd1","...","4'd5","4'd0"]},
    {"name": "test_x1[3:0]", "wave": "0...........3...", "data": ["4'd1"]},
    {"name": "test_x2[4:0]", "wave": "0...........3...", "data": ["4'd1"]},
    {"name": "test_index", "wave": "0............4..", "data": ["4'd1"]}
    ],
  "config": {"hscale": 4}
}
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
