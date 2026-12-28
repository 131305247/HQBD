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
  - **Update the contents of a text file from old content to new content**
    - `sed -i  "problematic_line_number s/problematic_statement/non_problematic_statement/" Buggy_RTL_code.sv`
  - **To access a specific line of the file**
     - `awk 'NR==line_number' file_name.sv`

You will be given a prompt, and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach: 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Design a `dramcntrl` module in SystemVerilog (filename: **dramcntrl.sv**) according to the specification detailed in `docs/specs.md`. The design must support DRAM initialization—including a 100 µs power-up delay, precharge, two auto-refresh cycles, and mode register programming—followed by normal read/write operations. Parameterize the module with:

- **del:** Delay counter width for initialization and auto-refresh.
- **len_auto_ref:** Width for the auto-refresh counter.
- **len_small:** Width for timing delays (tRCD, tRP, tRFC, etc.).
- **addr_bits_to_dram, addr_bits_from_up, ba_bits:** For DRAM and upstream addressing.

The controller must drive DRAM control signals (`addr`, `ba`, `clk`, `cke`, `cs_n`, `ras_n`, `cas_n`, `we_n`, `dqm`) via an internal FSM that sequences commands (`ACTIVE`, `READ`, `WRITE`, `BURST TERMINATE`, `PRECHARGE`, `AUTO-REFRESH`). After a defined CAS latency for read commands, it must generate a read-data-ready signal. Include functions for vector increment and decrement, proper reset handling, edge detection for new read/write requests, and auto-refresh scheduling with saturation logic.

Additionally, provide a comprehensive SystemVerilog testbench (filename: **dramcntrl_tb.sv**) aligned with the provided testbench code requirements. The testbench must:

- Generate a 100 MHz clock.
- Apply reset, verify initialization (`dram_init_done` asserted), and simulate basic write and read operations.
- Test concurrent read/write requests.
- Stress auto-refresh scheduling (including saturating the auto-refresh counter) and verify `dram_busy`.
- Force operations while busy and cover all branches of the RTL, ensuring 100% code coverage.

Provide complete RTL (`dramcntrl.sv`) and testbench (`dramcntrl_tb.sv`) code that simulates and validates all functionality together.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
