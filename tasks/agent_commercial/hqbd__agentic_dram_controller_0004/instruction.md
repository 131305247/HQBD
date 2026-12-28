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

I have a specification of a `dramcntrl` module in the `docs` directory. Write a SystemVerilog testbench `dramcntrl_tb.sv` in the `verif` directory to only generate stimuli and achieve maximum functional coverage for the `dramcntrl` module.

Include the following in the generated testbench:

- **Module Instance**: Instantiate the `dramcntrl` module as `dut`, appropriately connecting all input and output signals.
- **Clock Generation**: Use a 100 MHz clock with a 10ns period (`clk_in`).
- **Reset Procedure**: Create an `apply_reset` task that asserts reset for 10 cycles and deasserts it before the stimulus begins.

- **Basic Access Tasks**:
  - `do_write`: A task to drive valid write sequences with address stimulus.
  - `do_read`: A task to apply read transactions at given addresses.
  - `do_concurrent_rd_wr`: A task to simultaneously assert read and write operations, switching address mid-transfer.

- **Stress and Coverage Stimulus**:
  - Apply known address sequences to verify deterministic behavior.
  - Generate back-to-back `WR` → `RD` transitions to stress arbitration.
  - To test decoder coverage, access edge and extreme address ranges (`0x000000`, `0xFFFFFF`).
  - Apply randomized traffic using `random_traffic()` and long idle intervals to activate auto-refresh logic.
  - Use `saturate_no_of_refs` to increment `no_of_refs_needed` to its maximum value.
  - Repeatedly toggle the `bus_term_from_up` signal during transactions to activate toggle paths and TB vector logic.
  - Inject 1-cycle WR and RD pulses to target delayed signal conditions in the control FSM.
  - Perform transactions during refresh/busy periods to stimulate FSM edge paths.
  - Introduce reset mid-transaction to verify FSM recovery paths.
  - Reapply reset and re-initialize stimulus to force reentry into all operational states.
  - Run sequences that stimulate boundary and cross-bank transitions in memory addressing.
  - Include random WR/RD accesses with idle spacing to activate slow paths and timeouts.

- **Final Execution**:
  - Repeat WR/RD/idle sequences and concurrent access with varied spacing.
  - Ensure maximum toggle and block coverage of counters and delay registers.
  - Add display messages or timing comments only for traceability and debugging.

Do not include checkers, assertions, or internal state comparisons. The testbench should be structured strictly for applying input stimulus to the DUT and exercising its logic comprehensively.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
