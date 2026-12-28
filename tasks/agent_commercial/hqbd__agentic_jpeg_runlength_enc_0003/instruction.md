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

Enhance the design by incorporating SystemVerilog Assertions (SVA) to ensure robust verification of internal control, functional behavior in the `jpeg_runlength_enc` module. The project, located in the **rtl** directory, implements a hierarchical JPEG Run-Length Encoding scheme consisting of three interrelated modules:

- **jpeg_runlength_enc** (Top‑Level Interface & Pipeline Integration)  
  This module is the central integration block that connects the processing pipeline stages. It instantiates:
  - **jpeg_runlength_stage1** – the encoding stage responsible for:
    - Separating DC from AC coefficients.
    - Calculating run‑length for AC coefficients.
    - Determining coefficient size (category) and adjusting amplitude.
    - Generating the control flag (`dcterm_out`) when processing the DC term.
  - **jpeg_runlength_rzs** – the zero‑run suppression stage used in multiple instances (stages 2–5) to:
    - Detect complete zero‑blocks from the input signals.
    - Suppress the output enable (`den_out`) when required.
    - Propagate data through pipeline registers while ensuring signal timing and integrity.
    - Manage state transitions between zero‑suppression and normal operation via an internal state machine.
 
### Assertion Requirements

Please implement SVA  to check that the design module `jpeg_runlength_enc` satisfies the following functional and safety properties:

1. **Pipeline Delay Consistency**  
   - In **jpeg_runlength_enc**, the `douten_out` signal must follow the assertion of `dstrb_in` after a defined pipeline delay.  

2. **Block Start Validity**  
   - When `bstart_out` is high, the output valid signal (`douten_out`) must also be asserted, and the run‑length output (`rlen_out`) must equal 0, indicating a proper block start.

3. **DC Marker Uniqueness**  
   - Ensure that the DC marker (originating from `stage1_dc` in **jpeg_runlength_enc**) is asserted only once per block. Once the DC term is issued, it must not be repeated until a new block begins.

4. **Valid Data Output Integrity**  
   - Whenever `douten_out` is high, the corresponding encoded outputs (`rlen_out`, `size_out`, and `amp_out`) must carry valid data. At least one bit of `amp_out` should be set for non-DC data, and for DC terms, `rlen_out` must be 0.

### Expected Behavior

- The assertion properties must be placed in a separate module named `jpeg_run_length_assertion_check` in the `verif` directory, which instantiates the `jpeg_runlength_enc` module as the Device Under Test (DUT).
- The properties must reference internal DUT signals directly for verification purposes.

### Notes

- All assertions must use **SystemVerilog Assertions (SVA)** syntax.
- Create the new **verif** directory file (`jpeg_run_length_assertion_check.sv`)  that should have these assertions implemented.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
