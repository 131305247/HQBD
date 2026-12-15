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

Your task is to modify the existing RTL design based on the provided specifications to improve Quality of Results (QoR) such as timing, area, or power efficiency. Ensure the modifications are verified against the provided testbench and meet the updated specifications.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Develop assertion properties to verify the sanity of the `poly_filter` module. The module is available in the `rtl` directory and its documentation is available in `docs` directory. Please use **SystemVerilog Assertions (SVA)** to verify correctness of internal control, functional behavior and state sequencing of the design.

### Assertion Requirements

Please implement assertions covering the following properties:

1. **Invalid Registration**  
   When `valid_in` is asserted, the entire `sample_buffer` must be registered into `sample_reg`, enabling `valid_stage0` in the next cycle.

2. **Coefficient Fetch Address Consistency**
   For tap 0, ensure the computed coefficient fetch address equals `**phase_reg * TAPS + 0**`.

3. **Per-tap Multiplication Consistency**
   When valid_stage1 is asserted, confirm that products[0] equals `sample_reg[0] * coeff[0]`.

4. **Sum Result Latency Check**
   Once valid_stage1 is asserted, `valid_adder` must be asserted exactly two clock cycles later.

5. **Adder Tree Output Consistency**
   Ensure that within three cycles after valid_stage1, filter_out equals `sum_result` while valid_adder is high.

6. **Output Registration Reset Behavior**
   On reset, confirm that `filter_out` is cleared and `valid` is deasserted.

7. **Sum Result Stability Check**
   Once `valid_adder` is asserted, the value of `sum_result` must remain stable (unchanged from the previous cycle).


### Expected Behavior

If any of the above conditions are violated, the assertion must fail and produce an informative error message that clearly identifies the failure scenario.

### Notes

- All assertions must use **SystemVerilog Assertions (SVA)** syntax.
- The assertion properties must be placed in a separate module named `poly_filter_assertions` located in the `verif` directory.
- These assertion properties must be **bound** to the `poly_filter` module using the SystemVerilog `bind` construct. In the bind file (which should act as the top-level module and be named `poly_filter_bind.sv` in the `verif` directory), the `poly_filter` module must be instantiated as `poly_dut` and the assertions module should be instantiated as `inst_poly_filter_assert`.
- The properties can reference internal DUT signals directly for verification.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
