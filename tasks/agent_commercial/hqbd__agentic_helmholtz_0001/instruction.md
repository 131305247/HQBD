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
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have the below submodules in the `rtl/` directory that together implement a dynamic, frequency-calibrated audio processing system based on Helmholtz resonance principles:

- `helmholtz_resonator`: Performs band-pass filtering with internal automatic calibration logic that adjusts resonance frequency to match a target input frequency using a feedback loop. The `calibrate` input initiates calibration, and `cal_done` indicates when it is complete.
- `modulator`: Generates a modulation waveform that varies the target frequency dynamically over time.
- `soft_clipper`: Applies non-linear soft-clipping to the processed output signal to prevent overflow and simulate analog saturation.
- `resonator_bank`: Instantiates three `helmholtz_resonator` submodules (low, mid, high bands) and manages their calibration and output mixing.
- `helmholtz_top_module`: Serves as the full system integration point, combining modulation, frequency-calibrated filtering, and output shaping.

The specification for the system’s top-level interface is defined in `docs/Helmholtz_Audio_Spec.md`. Follow this spec precisely when defining ports, calibration signals, modulation behavior, and audio path integration.

The final top-level module `helmholtz_top_module` should:

1. **Integrate all submodules** with appropriate signal routing per the specification.
2. **Support automatic calibration** for each of the three internal resonators in `resonator_bank`, which must report completion via `cal_done_flags`.
3. **Drive target frequencies** per resonator using the base frequency input plus modulation offsets.
4. **Conditionally enable modulation** of the base frequency using the `modulator` when `mod_enable` is high.
5. **Pass the filtered audio signal** through the `soft_clipper` for final shaping.
6. **Expose all control and status ports**, including:
   - `calibrate` (start calibration)
   - `cal_done_flags` (per-band calibration completion)
   - `audio_in`, `audio_out`
   - `base_freq`, `q_factor`, and `mod_enable`
7. **Support fixed-point signed audio processing ** parameterized with [15:0] 16-bit width and [7:0] 8-bit fractional resolution internally.

---

###  Testbench Requirement

In addition to creating the `helmholtz_top_module`, develop a **SystemVerilog testbench** named `tb.sv` that:

- Instantiates `helmholtz_top_module` and applies a range of input signals for functional testing.
- Initializes system clock and reset.
- Drives multiple audio test patterns into `audio_in`, including:
  - Constant tones
  - Amplitude modulation (AM)
  - Silence (zero input)
  - Fast waveform transitions
- Asserts `calibrate` and waits for all `cal_done_flags` to be set, verifying calibration behavior.
- Toggles `mod_enable` to test with and without modulation.
- Monitors `audio_out` and ensures it stays within expected limits (i.e., clipped properly).
- Includes at least:
  - One **modulated calibration test**
  - One **static tone test** (no modulation)
  - One **zero-input pass-through test**
- Logs `cal_done_flags`, frequency settings, and audio output results for analysis.
- Optionally introduces edge-case conditions:
  - Minimum and maximum values for `base_freq` and `q_factor`
  - Rapid toggling of `calibrate` and `mod_enable`
  - Observes soft-clipper limits on high-amplitude input

Implement the top module in a single file named `tb.sv` and the associated testbench in `tb_helmholtz_top.sv. ' Ensure all behaviors comply with the provided spec and are verified via simulation.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
