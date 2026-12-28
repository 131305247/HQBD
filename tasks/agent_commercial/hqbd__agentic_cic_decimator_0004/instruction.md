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

I have a CIC decimator module `cic_decimator.sv" available in the rtl directory. Please modify the module by adding SystemVerilog Assertions (SVA) to check its internal functionality comprehensively. The assertions should verify the following conditions:

**Reset Cycle Register**:
Ensure that when the reset signal (rst) is asserted ACTIVE HIGH, the cycle counter (`cycle_reg`) is reset to 0.

**Reset Integrator Register 0**:
Verify that the first integrator register (`int_reg[0]`) is reset to 0 when rst is asserted ACTIVE HIGH.

**Reset Integrator Register 1**:
Verify that the second integrator register (`int_reg[1]`) is reset to 0 when rst is asserted ACTIVE HIGH.

**Reset Comb Register 0**:
Ensure that the first comb register (`comb_reg[0]`) is reset to 0 upon `rst` is asserted ACTIVE HIGH .

**Reset Comb Register 1**:
Ensure that the second comb register (`comb_reg[1]`) is reset to 0 upon `rst` is asserted ACTIVE HIGH.

**Output Valid Signal Constraint**:
Confirm that the output valid signal (`output_tvalid`) is asserted ACTIVE HIGHonly when the cycle counter (`cycle_reg`) is 0.

**Input Ready Signal Relation**:
Verify that the input ready signal (`input_tready`) is correctly driven by the condition:
`input_tready` equals (`output_tready` OR (`cycle_reg ≠ 0`)).

**Cycle Counter Behavior**:
When a valid input transfer occurs (i.e., when both `input_tvalid` and `input_tready` are true), check that the cycle counter increments by 1 if its previous value is less than both (`RMAX - 1`) and (`rate - 1`); otherwise, it should reset to 0.

**Integrator Stage 0 Update**:
On the cycle following a valid input transfer, ensure that the first integrator register (`int_reg[0]`) updates to the sum of its previous value and the previous value of `input_tdata`.

**Integrator Stage 1 Update**:
On a valid input transfer, verify that the second integrator register (`int_reg[1]`) updates to the sum of its previous value and the previous value of the first integrator (`int_reg[0]`).

**Comb Stage 0 Update**:
When a valid output transfer occurs (i.e., when both `output_tvalid` and `output_tready` are true), verify that the first comb register (`comb_reg[0]`) updates to the difference between the previous value of the last integrator (`int_reg[N-1]`) and the delayed value (e.g., `delay_reg[0]`) within comb stage 0.

**Comb Stage 1 Update**:
Similarly, when a valid output transfer occurs, check that the second comb register (`comb_reg[1]`) updates to the difference between the previous value of the first comb register (`comb_reg[0]`) and the delayed value (e.g., `delay_reg[0]`) within comb stage 1.

If any of these conditions are violated during simulation, an appropriate error message should be displayed.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
