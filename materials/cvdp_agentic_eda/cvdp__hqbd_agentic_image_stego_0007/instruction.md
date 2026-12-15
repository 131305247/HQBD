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

We currently have a SystemVerilog testbench `image_stego_tb.sv` in the `verif` directory that provides stimulus for the `image_stego` module. The design specification of `image_stego` is outlined in the `docs` directory. We want to enhance this testbench to not only generate stimuli but also verify the DUT (Device Under Test) outputs against expected results. This will improve our confidence in the design by providing pass/fail checks.

**Goal**  
1. Implement checker logic in the testbench to compare DUT outputs (`img_out` and `data_out`) with expected results for each test scenario.  
2. Add a method to compute the expected output based on `img_in`, `data_in`, `bpp`, and `key` for all supported modes (0 through 7).  
3. Integrate systematic coverage to ensure various combinations of inputs are tested and verified.  
4. Expand the testbench with additional sequences and tasks to enhance coverage (e.g., random tests, reset checks, hold conditions, etc.).  
5. Maintain a fail counter to track any mismatches; the testbench should exit with a non-zero code if mismatches are found.

---

## Required Additions

1. **Task/Function to Compute Expected Outputs**  
   - Create a `compute_expected` task (or function) that takes in `img_in`, `data_in`, `mode`, `bpp`, and `key`.
   - Within this task/function, implement logic to determine the expected `img_out` and `data_out`. For example:
     - For mode `3'd0`, embed bits from `data_in` into `img_in` based on `bpp`.
     - For mode `3'd1`, extract bits from `img_in` into `data_out`.
     - For other modes (`3'd2` through `3'd5`), implement bitwise operations (e.g., inversion, XOR with key, addition with saturation, rotations) on `img_in`.
     - Set any unused or irrelevant outputs to 0.

2. **Checker Logic**  
   - After each transaction (once `done` is asserted), compare the DUT output (`img_out`, `data_out`) to the expected output from the `compute_expected` task/function.
   - Print a “PASS” or “FAIL” message for each comparison.
   - Maintain a counter (`fail_count` or similar) to track the number of mismatches.

3. **Enhance Existing Tasks**  
   - In tasks like `drive_inputs`, `drive_inputs_hold`, and others, invoke the `compute_expected` task after the DUT completes processing (i.e., after `done` is high).  
   - Use the generated expected values to verify the actual DUT output, logging the result.

4. **Systematic and Random Coverage**  
   - Include loops for random stimulus generation (e.g., random `mode`, `bpp`, `key`, etc.).  
   - Introduce systematic iteration through all `mode` values (0–7) combined with multiple `bpp` values (0–7).  
   - Insert debug information or `$display` statements where beneficial, showing each combination of inputs.

5. **Reset and Corner Cases**  
   - Test asynchronous or synchronous resets to confirm that `img_out` and `data_out` are driven to known states after reset.  
   - Keep the existing tasks like `drive_inputs_reset` and add checks to confirm correct reset behavior.

6. **Final Pass/Fail Summary**  
   - At the end of the simulation, if `fail_count` is non-zero, exit using `$fatal(1)` or a suitable mechanism to indicate failure.  
   - Otherwise, log that all tests have passed and terminate cleanly.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
