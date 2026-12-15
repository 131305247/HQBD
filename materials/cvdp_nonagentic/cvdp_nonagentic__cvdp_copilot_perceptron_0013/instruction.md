Complete the given partial SystemVerilog code for the `perceptron_gates` module, which implements a perceptron learning mechanism using microcode logic. This module processes signed 4-bit inputs, adjusts weights and bias based on the perceptron learning rule, and supports multiple logic gates (AND, OR, NAND, NOR) via a microcode-driven control. The microcode logic orchestrates the steps involved in training the perceptron, including input processing, weight and bias updates, and target value selection.

## Design Specification :
- Perceptron Learning is a type of supervised neural network learning algorithm

## Abstract Algorithm :
- The perception learning works based on following algorithm :

- **Step 1** : Initialize all weights and bias to zero.
w<sub>i</sub> = 0 for i = 1 to n , n is the number of input vectors
             Initialize the learning rate to 1.
             Initialize the threshold value to 0.

- **Step 2** :  While stopping condition is false , continue with steps 3 to 6.

- **Step 3** : Set activation input values(`x1` , `x2` ) to the input vectors required for a gate to be tested.

- **Step 4** : Compute the response as follows :
   y<sub>in</sub> = bias + w<sub>i</sub> * x<sub>i</sub> , where i = 1 to n , n is the number of input vectors

     y  =  1, if y<sub>in</sub>> threshold
         =  0, if -threshold <= y<sub>in</sub> <= threshold
         = -1, if y<sub>in</sub> < -threshold
 
- **Step 5** : Update weights and bias if an error occurred for this pattern
   if  y != target during a particular iteration 
      w<sub>i</sub>(new)  =  w<sub>i</sub>(old)  +  (learning_rate * target * x<sub>i</sub>)
      b(new)   =  b(old)   +  (learning_rate * target)
   else
   w<sub>i</sub>(new)  = w<sub>i</sub>(old)
   b(new)    = b(old)

- **Step 6** : Test if weight changes (learning_rate * target * x<sub>i</sub> , i = 1 to n) occurred. 
              If no weights change , go to Step 1, else go to Step 3

## Interface
### Inputs
- `clk (1-bit)`: Positive edge-triggered clock signal for calculating the microcode ROM address.
- `rst_n (1-bit)`: Negative edge-triggered reset signal. When ACTIVE LOW, present_addr is initialized to 4'd0.
- `x1, x2 (4-bit,[3:0], signed)`: Perceptron inputs. Can take only Bipolar values [4'd1,-4'd1]
- `learning_rate (1-bit)`: Learning rate for weight and bias updates.
- `threshold (4-bit,[3:0], signed)`: Threshold value for response calculation.
- `gate_select (2-bit,[1:0])`: Specifies the gate type for determining target outputs.

