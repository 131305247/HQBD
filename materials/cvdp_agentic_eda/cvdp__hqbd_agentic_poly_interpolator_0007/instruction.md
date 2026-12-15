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

Develop assertion properties to verify the sanity of the `poly_interpolator` module. The module is available in the `rtl` directory and its documentation is available in `docs` directory. Please use **SystemVerilog Assertions (SVA)** to verify correctness of internal control, functional behavior and state sequencing of the design.

### Assertion Requirements

Please implement assertions covering the following properties:

1. **Inready Behavior**  
   When the FSM is in the `WAIT_INPUT` state and an input sample is valid (i.e. `in_valid` is high), the design must assert `in_ready` to signal that it is ready to accept a new sample.

2. **FSM Transition: WAIT to PROCESS**  
   When in the `WAIT_INPUT` state with `in_valid` asserted, the FSM must transition to the `PROCESS_PHASES` state in the next cycle.

3. **FSM Transition: PROCESS to OUTPUT**  
   In the `PROCESS_PHASES` state, if the polyphase filter indicates a valid result (`valid_filter` is high) and the phase counter equals `N-1`, the FSM must transition to `OUTPUT_STATE`.

4. **FSM Transition: OUTPUT to WAIT**  
   When in the `OUTPUT_STATE` and the output index equals `N` (i.e. all outputs have been released), the FSM must transition back to `WAIT_INPUT`.

5. **Output Validity**  
   In the `OUTPUT_STATE`, while `output_index` is less than `N`, the output valid signal (`out_valid`) must be asserted on next cycle.

6. **Result Buffer Data Storage**  
   In the `PROCESS_PHASES` state, when `valid_filter` is asserted, the filter result must be stored correctly in the `result_buffer` at the index indicated by the phase counter.

7. **Shift Register Data Drives filter_val_in**  
   In the `PROCESS_PHASES` state, if valid data is available from the shift register (i.e. `shift_data_val` is high) and `valid_filter` is not yet asserted, then `filter_val_in` must be driven high to trigger processing in the next cycle.


### Expected Behavior

If any of the above conditions are violated, the assertion must fail and produce an informative error message that clearly identifies the failure scenario.

### Notes

- All assertions must use **SystemVerilog Assertions (SVA)** syntax.
- The assertion properties must be placed in a separate module named `poly_interpolator_assertions` located in the `verif` directory.
- These assertion properties must be **bound** to the `poly_interpolator` module using the SystemVerilog `bind` construct. In the bind file (which should act as the top-level module and be named `poly_interpolator_bind` in the `verif` directory), the `poly_interpolator` module must be instantiated as `poly_dut` and the assertions module should be instantiated as `inst_poly_assert`.
- The properties can reference internal DUT signals directly for verification.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
