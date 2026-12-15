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

I have a SystemVerilog testbench named `tb_top_64b66b_codec` in the `verif` directory. It provides comprehensive stimulus to the `top_64b66b_codec` RTL module, which implements 64b/66b encoding and decoding functionality. The corresponding design specification can be found in the `docs/specification.md` file. The given testbench exercises many scenarios, including data-only, control, mixed-mode, and invalid input cases for both the encoder and decoder paths.

Modify the SystemVerilog testbench `tb_top_64b66b_codec.sv` in the `verif` directory by adding checker logic to verify the outputs from the `top_64b66b_codec` module.

**Modify the testbench as follows:**

- **Encoder Checker Logic:**
  - Implement a reference model that predicts the expected 66-bit encoder output given a 64-bit data input and 8-bit control input.
  - The checker should:
    - Validate the sync header (`2'b01` for data-only, `2'b10` for control/mixed-mode).
    - Derive and verify the `type` field for control/mixed-mode cases.

- **Decoder Checker Logic:**
  - Add reference model logic to decode `decoder_data_in` (with sync header and type field) and generate the expected `decoder_data_out` and `decoder_control_out`
  - When `decoder_data_valid_in` is asserted:
    - Compare the DUT's outputs against reference outputs.
    - Check that protocol errors (invalid sync or type field) correctly trigger `decoder_error_out` and/or `sync_error`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
