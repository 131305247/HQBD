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

I have three RTL files in the `rtl` directory named `bcd_top.sv`, `multi_digit_bcd_add_sub.sv`, and `bcd_adder.sv`. Please modify these modules by adding appropriate and comprehensive SystemVerilog Assertions (SVA) to verify their internal functionality, including clear, descriptive $error messages for debugging. Additionally, provide an implementation for `check_done` in each module. This signal should be used to delay assertion evaluation until the outputs have fully stabilized.

## Common `check_done` description:
- The `check_done` signal is a control flag used to ensure that assertions are only evaluated after the outputs and internal signals have stabilized following a change. This prevents false error detections during transient states. Implement `check_done` such that it is set to a valid state (e.g., 1'b1) after the relevant outputs have settled, and then use it to conditionally enable all assertions within the module.

## Module : bcd_top.sv
### Mutual Exclusivity of Comparison Outputs:
- Assert that exactly one of the outputs (`A_less_B, A_equal_B, A_greater_B`) is asserted at any time.

### Correct Comparison Functionality:
- When A == B, assert that only A_equal_B is asserted (with `A_less_B and A_greater_B` deasserted).
- When A < B, assert that only A_less_B is asserted.
- When A > B, assert that only A_greater_B is asserted.

## Module : multi_digit_bcd_add_sub.sv
### BCD Digit Validity:
- For each digit of the input numbers `A` and `B`, and for the computed result, assert that the value does not exceed 9.

## Module : bcd_adder.sv
### Correction Logic Check:
- If the binary sum exceeds 9, assert that the carry-out (cout) is asserted.
- Assert that the final BCD sum is a valid BCD digit (i.e., it is less than or equal to 9).

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
