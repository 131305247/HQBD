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

Integrate a JPEG run-length encoder consisting of a **run-length stage module (`jpeg_runlength_stage1`)** and a **zero-run suppression module (`jpeg_runlength_rzs`)**, and implement a top-level pipelined encoder at **`rtl/jpeg_runlength_enc.sv`**. The design must follow the JPEG compression protocol and stream over 8×8 DCT coefficient blocks. All module behavior must strictly conform to the design rules and compression behavior defined in **`docs/specification.md`**.

Use the following steps for module integration:

- Implement the **run-length stage** in `rtl/jpeg_runlength_stage1.sv` and **zero-run suppression stage** in `rtl/jpeg_runlength_rzs.sv`.
  - Run-length encoding stage module must detect and distinguish between DC and AC terms, maintain a sample counter for 8×8 block traversal, track zero run-lengths, compute coefficient category (bit size), format the amplitude accordingly, and assert valid output and DC indicators for downstream processing.
  - Zero-run suppression stage module must suppress repeated zero-blocks (run-length = 15, size = 0) using a compact FSM, emit an End-of-Block (EOB) marker when applicable, and ensure proper sequencing of run-length, size, amplitude, and control signals through the pipeline.

- Integrate the full encoding pipeline in the top-level module at `rtl/jpeg_runlength_enc.sv`, connecting the stage-1 run-length encoder(`jpeg_runlength_stage1`) to **four cascaded zero-run suppression stages(`jpeg_runlength_rzs`)**. The top-level module must manage pipeline control (clock/reset/enable), accept incoming 12-bit DCT data, and emit the final encoded run-length, size, amplitude, and control flags with full JPEG compliance.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
