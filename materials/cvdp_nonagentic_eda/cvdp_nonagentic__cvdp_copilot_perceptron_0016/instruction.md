Can you add concurrent assertions in the RTL design of the `perceptron_gates` module to ensure its correct functionality during simulation? The assertions should cover various key aspects of the module's operations such as ensuring proper reset initialization of the microcode control unit and weight registers, verifying correct state transitions based on the microcode ROM outputs and iteration counter, checking that the arithmetic operations for calculating `y_in` and updating weights are performed only under the appropriate microcode control conditions, and validating that the gate_target submodule outputs match the expected target values based on the `gate_select` input.

The assertions should fail when any one of the following 10 conditions fails:

**1. rom_index0_check**:
- This assertion ensures that when the microcode address is 0, the ROM correctly outputs a microinstruction with `next_addr` set to 1 and `train_action` set to 0.

**2. rom_index1_check**:
- This assertion verifies that when the microcode address is 1, the ROM provides the correct control signals by setting `next_addr` to 2 and `train_action` to 1.

**3. rom_index2_check**:
- This assertion confirms that when the microcode address is 2, the ROM outputs a microinstruction with `next_addr` equal to 3 and `train_action` equal to 2, ensuring proper ROM content retrieval.

**4. action1_y_calculation**:
- This assertion verifies that when train_action is 4'd1, the computed output y is correctly determined by comparing `y_in` with the threshold. Specifically, if `y_in` is greater than the threshold, y should be 1; if `y_in` falls within the range of –threshold to threshold, y should be 0; otherwise, y should be –1.

**5. action3_weight_update**:
- This assertion verifies that during train_action 3, if the actual output y does not match the target, the weight updates and bias updates are computed properly.

**6. action3_no_update** :
- This assertion ensures that during train_action 3, if the computed output y matches the target, then no weight and bias updates occur (i.e., `wt1_update`, `wt2_update`, and `bias_update` remain zero).

**7. microcode_rom_integrity**:
- This assertion verifies that every entry of the microcode_rom maintains its expected constant value, ensuring that the ROM contents remain intact throughout the simulation.

**8. address_tracking**:
- This assertion verifies that the sequential address tracking is correct. It checks that if the current `present_addr `equals `next_addr`, then `microcode_addr` should be updated to the previous cycle's present_addr value, ensuring proper pipelining of the microcode addresses.

**9. train_action5_check** :
- This assertion verifies that during train_action 5, the design correctly latches the current weight update values into their corresponding previous weight update registers, and it also confirms that the microcode ROM's next address is set to 4'd1.

**10. train_action1_y_in_calc**:
- This assertion verifies that during `train_action 1`, `y_in`  is computed correctly as the sum of `percep_bias_reg` and the weighted inputs (`x1` multiplied by `percep_wt_1_reg` plus `x2` multiplied by `percep_wt_2_reg`).

## Interface
## Inputs
- `clk` (1-bit): Positive edge-triggered clock signal for calculating the microcode ROM address.
- `rst_n` (1-bit): Asynchronous Negative edge-triggered reset signal. When ACTIVE LOW, `present_addr` is initialized to `4'd0`.
- `x1`, `x2` (4-bit,[3:0], signed): Perceptron inputs. Can take only Bipolar values [`4'd1`,`-4'd1`]
- `learning_rate` (1-bit): Learning rate for weight and bias updates.
- `threshold` (4-bit,[3:0], signed): Threshold value for response calculation.
- `gate_select` (2-bit,[1:0]): Specifies the gate type for determining target outputs.

## Outputs
- `percep_w1`, `percep_w2` (4-bit, [3:0], signed): Current weights of the perception. Can take Bipolar Values [`4'd1`,`-4'd1`]
- `percep_bias` (4-bit,[3:0], signed): Current bias of the perception.Can take Bipolar Values [`4'd1`,`-4'd1`]
- `present_addr` (4-bit,[3:0]): Current microcode ROM address.
- `stop` (1-bit): Indicates the end of training.
- `input_index` (3-bit,[2:0]): Tracks the current target value selected during an iteration. Can take values from 3'd0 to 3'd3.
- `y_in` (4-bit,[3:0] signed): Computed perception output. Can take Bipolar values [`4'd1`,`-4'd1`]
- `y` (4-bit, [3:0], signed): Perceptron output after applying the threshold.Can take three different values [`4'd1`,`4'd0`,`-4'd1`]
- `prev_percep_wt_1`, `prev_percep_wt_2`, `prev_percep_bias` (4-bit, [3:0], signed): Weights and Bias during a previous iteration. Can take Bipolar values [`4'd1`, `-4'd1`]

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
