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

I have a specification for the `queue` module in the `docs` directory (`specification.md`). Write a SystemVerilog testbench `tb_queue.sv` in the `verif` directory to generate a stimulus for the `queue` module.

Include the following in the generated testbench:

---

### 1. **Module Instance:**
- Instantiate the `queue` module as `dut`.
- Set parameters as follows:
  - `DEPTH = 4`
  - `DBITS = 32`
  - `ALMOST_EMPTY_THRESHOLD = 1`
  - `ALMOST_FULL_THRESHOLD = 4`
- Connect all input/output signals for functional stimulus testing.

---

### 2. **Input Generation:**
- Provide input sequences that stimulate all interface operations:
  - Write-only (`we_i = 1`, `re_i = 0`)
  - Read-only (`we_i = 0`, `re_i = 1`)
  - Simultaneous read/write (`we_i = 1`, `re_i = 1`)
  - Idle (`we_i = 0`, `re_i = 0`)
- Include a reset sequence at the start (`rst_ni` = 0 → 1).
- Include clear signal assertion (`clr_i = 1`) during the test.
- Enable signal `ena_i` must toggle during the test and include disabled cycles (`ena_i = 0`) to cover control FSM "else" branches.

---

### 3. **Coverage Requirements:**
- Exercise all internal RTL blocks, including:
  - Pointer updates for all read/write combinations.
  - Data shift and insertion logic.
  - Programmable `almost_empty_o` and `almost_full_o` thresholds.
  - `empty_o` and `full_o` status signal behavior.
- Trigger edge cases such as:
  - Overflow condition (`we_i` when queue is full).
  - Underflow condition (`re_i` when queue is empty).
  - Simultaneous read/write when `queue_wadr == 0`.
  - `ena_i == 0` during active clocking.
  - Re-asserting reset (`rst_ni`) mid-simulation to exercise reset path.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
