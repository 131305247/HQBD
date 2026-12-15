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

I have a specification of a custom_byte_enable_ram module in the docs directory. Write a SystemVerilog testbench `tb_custom_byte_enable_ram.sv` in the verif directory to apply stimulus and achieve maximum coverage for the `custom_byte_enable_ram` module.

Include the following in the generated testbench:

**Module Instance**:
Instantiate the `custom_byte_enable_ram` module as `uut`, ensuring that all input and output ports (covering both port A and port B) are properly connected.

**Clock Generation**:
Implement a clock generator with a 10ns period.

**Stimulus Scenarios**:
In the testbench’s initial block, apply a series of stimulus sequences with delays and $display statements (without using tasks) that cover the following 13 test cases:

- **Test 1**: Full write via port A at address 0 followed by a read-back.

- **Test 2**: Partial write via port B at address 1 followed by a read-back.

- **Test 3**: Dual-port simultaneous write at address 2 with port A writing lower bytes and port B writing upper bytes, then reading back from both ports.

- **Test 4**: Sequential partial writes on port A at address 3, with an initial write using one byte-enable pattern and a subsequent write using a complementary pattern, then reading back.

- **Test 5**: Independent full writes on port A (at address 5) and port B (at address 6) with subsequent reads.

- **Test 6**: Dual-port full write at the same address (address 4) by both ports, then reading the final value (noting that port A’s bytes have priority).

- **Test 7**: Dual-port overlapping partial write at address 7 with interleaved byte enables, then reading back.

- **Test 8**: Dual-port write at address 9 where port A has no active byte enables and port B performs a full write, followed by a read-back.

- **Test 9**: Sequential writes at address 10 with an initial full write via port A and a subsequent partial update via port B, then reading back.

- **Test 10**: A no-update scenario at address 11 where an initial full write is not altered by a cycle with both ports enabled but with zero byte enables, then reading back.

- **Test 11**: Write at address 25 with only port B enabled, then reading back from both ports.

- **Test 12**: Read at addresses 100 and 101 with both ports disabled to verify unchanged memory.

- **Test 13**: Separate partial writes at different addresses (address 12 via port A and address 13 via port B) with subsequent reads.

The testbench should structure these stimulus sequences directly within an initial block using appropriate delays and $display calls for traceability and debugging. Do not include checker logic or internal state validation—this testbench is solely for generating stimulus.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
