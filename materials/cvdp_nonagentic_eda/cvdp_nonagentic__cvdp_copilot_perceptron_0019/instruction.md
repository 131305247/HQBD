Modify the SystemVerilog testbench `tb_perceptron_gates` to add the checker functionality to test the `perceptron_gates` module. The testbench provided in the context already has a stimulus generator for many test cases. The purpose of the testbench checker is to verify the functionality of the Perceptron Gates against the given design specification.

## Design Specification:
The `perceptron_gates` module handles weight initialization, computation of perceptron outputs, target selection based on input indexes, and weight and bias updates. It features a microcoded approach for defining operational states, ensuring flexibility and reusability for perceptron-based learning tasks.

## Interface
## Inputs
- `clk` (1-bit): Positive edge-triggered clock signal for calculating the microcode ROM address.
- `rst_n` (1-bit): Negative edge-triggered reset signal. When ACTIVE LOW, `present_addr` is initialized to `4'd0`.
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

## Submodule Overview
### 1. Gate Target (`gate_target`)
Generates target outputs (`t1`, `t2`, `t3`, `t4`) based on the selected gate type.
- Inputs: `gate_select` (2-bit,[1:0]).
- Outputs : `o_1`, `o_2`, `o_3`, `o_4` (4-bit, [3:0],signed).
- Gates implemented: AND, OR, NAND, and NOR gates.
   - `gate_select`:
         - `2'b00` : AND Gate    ; target values : (`4'd1`,`-4'd1`,`-4'd1`,`-4'd1`)
         - `2'b01` : OR Gate      ; target values : (`4'd1`, `4'd1`, `4'd1`,`-4'd1`)
         - `2'b10` : NAND Gate ; target values : (`4'd1`, `4'd1`, `4'd1`,`-4'd1`) 
         - `2'b11` : NOR Gate   ;  target values : (`4'd1`, `-4'd1`, `-4'd1`,`-4'd1`) 
         
### 2. Microcode ROM
- Defines a sequence of 6 micro-instructions, specifying actions such as weight initialization, output computation, target selection, and weight/bias updates.

## Algorithm Steps for Perceptron Learning
- Initialization: All weights, biases, and counters are set to zero.
- Compute Output: Compute `y_in` = `bias` + (`x1` * `w1`) + (`x2` * `w2`) and compare with the threshold to determine `y`.
- Select Target: Based on `gate_select` and` input_index`, pick the desired target value
- Update Weights and Bias: Adjust weights and bias  based on the condition (`y` != `target`)
  -  If the condition is satisfied
        - `wt1_update` = `learning_rate` * `x1` * `target`
        - `wt2_update` = `learning_rate` * `x2` * `target`
        - `bias_update` = `learning_rate` * `target`
   - If the condition is not satisfied
        - `wt1_update` = 0
        - `wt2_update` = 0
        - `bias_update` = 0
  - The value of current weights and bias is calculated as follows :
       - `percep_wt1` = `percep_w1` + `wt1_update`
       - `percep_wt2` = `percep_wt2` + `wt2_update`
       - `percep_bias` = `percep_bias` + `bias_update`
- Check if the `wt1_update`, `wt2_update` , and `bias_update` values are equal to their previous iteration values. If the condition is satisfied, stop the learning. Otherwise assign the `wt1_update`, `wt2_update`, and `bias_update` values to their previous iteration values and continue learning.
                                                 
## Control Flow
### Microcoded Actions
- Action 0: Initialize weights and bias to zero.
- Action 1: Compute `y_in` (weighted sum + bias) and `y` (thresholded output).
- Action 2: Select target value based on `input_index `and `gate type`.
- Action 3: Update weights and bias if the perceptron output differs from the target.
- Action 4: Compare current and previous weights and bias to determine convergence.
- Action 5: Finalize updates and prepare for the next epoch.
**An epoch is the time taken to train the perceptron for a given combination of four input values**

## Key Features
- Microcoded Sequencing: Flexible execution of training steps using `microcode ROM`.
- Dynamic Target Selection: Allows gate-based logic outputs for versatile applications.
- Sequential Updates: Tracks and applies weight changes across iterations.
- Convergence Monitoring: Halts training when weights stabilize.

## **Checker Requirements**:
### **Validation Logic** :
- The testbench should drive a complete test case by applying specific input signals (such as `x1`, `x2`, `learning_rate`, `threshold`, and `gate_select`) to the DUT and, after a defined delay, should compare the actual outputs (`percep_w1`, `percep_w2`, and `percep_bias`) with their expected values using `check_signal` task.
- Display results (pass/fail) for each test case. 
- Provide error messages when the actual and expected outputs do not match.

## Deliverables:
Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `perceptron_gates` module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
