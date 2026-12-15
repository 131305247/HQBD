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

I have a SystemVerilog testbench named `tb_branch_control_unit.sv` in the verification directory that simulates a branch control unit design. The design specification is provided in the `docs/specs.md` directory. The testbench drives 4‑bit input vectors (`i_3`, `i_2`, `i_1`, `i_0`) along with corresponding 4‑bit test control signals (`test_3`, `test_2`, `test_1`, `test_0`) to stimulate various operational modes of the branch control unit, and it then monitors the outputs (`o_3`, `o_2`, `o_1`, `o_0`) for correct branch decision behavior.

Modify the existing testbench `tb_branch_control_unit.sv` by

## Adding Output Validation Mechanism

**Input Decoding and Expected Output Calculation**

The testbench uses a nested case and casex structure in a dedicated checker task (`check_output`) to decode the 4‑bit input vector and further interpret the test control bits.

For each combination of inputs and test signals, an expected output vector is computed. Don’t‑care conditions (indicated by ‘x’ in the test vector) allow the testbench to match a range of acceptable behaviors while still enforcing correct branch decision outcomes.

## Adding Checker Functionality: Branch Output Verification

**Output Comparison**:
On every test cycle, the checker task should compare the actual outputs with the computed expected outputs.

**Error Reporting**:
If any output bit mismatches the expected value, then testbench should report an error. The error message should include the current simulation time, the values of the input vector, the test control bits, and both the expected and actual outputs. This detailed reporting assists in pinpointing exactly which branch condition failed.

**Pass Confirmation**:
When the outputs match the expected branch decision, the testbench should log a pass message with the relevant input and test control conditions.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
