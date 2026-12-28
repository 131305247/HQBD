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

I have a Direct-Mapped Cache RTL module (`direct_map_cache.sv`) in my RTL directory. Please enhance this module by adding SystemVerilog Assertions (SVA) to comprehensively verify its internal functionality. The assertions should verify the following conditions:
## Reset Behavior for Output Signals:

- When the reset signal (`rst`) is active (active high), all critical output signals—specifically, `hit`, `dirty`, `valid`, and` data_out`—are cleared to zero in the same clock cycle.

## Misaligned Offset Handling:

- Add an assertion to detect misaligned accesses by monitoring the least significant bit of the offset. When this bit indicates misalignment, the assertion should verify that in the next clock cycle the error signal (`error`) is asserted and the hit signal remains inactive.

## Aligned Offset Handling:

 - When the offset is correctly aligned, the `error` signal remains de-asserted in the next clock cycle.

## Compare Read Operation – Hit Detection:

- Compare read operation (where the cache checks the tag for a read), verifies that if the cache line is valid and the input tag matches the stored tag, a cache hit is correctly indicated in the following clock cycle.

## Compare Write Operation – Hit and Dirty Update:

- Add an assertion for a compare-write operation that checks if the cache line is valid and the input tag matches the stored tag, then the cache should assert a hit and update the corresponding dirty bit in the following clock cycle.

## Direct Access Read Behavior:

- Write an assertion that verifies during a direct access read (non-compare read) that the cache does not erroneously signal a hit in the next clock cycle.

## Direct Access Write Behavior:

- For a direct access write that ensures, while the cache line is updated with new data and the valid bit is set, the cache `hit` signal remains inactive in the following clock cycle.

## Behavior When Module Is Disabled:

- When the module is disabled (i.e., the `enable` signal is LOW), all output signals (`hit, dirty, valid, and data_out`) are cleared in the same clock cycle.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
