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

I have a SystemVerilog testbench named `tb_custom_byte_enable_ram.sv` in the verification directory that simulates a custom byte enable RAM design. The design specification is provided in the `docs/specs.md` directory. This testbench instantiates the `custom_byte_enable_ram` module and drives two independent ports (Port A and Port B) that support byte-level write enables and dual-port operations.

## Testbench Operation
## Stimulus Generation:
The testbench applies a series of stimuli to the RAM by driving address, enable, byte enable, and data input signals for both ports. It supports various write operations including full writes, partial writes, overlapping writes, and sequential updates. A continuously toggling clock ensures that all operations are synchronous.


Modify the existing testbench `tb_custom_byte_enable_ram.sv` by
## Adding Checker Tasks:
For each test case, there is a dedicated checker task that validates the output of the RAM against an expected value:

- **Test 1**: Port A writes 32'hDEADBEEF to address 0 and reads it back. The checker task verifies that `data_out_a` matches 32'hDEADBEEF.

- **Test 2**: Port B performs a partial write at address 1 expecting an output of 32'hCAFE0000.

- **Test 3**: Both ports write to address 2 with conflicting byte enables, and both outputs are expected to be 32'hABCD1234.

- **Test 4**: A sequential write on Port A at address 3 is verified for a correct update.

- **Test 5**: Full writes on two different addresses (Port A at address 5 and Port B at address 6) verify that `data_out_a` equals 32'hAAAAAAAA and `data_out_b` equals 32'h55555555.

- **Test 6**: A dual port full write at address 4 must yield 32'h11111111 on Port A.

- **Test 7**: Overlapping partial writes at address 7 should result in 32'hBBAABBAA.

- **Test 8**: When Port A’s byte enable is 0 at address 9, the checker confirms that the output remains at 32'h33333333 as written by Port B.

- **Test 9**: Sequential writes at address 10 are validated against an expected 32'hAAAA5555.

- **Test 10**: A no-update condition at address 11 confirms that the output remains at 32'h12345678.

- **Test 11**: Only Port B is enabled at address 25, and both outputs must reflect 32'hFACECAFE.

- **Test 12**: With both ports disabled at different addresses, the outputs are checked to remain unchanged at 32'hFACECAFE.

- **Test 13**: A scenario with partial updates on different addresses (Port A at address 12 and Port B at address 13) is verified with expected outputs of 32'h0000CC00 and 32'h00330000, respectively.

## Adding Error Reporting and Pass Confirmation
For every test cycle, the corresponding checker task should compare the actual output with the computed expected value. If any mismatch occurs, the testbench should report an error that includes detailed simulation time and value discrepancies. When the outputs match the expected values, the testbench should log a pass message indicating the correct behavior under that test condition.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
