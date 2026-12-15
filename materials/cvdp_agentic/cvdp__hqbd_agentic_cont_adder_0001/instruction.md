You are a language model that has the following file operations available at your disposal:
  - **List files in a directory** by running one of the following commands: 
    - `ls`
    - `tree`
  - **Read files** by using:
    - `cat <filename>`
  - **Write files** by using:
    - `echo <content> > <filename>`
  - **Compile Verilog** by using `iverilog` such as:
    - `iverilog -o <output_filename>.out -g2012 <verilog_code_file> <verilog_testbench_file>`
  - **Run Simulation** by using:
    - `vvp <output_filename>.out`
 - **Update the file content** by using:
    - `sed -i '3s/old/new/' file.txt`
  - **Find current working directory** by using:
    - `pwd`

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Design a `continuous_adder` module in SystemVerilog within a file `continuous_adder.sv` at the location: `rtl/continuous_adder.sv`. Refer to the specification provided in `docs/continuous_adder_specification.md` and ensure you understand its content. The specification details the functionality of a configurable continuous accumulation adder with the following parameters:

- **DATA_WIDTH**: Configurable width of the input data.
- **ENABLE_THRESHOLD**: Enables or disables threshold-based accumulation.
- **THRESHOLD**: Defines the value at which the sum is considered complete.
- **REGISTER_OUTPUT**: Determines whether the output is registered.

The module processes incoming data by continuously accumulating values when `valid_in` and `accumulate_enable` signals are asserted. The accumulated sum is stored internally and can be flushed using the `flush` signal. If `ENABLE_THRESHOLD` is enabled and the accumulated sum reaches the specified `THRESHOLD`, the sum is output and the `sum_valid` signal is asserted.

### Functional Behavior

1. **Accumulation Logic:**  
   - Data is continuously added to an internal sum register when `valid_in` and `accumulate_enable` are high.
   - If `flush` is asserted, the sum register resets to zero.

2. **Threshold Handling:**  
   - If `ENABLE_THRESHOLD` is set, the module checks whether `sum_reg` has reached `THRESHOLD`.
   - When the threshold is met, the sum is output and `sum_valid` is asserted.

3. **Registering Output (Optional):**  
   - If `REGISTER_OUTPUT` is enabled, the `sum_out` and `sum_valid` outputs are updated synchronously with `clk` and `rst_n`.
   - If `REGISTER_OUTPUT` is disabled, `sum_out` and `sum_valid` are updated combinationally.

Generate the complete RTL code for the `continuous_adder`, ensuring optimized performance and compliance with the given specification.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
