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

I have a `bcd_adder` module implemented in the RTL directory. Write a SystemVerilog testbench `tb_bcd_adder.sv` in the verif directory that generates stimuli to thoroughly test and achieve maximum coverage for the bcd_adder module.

Include the following in the generated testbench:

### Module Instance
Instantiate the `bcd_adder` module as `uut`, ensuring all input and output ports (`a`, `b`, `sum`, `cout`, `invalid`) are properly connected.

### Test Stimulus Task
Implement a reusable task `bcd_addition` that drives inputs `a` and `b` with 4-bit values and displays the outputs with context for traceability and debug.

### Test Scenarios
- Apply all combinations of 4-bit inputs from 0 to 15 for both `a` and `b` to test BCD-valid and BCD-invalid input pairs.
- Display the results of each operation with `a`, `b`, `sum`, `cout`, and `invalid` values.
- Highlight test coverage for both valid and invalid BCD inputs.

### Test Execution Control
- Include a task that systematically iterates over all input combinations using nested loops.
- Print headers and structured logs for traceability.

### Simulation Control
- Use an initial block to trigger the tests and call `$finish` after completion.
- Include waveform dumping via `$dumpfile` and `$dumpvars` for post-simulation analysis.

Do not include scoreboard/checker logic or internal assertions. The testbench should focus solely on stimulus generation and visibility into the DUT response for debug purposes.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
