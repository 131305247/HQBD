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

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a `ttc_counter_lite` module available in the `rtl` directory. Kindly modify the module by adding SystemVerilog Assertions (SVA) to check its internal functionality comprehensively. The assertions should verify the following conditions:

- **Reset Consistency:** Upon `reset`, all internal registers  must be cleared to their default values.
- **Prescaler Logic:** After a valid write to the ADDR_PRESCALER register, the internal prescaler must reflect the written value in the next cycle.
- **Match Value Behavior:** After writing to the ADDR_MATCH_VALUE register, the match_value must be updated correctly in the next cycle.
- **Reload Value Behavior:** After writing to the ADDR_RELOAD_VALUE register, the reload_value must reflect the correct value in the next cycle.
- **Control Register Behavior:** A write to the ADDR_CONTROL register should correctly update the enable, interval_mode, and interrupt_enable bits.
- **Interrupt Generation:** When count equals match_value and interrupt_enable is set, the interrupt signal must be asserted.
- **Interrupt Clear:** Writing to the ADDR_STATUS register while `axi_write_en` is high must clear the interrupt signal in the next cycle.
- **Counter Range Validity:** The counter must remain within the range of [reload_value, match_value] while enabled, especially in interval mode.
- **Read Behavior Consistency:** Ensure that AXI reads from known addresses return the correct content as per the internal register values.

If any of these conditions are violated during simulation, an appropriate error message should be displayed.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
