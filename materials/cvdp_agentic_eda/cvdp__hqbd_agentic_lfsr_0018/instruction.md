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
  - **Find current working directory** by using:
    - `pwd`
  - **Update the contents of a text file from a old content to new content**
    - `sed -i  "problematic_line_number s/problematic_statement/non_problematic_statement/" Buggy_RTL_code.sv`
  - **To access a specific line of the file**
     - `awk 'NR==line_number' file_name.sv`

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a documentation `docs/8Bit_lfsr_spec.md` for the `lfsr_8bit` module. Write a SystemVerilog testbench `tb_lfsr_8bit.sv` in the verif directory that generates stimulus to thoroughly test and achieve maximum functional coverage for the `lfsr_8bit` module.
___
### The interface of `lfsr_8bit` RTL module is given below:

### **Inputs:**
   - `clk`: Clock signal for synchronous operation, design works on Positive edge of clock.
   - `reset`: Asynchronous active-low reset signal.
   - `lfsr_seed [7:0]`: A 8-bit register providing the initial seed value to the LFSR.
   - `sel`: A 1-bit signal selecting the operation type (`NAND = 1`, `NOR = 0`).
   - `dir`: A 1-bit signal indicating the direction of the shift (`0 = LSB to MSB`, `1 = MSB to LSB`).
   - `weight [2:0]`: A 3-bit control signal specifying the weight of the feedback logic.
 
### **Outputs:**
   - `lfsr_new [7:0]`: A 8-bit wire representing the LFSR's output after feedback and shifting.
___
### Input Generation and Validation
**Input Generation:**
  1. Random Input Generation:
     - Randomly generate seed values (`lfsr_seed`) to test various initial states of the LFSR.
     - Vary `weight` from 0 to 7 to test feedback logic across all configurations.
     - Randomize `sel` and `dir` to verify behavior for NAND/NOR operations and both shift directions.

  2. Parameterized Testing:
     - Cover cases for all combinations of `sel` (`NAND/NOR`) and `dir` (`LSB to MSB/MSB to LSB`).
     - Include scenarios for:
       - Minimum weight (`weight = 0`).
       - Maximum weight (`weight = 7`).
       - Boundary weight values like `weight = 1`, `weight = 7`.

  3. Edge Cases:
     - Reset Behavior:
       - Assert reset as logic LOW to apply seed value to the LFSR.
     - No Shift (`weight = 0`):
       - Apply `weight` input as logic LOW to test the status of `lfsr_new` 
     - Maximum Weight:
       - Test heavily weighted feedback logic (e.g., `weight = 7`) for both `NAND` and `NOR` operations.
     - Alternating Feedback:
       - Test with patterns that toggle bits in a predictable way to verify correct feedback propagation.

___

### **Instantiation**
Name the instance of the RTL as `uut`.

### **Module Functionality:**

  - Feedback Logic:
    - Compute feedback using weighted `NOR` or `NAND` operations based on the `sel` signal.
    - Support direction control (`LSB to MSB` or `MSB to LSB`) for shift and feedback propagation.
  - Shift Logic:
    - Propagate bits according to the selected direction.
    - Inject feedback into the appropriate end of the register.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