### Outputs
- `percep_w1, percep_w2 (4-bit, [3:0], signed)`: Current weights of the perception. Can take Bipolar Values [4'd1,-4'd1]
- `percep_bias (4-bit,[3:0], signed)`: Current bias of the perception.Can take Bipolar Values [4'd1,-4'd1]
- `present_addr (4-bit,[3:0])`: Current microcode ROM address.
- `stop (1-bit)`: Indicates the end of training.
- `input_index (3-bit,[2:0])`: Tracks the current target value selected during an iteration. Can take values from 3'd0 to 3'd3.
- `y_in (4-bit,[3:0] signed)`: Computed perception output. Can take Bipolar values [4'd1,-4'd1]
- `y (4-bit, [3:0], signed)`: Perceptron output after applying the threshold. Can take three different values [4'd1,4'd0,-4'd1]
- `prev_percep_wt_1, prev_percep_wt_2, prev_percep_bias (4-bit, [3:0], signed)`: Weights and Bias during a previous iteration. Can take Bipolar values [4'd1, -4'd1]

## Learning Logic:
Weights (`percep_w1`, `percep_w2`) and `percep_bias` are updated incrementally based on the input values and a computed error:
- `wt1_update = learning_rate * x1 * target`
- `wt2_update = learning_rate * x2 * target`
- `bias_update =  learning_rate * target`
- `percep_w1 = percep_w1 + wt1_update`
- `percep_w2 = percep_w2 + wt2_update`
- `percep_bias = percep_bias + bias_update`

Target values are determined using a gate_target submodule based on `gate_select`:

- `gate_select = 2'b00`: AND gate behavior.
- `gate_select = 2'b01`: OR gate behavior.
- `gate_select = 2'b10`: NAND gate behavior.
- `gate_select = 2'b11`: NOR gate behavior.

## Microcode ROM Design :
- There are a total of 6 locations in the microcode ROM. Each location contains an 8-bit word. The 8-bit contents are split as follows:
  - 4-bit address to be accessed during subsequent iteration (`next_addr`)
  - 4-bit action to be performed during the current iteration (`train_action`)
    - microinstruction = microcode_rom[microcode_addr];
    - next_addr       = microinstruction[7:4];
    - train_action     = microinstruction[3:0];

The train_action associated with each of the ROM locations are as follows :
- microcode_rom[0] = Contains the initialization of  weights and bias to zero
- microcode_rom[1] = Contains the calculation of yin and y
- microcode_rom[2] = Contains the selection of target for a given iteration
- microcode_rom[3] = Check if computed value of y is not equal to target of a given iteration.
                                   If yes , update the weight and bias changes
                                           `wt1_update  = learning_rate * x1 * target`
                                           `wt2_update  = learning_rate * x2 * target`
                                           `bias_update =  learning_rate * target`
                                  else , the weight and bias changes are set to 0.
                                            `wt1_update  = 0`
                                            `wt2_update  = 0`
                                            `bias_update = 0`
- microcode_rom[4] = Check if there is change in the delta values of w1 , w2 and bias (wt1_update , wt2_update , bias_update) of current iteration is equal to its values in the previous iteration(prev_wt1_update,prev_wt2_update,prev_bias_update). 
                                 If yes , signal a stop condition and move to microcode_rom[0]
                                 else ,  do not signal a stop condition and move to microcode_rom[5]
- microcode_rom[5] = Increment the iteration counter and move to microcode_rom[1]

## Functional Requirements :
- Weight adjustment must follow the Perceptron learning rule.
- The microcode control unit must support multiple training iterations for every possible input combination of a two-input logic gate.
- Outputs (`percep_w1`, `percep_w2`, `percep_bias`) should reflect trained values at the end of the process.

## Testbench:
- Validate learning for all gates (gate_select = 2'b00 to 2'b11).
- Test with various input combinations (`x1`, `x2`) to observe weight and bias updates.
- Ensure the microcode ROM transitions to correct addresses and outputs align with the design.

## Example Calculation
Let us take training of AND gate for explaining the scenario
The inputs (`x1` and `x2`) are strictly applied in the following order : (1,1), (1,-1), (-1,1), (-1,-1).
The learning rate is fixed to be 1. The threshold value is fixed to be 0.
**First Epoch**
**For Input (1,1)** :
Out - 0
Target - 1
Weight and Bias Changes - (1,1,1)
Weights and Bias - (1,1,1)

**For Input (1,-1)**
Out - 1
Target - -1
Weight and Bias Changes - (-1,1,-1)
Weights and Bias - (0,2,0)

**For Input (-1,1)**
Out - 1
Target - -1
Weight and Bias Changes - (1,-1,-1)
Weights and Bias - (1,1,-1)

**For Input (-1,-1)**
Out - -1
Target - -1
Weight and Bias Changes - (0,0,0)
Weights and Bias - (1,1,-1)

**Second Epoch**
**For Input (1,1)**
Out - 1
Target - 1
Weight and Bias Changes - (0,0,0)
Weights and Bias - (1,1,-1)

**For Input (1,-1)**
Out - -1
Target - -1
Weight and Bias Changes - (0,0,0)
Weights and Bias - (1,1,-1)

**For Input (-1,1)**
Out - -1
Target - -1
Weight and Bias Changes - (0,0,0)
Weights and Bias - (1,1,-1)

**For Input (-1,-1)**
Out - -1
Target - -1
Weight and Bias Changes - (0,0,0)
Weights and Bias - (1,1,-1)

Legends :
**Input** - **x1, x2**
**Weight Changes** - **wt1_update, wt2_update, bias_update**
**Weights - `pecep_w1`, `percep_w2`, `percep_b`**
Since all the `wt1_update` and `wt2_updates` are 0 in the Second epoch, the perceptron_module got fully trained after the first Epoch. Hence the training is stopped

## Instructions for completing the code
### Action codes emitted from the microcode_rom:
**4'd0** : 
- Initialize the weights and bias to zero 
              percep_wt_1_reg = 4'd0
              percep_wt_2_reg = 4'd0
              percep_bias_reg = 4'd0
- Initialize the stop signal (`stop`), `y_in` , and `y` to zero. Do not change the contents of `next_addr`
              stop = 1'b0
              y_in = 4'd0
              y      = 4'd0
              next_addr = next_addr + 4'd0
- Initialize the weights and bias changes of the previous iteration to zero
              prev_wt1_update = 4'd0
              prev_wt2_update = 4'd0
              prev_bias_update = 4'd0
- Initialize the weight and bias changes of the current iteration to zero
              wt1_update = 4'd0
              wt2_update = 4'd0
              bias_update = 4'd0
- Initialize the epoch_counter to zero
              epoch_counter = 4'd0

**4'd1** :
- Compute the value of `y_in` using the following expression
                        y_in = percep_bias_reg + (x1 * percep_wt_1_reg) + (x2 * percep_wt_2_reg)
- Compute the value of `y` by comparing `y_in` against a fixed threshold value
                       if (y_in > threshold)
                          y = 4'd1;
                   else if (y_in >= -threshold && y_in <= threshold)
                          y = 4'd0;
                   else
                          y = -4'd1;
- The remaining signals are not changed.

**4'd2**:
- Select a `target` value based on a iteration counter (`input_index`)
                if(input_index == 0)
                        target = t1;
                   else if(input_index == 1)
                        target = t2;
                   else if(input_index == 2)
                        target = t3;
                   else if(input_index == 3)
                        target = t4;
                   else begin
                        input_index = 0;
                        target = 0;
                   end
-  The remaining signals are not changed

**4'd3** :
- Compare the value of `y` against a selected target of a given iteration. If it is not equal , update the values of `wt1_update` , `wt2_update` and `bias_update` , otherwise make those values of 0
                  if (y != target) begin
                        wt1_update = learning_rate * x1 * target ;
                        wt2_update = learning_rate * x2 * target ;
                        bias_update = learning_rate * target ; 
                    end else begin
                        wt1_update = 0 ;
                        wt2_update = 0 ;
                        bias_update = 0 ;     
                    end  
- The remaining signals are not changed

**4'd4** :
- Compare the values of `wt1_update` , `wt2_update` , `bias_update` of the current iteration with the previous iteration values `prev_wt1_update` , `prev_wt2_update` , `prev_bias_update`.
       If yes , signal a stop condition and move to microcode address 0. No changes in other signal.
       If no , do not signal a stop condition and move to microcode address 5. Increment the `epoch_counter` by 1. No changes in other signal

**4'd5** :
- Update the values of  weights and bias of previous iteration with weights and bias of current iteration and move to microcode address 1.
- Increment the iteration counter `input_index` by 1.
- The remaining signals are not changed.
         

 ## Partial System Verilog Code :
```verilog
module perceptron_gates (
   input  logic clk,// Posedge clock
   input  logic rst_n,// Negedge reset
   input  logic signed [3:0] x1, // First Input of the Perceptron
   input  logic signed [3:0] x2, // Second Input of the Perceptron
   input  logic learning_rate, // Learning rate (alpha)
   input  logic signed [3:0] threshold, // Threshold value
   input  logic [1:0] gate_select, // Gate selection for target values
   output logic signed [3:0] percep_w1, // Trained Weight 1 
   output logic signed [3:0] percep_w2, // Trained Weight 2
   output logic signed [3:0] percep_bias, // Trained Bias
   output logic [3:0] present_addr, // Current address in microcode ROM
   output logic stop, // Condition to indicate no learning has occurred(i.e. no weight change between iterations)
   output logic [2:0] input_index,// Vector to track the selection of target for a given input combination for a gate
   output logic signed [3:0] y_in, // Calculated Response
   output logic signed [3:0] y, // Calculated Response obtained by comparing y_in against a threshold value
   output logic signed [3:0] prev_percep_wt_1,//Value of Weight 1 during a previous iteration
   output logic signed [3:0] prev_percep_wt_2,//Value of Weight 2 during a previous iteration
   output logic signed [3:0] prev_percep_bias // Value of Bias during a previous iteration
);

   logic [7:0] microcode_rom [0:5];
   logic [3:0]  next_addr;
   logic [3:0]  train_action;
   logic [3:0]  microcode_addr;
   logic [15:0] microinstruction;
   logic signed [3:0] t1, t2, t3, t4;
   
   gate_target dut (
       .gate_select(gate_select),
       .o_1(t1),
       .o_2(t2),
       .o_3(t3),
       .o_4(t4)
   );

   logic signed [3:0] percep_wt_1_reg;
   logic signed [3:0] percep_wt_2_reg;
   logic signed [3:0] percep_bias_reg;

   
   logic signed [3:0] target;
   logic signed [3:0] prev_wt1_update;
   logic signed [3:0] prev_wt2_update;
   logic signed [3:0] prev_bias_update;
   
   logic signed [3:0] wt1_update;
   logic signed [3:0] wt2_update;
   logic signed [3:0] bias_update;
   logic [7:0] epoch_counter;
   
   assign  prev_percep_wt_1 = prev_wt1_update;
   assign  prev_percep_wt_2 = prev_wt2_update;
   assign  prev_percep_bias = prev_bias_update;

   initial begin 
      microcode_rom[0] = 8'b0001_0000; 
      microcode_rom[1] = 8'b0010_0001; 
      microcode_rom[2] = 8'b0011_0010; 
      microcode_rom[3] = 8'b0100_0011; 
      microcode_rom[4] = 8'b0101_0100; 
      microcode_rom[5] = 8'b0000_0101; 
   end  
   
   always@(*) begin
      microinstruction = microcode_rom[microcode_addr];
      next_addr        = microinstruction[7:4];
      train_action     = microinstruction[3:0];
   end

   always_ff @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
         present_addr    <= 4'd0;
         microcode_addr  <= 4'd0;
         percep_wt_1_reg <= 4'd0;
         percep_wt_2_reg <= 4'd0;
         percep_bias_reg <= 4'd0;
         input_index     <= 2'd0;
         stop            <= 1'b0;
      end else begin
         present_addr    <= next_addr;
         microcode_addr  <= present_addr;
      end
   end

   always_comb begin
   // Insert the code for actions to be performed for each address emitted from the microcode ROM
   end
   assign percep_w1 = percep_wt_1_reg;
   assign percep_w2 = percep_wt_2_reg;
   assign percep_bias = percep_bias_reg;

endmodule

module gate_target(
   input  logic        [1:0] gate_select,
   output logic signed [3:0] o_1,
   output logic signed [3:0] o_2,
   output logic signed [3:0] o_3,
   output logic signed [3:0] o_4
);
   always_comb begin
     case(gate_select)
          2'b00 : begin 
                    o_1 =  4'b0001; 
                    o_2 = -4'b0001; 
                    o_3 = -4'b0001; 
                    o_4 = -4'b0001; 
                  end
          2'b01 : begin 
                    o_1 =  4'b0001; 
                    o_2 =  4'b0001; 
                    o_3 =  4'b0001; 
                    o_4 = -4'b0001; 
                  end
          2'b10 : begin 
                    o_1 =  4'b0001; 
                    o_2 =  4'b0001; 
                    o_3 =  4'b0001; 
                    o_4 = -4'b0001; 
                  end
          2'b11 : begin 
                    o_1 =  4'b0001; 
                    o_2 = -4'b0001; 
                    o_3 = -4'b0001; 
                    o_4 = -4'b0001; 
                  end
        default : begin
                    o_1 =  4'b0000; 
                    o_2 =  4'b0000; 
                    o_3 =  4'b0000; 
                    o_4 =  4'b0000; 
                  end
        endcase
   end

```             
            

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
