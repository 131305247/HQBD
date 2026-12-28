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

Design a `multiplexer` module in SystemVerilog within a file `multiplexer.sv` at the location: `rtl/multiplexer.sv`. Refer to the specification provided in `docs/multiplexer_specification.md` and ensure you understand its content. The specification details the functionality of a configurable multiplexer with the following parameters:

- **DATA_WIDTH**: Configurable data width of inputs.
- **NUM_INPUTS**: Number of input channels.
- **REGISTER_OUTPUT**: Option to register the output for pipelining.
- **HAS_DEFAULT**: Determines if a default value is used when `sel` exceeds `NUM_INPUTS`.
- **DEFAULT_VALUE**: The default output value when `HAS_DEFAULT` is enabled.

The module takes a `clk` and `rst_n` signal for synchronous reset behavior. It selects one of the `NUM_INPUTS` data inputs based on `sel`. If `bypass` is high, it forces `out` to always select `inp_array[0]`. The output is either combinational or registered based on `REGISTER_OUTPUT`.

Generate the complete RTL code that implements the `multiplexer` with the described behavior, ensuring that the code is optimized for performance and area efficiency.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
