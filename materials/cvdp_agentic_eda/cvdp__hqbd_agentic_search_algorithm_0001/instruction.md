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

I have a specification of a `linear_search_top` module in the `docs` directory. Write a SystemVerilog testbench `tb_linear_search.sv` in the `verif` directory to only generate stimulus for the `linear_search_top` module and achieve maximum coverage of the design.

Include the following in the generated testbench:

- **Module Instance**: Instantiate the `linear_search_top` module as `linear_search_top_inst`, with all ports connected appropriately. 
- **Clock and Reset**: Generate a 10ns clock and include a synchronous, active-high reset task to initialize the DUT before applying any stimulus.
- **Memory Initialization Stimulus**: Use the memory write interface (`mem_write_en`, `mem_write_addr`, `mem_write_data`) to populate memory with a variety of patterns before each search.
- **Search Control Stimulus**: Drive the `start` signal to initiate the search, and optionally use the `pause` signal to temporarily suspend it. Resume the search by deasserting `pause`.
- **Test Scenarios** (generate input stimulus for each of the following):
  - Write a pattern where the `key` appears at every 4th address.
  - Write memory such that the `key` appears only once.
  - Fill memory completely with the `key` to trigger match buffer overflow.
  - Repeat the full-match test but insert a `pause` during the search.
  - Write exactly `MAX_MATCHES` instances of the `key` to test buffer boundaries without overflow.
  - Test edge cases where the `key` is placed only at the first, last, or middle address.
  - Perform back-to-back searches with different `key` values and spacing patterns.
  - Randomize memory contents and the `key` for a randomized match pattern test.
  - Apply high-volume randomized testing (e.g., 10,000 iterations) with varying numbers and locations of matches.

Do not include any assertions or output checking logic. The testbench must focus only on applying stimulus to the DUT and observing outputs passively.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
