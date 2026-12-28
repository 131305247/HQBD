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

We currently have a SystemVerilog testbench `alu_core_tb.sv` in the `verif` directory that provides stimulus for the `alu_core` module. The design specification of `alu_core` is outlined in `docs` directory. We want to enhance this testbench to not only drive inputs but also verify the DUT (Device Under Test) output against expected results using a reference function.

**Goal**  
1. Implement checker logic in the testbench to compare DUT output (`result`) with the expected result computed using a reference model.  
2. Use a function to model expected outputs based on the opcode and operand values.  
3. Maintain a fail counter to track any mismatches and report the final status at the end of simulation.

---

## Required Additions

1. **Function to Compute Expected Output**  
   - Implement a `golden` reference function that accepts the operation code (`opcode`) and the three signed input operands (`operand1`, `operand2`, and `operand3`).  
   - Based on the opcode, compute the expected result as follows:  
     - For opcode `0x0`, perform signed addition of all three operands.  
     - For opcode `0x1`, perform signed subtraction of the second and third operands from the first.  
     - For opcode `0x2`, perform signed multiplication of all three operands.  
     - For opcode `0x3`, perform signed division of the first operand by the second, and then the result by the third.  
     - For opcode `0x4`, perform bitwise AND of all three operands.  
     - For opcode `0x5`, perform bitwise OR of all three operands.  
     - For opcode `0x6`, perform bitwise XOR of all three operands.  
     - For any unsupported opcode, return a default value (e.g., zero).  

2. **Checker Logic**  
   - For each test case, drive `opcode`, `operand1`, `operand2`, and `operand3` to the DUT.  
   - After a short simulation delay, compute the expected result using the `golden` function.  
   - Compare the DUT's `result` with the expected value and print a "PASS" or "FAIL" message accordingly.  
   - Keep a counter (`fail_count`) that increments on each mismatch to track total failures.

3. **Random and Deterministic Test Scenarios**  
   - Use the `run_test` task to apply a series of fixed test cases covering different arithmetic and logic operations.  
   - Additionally, apply a set of random test vectors by randomly generating `opcode`, `operand1`, `operand2`, and `operand3` values.  
   - For each random case, verify the result against the expected output from the `golden` function and log the result.

4. **Final Result Summary**  
   - At the end of the testbench, display the total number of mismatches encountered using the `fail_count`.  
   - If the counter is non-zero, report that failures occurred during testing.  
   - If no mismatches are found, report that all tests passed successfully.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
