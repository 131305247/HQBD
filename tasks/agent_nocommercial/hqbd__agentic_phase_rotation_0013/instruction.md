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

### `slicer_top` (`slicer_top.sv`)

The **slicer_top** module must be updated with the following changes:

- Introduce a new parameter: **`NBW_OUT`**, which configures the bit width of the output signal of `slicer` module.
- **Remove** the parameter **`NS_TH`**.
- Replace the current threshold interface. The input signal **`i_threshold`** must now be a single **packed signal** with a bit width of **`NBW_TH`**.
- **Remove** the following input signals:
  - `i_sample_0_pos`
  - `i_sample_0_neg`
  - `i_sample_1_neg`
- **Rename** the signal `i_sample_1_pos` to `i_sample_pos`.

#### Parameter Constraint

The parameter **`NBW_OUT`** must be large enough to represent the result of adding two signed values (this ensures proper bit width to handle the signed addition without overflow):
- One using **`NBW_TH`** bits
- One using **`NBW_REF`** bits

---

### `slicer` (`slicer.sv`)

At the module level of **`slicer`**, the **same interface and parameter changes** applied to `slicer_top` must be mirrored:

- Add the **`NBW_OUT`** parameter.
- Remove the **`NS_TH`** parameter.
- Update the input **`i_threshold`** to be a single **packed signal** with bit width **`NBW_TH`**.
- Remove the following signals:
  - `i_sample_0_pos`
  - `i_sample_0_neg`
  - `i_sample_1_neg`
- Rename `i_sample_1_pos` to `i_sample_pos`.

---

### Comparison and Processing Logic

In the **`slicer`** module, all comparisons must rely solely on the updated **`i_threshold`** signal.

- When comparing the input to thresholds, use **`i_threshold`** and its **negated value** to define the positive and negative limits.
- The output signal **`o_data`** must receive a result based on **accumulated sums** of `i_sample_pos` and `i_threshold`, where the **sign of the sample** depends on whether the input value is above or below the defined thresholds.
- Internally, use the unified `i_sample_pos` signal and apply the appropriate **sign (positive or negative)** based on input value comparisons with the threshold.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
