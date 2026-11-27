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

  Your task is to create a Verilog module based on the provided specifications and integrate it into an existing system using proper module instantiation and connections. At the end, please prepare a Linux patch file for me to finalize the request. 

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

The **top_phase_rotation** module must be updated with the following changes to its interface and internal connections:

#### Interface Modifications

Add the following **4 new 1-bit input signals**:
- `i_bypass`
- `i_en_capture_data`
- `i_en_capture_cos_sin`
- `rst_async_n`

#### Functional Description

- **`i_en_capture_data`**:
  - Acts as a **data-gate** for the input signals `i_data_re` and `i_data_im`.
  - When low, the input data is held (not updated).
  - Introduce **one cycle of latency** for this gated data path.
  - Implement a **reset mechanism** using **`rst_async_n`** (active-low, asynchronous reset) to ensure that gated registers reset to `0`.

- **`i_en_capture_cos_sin`**:
  - This signal must be forwarded to the **`gen_cos_sin_lut`** module (the same input signal should be created on this module interface).
  - The **`gen_cos_sin_lut`** module must be made **sequential**, with a **1-cycle latency**.
  - On reset (`rst_async_n` asserted low), its output values must be cleared to `0`.

- **`rst_async_n`**:
  - Must be connected to the **`phase_rotation`** and **`gen_cos_sin_lut`** modules.
  - Inside those modules, all internal registers must be reset to `0` when `rst_async_n` is low (**asynchronous active-low reset**).
  - The **`rst_async_n`** input signal should be created on blocks interface.

- **`i_bypass`**:
  - Must be connected to the **`phase_rotation`** module (the same input signal should be created on this module interface).
  - Internally, the module must implement **combinational bypass logic**:
    - When `i_bypass == 1'b1`: forward input data directly to the output.
    - When `i_bypass == 1'b0`: perform the normal phase rotation operation.
    - Should be change only once per reset.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
