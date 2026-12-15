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

  You will be given a prompt and your task is to understand it and solve the given issue by using the above mentioned commands as needed. At the final step you should create a linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itelf in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a linux based patch that needs to be applied to reach to the relevant solution)

  The patch file should only be applied to a single file to reach to the required solution.

The specification document for the `helmholtz_top_module` is present in the `docs` folder. Write a SystemVerilog testbench, `helmholtz_top_module_tb.sv`, in the `verif` directory to only generate stimulus for the `helmholtz_top_module` to achieve maximum coverage of the DUT.

Include the following in the generated testbench:

### 1. **Module Instance**:
The `helmholtz_top_module` should be instantiated as `dut`, with all input and output ports properly connected.

### 2. **Input Generation**:
The testbench must generate a comprehensive range of stimuli for all inputs:
- Signed `audio_in` values, including edge cases (`0`, `±32767`, alternating polarity)
- A sweep and random values for `base_freq` and `q_factor` across their entire valid range
- Control signal combinations:
  - `calibrate` = `0`/`1`
  - `mod_enable` = `0`/`1`
  - Rapid toggling and corner case behavior (e.g., toggling mid-operation)
- Include sine wave approximations and burst stimulus for realistic input simulation

### 3. **Computation Period**:
After applying a stimulus input set, the testbench should wait a sufficient number of cycles for the pipeline and FSMs to settle. During this time:
- Display the `cal_done_flags` and `audio_out` outputs
- Ensure at least 8–12 clock cycles pass before applying the next set of inputs
- Ensure inputs are only changed when the design is not in reset or calibration unless intentionally testing those conditions

### 4. **Logging**:
The testbench must include `$display` statements that log the input values and relevant control signals for every test cycle to assist with waveform analysis and debugging.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
