Complete the given partial SystemVerilog code for the `sgd_linear_regression` module. This module implements a high-level version of the stochastic gradient descent (SGD) algorithm for training a linear regression model. The model utilizes a weight (`w`) to scale the input features and a bias (`b`) to adjust the output, enabling it to fit the data even when input features are zero. The module computes the predicted output, the error between the true and predicted values, and updates both `w` and `b` incrementally using a specified learning rate. The learning rate controls the step size of the updates, balancing the speed of convergence with the stability of the training process. This approach minimizes the error and improves the model's accuracy over time.


## Parameters

| **Parameter**   | **Description**                            | **Default Value**  | **Constraint**                                  |
|-----------------|--------------------------------------------|--------------------|-------------------------------------------------|
| `DATA_WIDTH`    | Bit-width of the input data and parameters | 16                 | Minimum: 2                                      |
| `LEARNING_RATE` | Fixed learning rate                        | 3'd1               | Allowed values: 0, 1, or 2                      |


### Derived Parameters (Local parameters that are not available on the interface)


| **Parameter**   | **Description**                                                                                                                                                      |
|-----------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `NBW_PRED`      | Bit-width of intermediate prediction results (`y_pred`). It is defined as `2 * DATA_WIDTH + 1` to avoid overflow caused by a multiplication followed by an addition. |
| `NBW_ERROR`     | Bit-width of the error (`error`). It is calculated as `NBW_PRED + 1` to prevent overflow during an addition.                                                         |
| `NBW_DELTA`     | Bit-width of weight and bias updates (`delta_w`, `delta_b`). It is calculated as `3 + NBW_ERROR + DATA_WIDTH` to avoid overflow caused by two multiplications.       |

---

## Inputs and Outputs

### Inputs

# Port Definitions

| **Port**      | **Size**                       | **Description**                                | **Constraint**                                                       |
|---------------|--------------------------------|------------------------------------------------|----------------------------------------------------------------------|
| `clk`         | 1 bit                          | Clock signal, active on the rising edge        | Must be 0 or 1 with a duty cycle of 50%.                             |
| `reset`       | 1 bit                          | Asynchronous reset, active high                | Must be 0 or 1 and can transition at any time.                       |
| `x_in`        | `DATA_WIDTH` bits              | Input data (integer signed value)              | Can take any value between `-2**DATA_WIDTH` and `2**DATA_WIDTH - 1`. |
| `y_true`      | `DATA_WIDTH` bits              | True output (integer signed value)             | Can take any value between `-2**DATA_WIDTH` and `2**DATA_WIDTH - 1`. |

### Outputs

| **Port**  | **Size**                       | **Description**                                | **Constraint**                                                       |
|-----------|--------------------------------|------------------------------------------------|----------------------------------------------------------------------|
| `w`       | `DATA_WIDTH` bits              | Current weight (integer signed value)          | Can take any value between `-2**DATA_WIDTH` and `2**DATA_WIDTH - 1`. |
| `b`       | `DATA_WIDTH` bits              | Current bias (integer signed value)            | Can take any value between `-2**DATA_WIDTH` and `2**DATA_WIDTH - 1`. |
---

### Behavioral Description

1. **Prediction (`y_pred`)**: Completed in RTL
   - The predicted output is calculated as:
```math
  y\_pred = (w \cdot x\_in) + b 
```
   - The bit-width for `y_pred` is `NBW_PRED`.

2. **Error Calculation (`error`)**:  To be implemented as a combinational logic
   - The error between the true output and the predicted output is computed as:
```math
     error = y\_true - y\_pred
```
   - The bit-width for `error` is `NBW_ERROR`.

3. **Weight and Bias Updates (`delta_w`, `delta_b`)**:  To be implemented as a combinational logic
   - The updates for the weight and bias are calculated using the learning rate and the input data:
```math
     delta\_w = LEARNING\_RATE \cdot error \cdot x\_in
```
```math
     delta\_b = LEARNING\_RATE \cdot error
```
   - The bit-widths for `delta_w` and `delta_b` are `NBW_DELTA`.

4. **Weight and Bias Adjustment**:  To be implemented as a sequential logic
   - The weight and bias are updated on each clock cycle if `reset` is not active:
```math
     w = w + delta\_w
```
```math
     b = b + delta\_b
```
   - `w` and `b` should each be `DATA_WIDTH` bits. For example, if `DATA_WIDTH = 4`, therefore `NBW_DELTA = 17`, then `w` and `b` will receive the 4 least significant bits of sum  `w+delta_w` and `b+delta_b`, respectively.
   
### Reset Behavior

- When `reset` is high, the weight (`w`) and bias (`b`) are reset to zero. Other internal signals are updated based on the reset values of `w` and `b`, as well as changes in the inputs `x_in` and `y_true`, since the remaining combinational logic depends on `w`, `b`, and the input values.

---

## Example of Usage

### Parameters
- `DATA_WIDTH = 16`
- `LEARNING_RATE = 3'd1`

### Inputs
- `x_in = 16'd10`
- `y_true = 16'd20`

### Outputs After 1 Clock Cycle
- `w = 0`
- `b = 0`

### Outputs After 2 Clock Cycles
- `w = 16'200`
- `b = 16'd10` 


## Pipeline Latency

- The pipeline latency is **1 clock cycle**, as the updates are applied synchronously with the rising clock edge.

---

```systemverilog
module sgd_linear_regression #(
    parameter DATA_WIDTH = 16, 
    parameter LEARNING_RATE = 3'd1
) (
    input  logic clk,                               // Clock
    input  logic reset,                             // Asynchronous reset
    input  logic signed [DATA_WIDTH-1:0] x_in,      // Input data (x)
    input  logic signed [DATA_WIDTH-1:0] y_true,    // True output (target)
    output logic signed [DATA_WIDTH-1:0] w,     // Trained weight
    output logic signed [DATA_WIDTH-1:0] b      // Trained bias
);
    localparam NBW_PRED  = 2*DATA_WIDTH + 1;
    localparam NBW_ERROR = NBW_PRED + 1;
    localparam NBW_DELTA = 3 + NBW_ERROR + DATA_WIDTH;

    // Intermediate values
    logic signed [NBW_PRED-1:0] y_pred;  
    logic signed [NBW_ERROR-1:0] error;  
    logic signed [NBW_DELTA-1:0] delta_w; 
    logic signed [NBW_DELTA-1:0] delta_b;

    // Predicted output caculation
    always_comb begin
      y_pred = (w * x_in) + b;
    end

    // Insert the code of Error calculation

    // Insert the code to update the delta_w and delta_b

    // Insert the code to update the registers w and b

endmodule
```


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
