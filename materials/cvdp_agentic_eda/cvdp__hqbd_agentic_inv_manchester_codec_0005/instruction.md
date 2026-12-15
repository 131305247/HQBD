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

  You will be given a prompt and your task is to understand it and solve the given issue by using the commands mentioned above as needed. In the final step, create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a `top_inv_manchester_codec` module available in the `rtl` directory. Kindly modify the module by adding concurrent SystemVerilog assertions. These assertions should display error messages when the following signal conditions are violated during simulation:

**Assertions to Implement:**
1. Verify that the encoder valid output (`enc_valid_out`) is asserted only if the encoder input valid (`enc_valid_in`) was asserted in the previous clock cycle.
2. Verify that the decoder valid output (`dec_valid_out`) is asserted only if the decoder input valid (`dec_valid_in`) was asserted in the previous clock cycle.
3. Ensure that all outputs (`enc_data_out`, `dec_data_out`, `enc_valid_out`, and `dec_valid_out`) are zeroed when both encoder and decoder inputs (`enc_valid_in`, `dec_valid_in`) are invalid.

#### **Module Interface Details:**
- **Parameters:**
  - `N` (default = 16): Width of the input and output data.
  
- **Input Ports:**
  - `clk_in`: Positive-Edge triggered Clock input.
  - `rst_in`: Active high Asynchronous reset input.
  - `enc_valid_in`: Active HIGH Valid signal for encoder input.
  - `enc_data_in[N-1:0]`: N-bit input data for encoding.
  - `dec_valid_in`: Active HIGH Valid signal for decoder input.
  - `dec_data_in[2*N-1:0]`: 2*N-bit input data for decoding.

- **Output Ports:**
  - `enc_valid_out`: Active HIGH Valid signal for encoder output.
  - `enc_data_out[2*N-1:0]`: 2*N-bit encoded output data.
  - `dec_valid_out`: Active HIGH Valid signal for decoder output.
  - `dec_data_out[N-1:0]`: N-bit decoded output data.

#### **Functionality:**
- The module performs inverse Manchester encoding and decoding.
- **Encoder:**
  - When `enc_valid_in` is high, the module encodes the input `enc_data_in` into `enc_data_out` using the inverse Manchester encoding scheme.
  - Each bit of `enc_data_in` is encoded into 2 bits in `enc_data_out`:
    - `0` is encoded as `01`.
    - `1` is encoded as `10`.
- **Decoder:**
  - When `dec_valid_in` is high, the module decodes the input `dec_data_in` into `dec_data_out` using the inverse Manchester decoding scheme.
  - Each 2-bit pair in `dec_data_in` is decoded into a single bit in `dec_data_out`:
    - `01` is decoded as `0`.
    - `10` is decoded as `1`.
    - Any invalid pair (e.g., `00` or `11`) is decoded as `0`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
