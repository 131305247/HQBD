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

I have a specification of a `ttc_counter_lite` module in the `docs` directory. Write a SystemVerilog TB `ttc_counter_lite_tb.sv` in the `verif` directory to only generate stimuli and achieve maximum functional coverage for the `ttc_counter_lite` module.

Include the following in the generated testbench:

- **Module Instance**: Instantiate the `ttc_counter_lite` module as `dut`, appropriately connecting all input and output signals.
- **Clock Generation**: Use a 100 MHz clock with a 10ns period (`clk_in`).
- **Reset Procedure**: Create an apply_reset task that
   - Asserts reset for 10 clock cycles.
   - Desserts it before the stimulus begin
   - Reapplies reset mid-operation to test FSM recovery behavior.
- **Basic Register Access Tasks**
   Implement the following tasks to drive valid AXI-style register-level operations:
     - axi_write: Drives write transactions using `axi_addr`, `axi_wdata`, and `axi_write_en`.
     - axi_read: Performs read transactions and prints `axi_rdata` for traceability and debug visibility.
     - axi_read_force_toggle_full:  Forces and releases upper toggle bits in `axi_rdata` to stimulate data bus transitions.
     - drive_counter_to_upper_bits: Configures the control, match, and reload registers to run the counter long enough to 
         toggle the upper counter bits.
     - toggle_prescaler_bits: Writes and clears the prescaler register to trigger bit toggles and verify prescaler logic.

- **Stress and Coverage Stimulus**:
  Apply diverse stimuli to activate all reachable RTL states, signal transitions, and FSM paths:
    - Read all defined address registers after reset to cover initial state logic.
    - Write to `MATCH` and `RELOAD` registers using:
        - Minimum value: `0x00000000`
        - Maximum value: `0x0000FFFF`
    - Drive various `CONTROL` register modes including:
        - Enable / Disable
        - Reload mode
        - Interval mode
   - Cover counter wrap-around and overflow behavior using small reload and match values.
   - Perform writes/reads to invalid or unused addresses(e.g., `0xF`, `0x1000`) to trigger decoder edge cases.
   - Toggle enable modes during ongoing counting to test runtime configurability.
   - Apply **1-cycle read/write pulses** to target glitchy signal paths or edge-sensitive conditions.
   - Perform **reset mid-operation** and after multiple transactions to test FSM recovery behavior.
   - Write known upper-bit patterns to all writable registers and read them back to observe **toggle logic** in `axi_rdata`.
  - Repeat read/write sequences to:
     - `CONTROL`
     - `MATCH`
     - `RELOAD`
     - `PRESCALER`  
 
- **Stress and Sequence Coverage**
   Run repeated sequences and edge cases to validate internal behavior:
     - Enable timer → wait → read counter
     - Enable → Disable → Enable transitions
  - Write **invalid configuration values** to test FSM error handling
  - Perform `Write → Read` transitions with:
     - Short delays
     - Long idle intervals
  - Issue high-speed, back-to-back register accesses with minimal spacing
     - Vary `axi_addr` to cover:
     - All address bits
    - Edge and boundary cases
     
Do not include checkers, assertions, or internal state comparisons. The testbench should be structured strictly for applying input stimulus to the DUT and exercising its logic comprehensively.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
