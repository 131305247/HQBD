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

  You will be given a prompt and your task is to understand it and solve the given issue by using the commands mentioned above as needed. In the final step, you should create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a `door_lock` module available in the `rtl` directory. Please enhance the module by adding **SystemVerilog Assertions (SVA)** that formally verify internal control logic, password flow, FSM transitions, and safety constraints.

### Assertion Requirements

The assertions must cover the following behavioral and functional properties:

1. **System Reset Behavior**  
   Ensure that when `srst` is asserted, the system is initialized correctly:  
   - FSM must transition to `IDLE`  
   - `door_unlock` and `lockout` must be deasserted  
   - `fail_count` should reset to 0  
   - `entered_password` and `entered_count` must reset to 0
   - `stored_password` must initialize to 4'd1

2. **Admin Override Behavior**  
   If the system is in `IDLE` and `admin_override` is asserted (with `admin_set_mode` deasserted), the FSM must transition to `PASSWORD_OK`.

3. **Admin Mode Entry**  
   FSM must enter `ADMIN_MODE` only when both `admin_override` and `admin_set_mode` are high while in  `IDLE`. 

4. **Correct Password Handling**  
   A matching password (`match == 1`) in the `CHECK_PASS` state must result in a transition to `PASSWORD_OK`.

5. **Failed Attempt Tracking**  
   In the `PASSWORD_FAIL` state, `fail_count` must increment by one if it is below the `MAX_TRIALS - 1` limit.

6. **Lockout Triggering**  
   If `fail_count` is equal to `MAX_TRIALS - 1` and in the `PASSWORD_FAIL` state, the FSM must enter `LOCKED_OUT`.

7. **Password Update Restrictions**  
   `stored_password` should only update during `ADMIN_MODE` and when `new_password_valid` is asserted.

8. **Lockout Persistence**  
   Once in `LOCKED_OUT`, the FSM must remain in that state unless `admin_override` is asserted.

9. **Confirm Timing**  
   In `ENTER_PASS`, the `confirm` signal must only be used after all digits have been entered (`entered_count == PASSWORD_LENGTH`), or it should transition to `PASSWORD_FAIL`.

10. **door_unlock State Validity**  
    The `door_unlock` signal must only be asserted during the `PASSWORD_OK` state.

11. **Input Range Validity**  
    When `key_valid` is high, `key_input` must always be between `0` and `9`.

12. **door_unlock Pulse Duration**  
    `door_unlock` should only remain high for **exactly one clock cycle**.

13. **Lockout Exit Timing**  
    Once in `LOCKED_OUT`, if `admin_override` is asserted, `lockout` must be deasserted exactly two cycles later.

14. **FSM Exit from PASSWORD_OK**  
    The FSM must transition from `PASSWORD_OK` to `IDLE` unconditionally on the next clock cycle.

### Expected Behavior

If any of the above properties are violated during simulation or formal verification, an assertion failure must be triggered with a meaningful error message identifying the faulty condition.

### Notes

- All assertions must use **SystemVerilog Assertions (SVA)** syntax.
- Only the `door_lock` module file should be modified. Do not introduce new files or modules.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
