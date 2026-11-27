You are a language model that has the following file operations available at your disposal:
  - **List files in a directory** by running one of the following commands: 
    - `ls`
    - `tree`
  - **Read files** by using:
    - `cat <filename>`
  - **Write files** by using:
    - `echo <content> > <filename>`
  - **Edit files** by using:
    - `sed -i 's/old_text/new_text/g' <filename>`
  - **Compile Verilog** by using `iverilog` such as:
    - `iverilog -o <output_filename>.out -g2012 <verilog_code_file> <verilog_testbench_file>`
  - **Run Simulation** by using:
    - `vvp <output_filename>.out`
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

You are required to design a System Verilog module `poly_decimator`. The `poly_decimator` is a top-module and it must integrate a number of provided files. The detailed specification of `poly_decimator` is provided in the document `docs/poly_decimator.md`.

## Integration Instructions
- The **`poly_decimator`** module, that should be defined in `rtl/poly_decimator.sv`, must serve as the top-level design. It is responsible for handling the overall decimation operation of M samples.

You are also provided with a library of pre-designed modules that must be integrated into the target module. The library modules are:

- **adder_tree**  
  - **Design File:** `rtl/adder_tree.sv`  
  - **Specifications:** `docs/adder_tree.md`  
  - **Functionality:** Implements a pipelined adder tree for summing multiple data inputs.

- **shift_register**  
  - **Design File:** `rtl/shift_register.sv`  
  - **Specifications:** `docs/shift_register.md`  
  - **Functionality:** Implements a shift register that stores a history of input samples.

- **coeff_ram**  
  - **Design File:** `rtl/coeff_ram.sv`  
  - **Specifications:** `docs/coeff_ram.md`  
  - **Functionality:** Provides a synchronous memory block for storing filter coefficients.

- **poly_filter**  
  - **Design File:** `rtl/poly_filter.sv`  
  - **Specifications:** `docs/poly_filter.md`  
  - **Functionality:** Implements the filtering operation for each polyphase branch: it multiplies a subset of input samples by the proper coefficients, then sums the products.

Ensure that you fully understand the functionality and interfaces of these modules as described in their specification documents. They must be integrated properly to achieve the desired polyphase decimation functionality

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
