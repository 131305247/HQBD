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

I have a `csr_apb_interface` module in the `rtl` directory. Kindly modify the module by adding SystemVerilog assertions to ensure it conforms to the APB protocol and internal control register expectations.


## Assertion Details

The assertions should verify the following conditions:

### 1. Reset Behavior

Ensure that on the assertion of the active-low reset (`presetn == 0`), the outputs `pready`, `prdata`, `pslverr`, and internal state variables (e.g., ISR status flags) are reset to their default values.

**Expected Failure Message:**  
`Assertion Failed: Reset did not clear outputs or status flags.`

### 2. APB Protocol Compliance

Ensure that the APB protocol is respected:
- `penable` must not be high without `pselx` being high.
- On any transaction, `pready` must be high before transitioning out of READ or WRITE state.

**Expected Failure Message:**  
`Assertion Failed: PENABLE high without PSELX.`

### 3. Single FSM State Validity

Ensure that `present_state` is always one-hot or valid among the defined four FSM states: `IDLE`, `SETUP`, `READ_STATE`, and `WRITE_STATE`.

**Expected Failure Message:**  
`Assertion Failed: FSM in invalid or multiple simultaneous states.`

### 4. Write Protection of ISR Register

Ensure that any write attempt to the `ISR_REG` (Interrupt Status Register), which is read-only, sets `pslverr`.

**Expected Failure Message:**  
`Assertion Failed: Write to ISR_REG did NOT raise PSLVERR.`

### 5. Read Data Validity

Ensure that during a valid `READ_STATE`, the `prdata` output is not unknown (i.e., not X or Z).

**Expected Failure Message:**  
`Assertion Failed: Read data is unknown (X or Z) during READ_STATE.`

### 6. Correct Register Readback

During reads, ensure the `prdata` value matches what’s expected based on the register mapping:
- `DATA_REG = {data_reserved, data1, data2}`
- `CONTROL_REG = {control_reserved, enable, mode}`
- `INTERRUPT_REG = {interrupt_reserved, overflow_ie, sign_ie, parity_ie, zero_ie}`
- `ISR_REG = {28'b0, overflow_is, sign_is, parity_is, zero_is}`

**Expected Failure Message:**  
`Assertion Failed: prdata does not match expected register contents.`

### 7. Reserved Bits Stability

Ensure that reserved bits (e.g., upper bits of `CONTROL_REG` or `INTERRUPT_REG`) retain their previous values if not explicitly written to.

**Expected Failure Message:**  
`Assertion Failed: Reserved bits overwritten unexpectedly.`

### 8. ISR Reset Behavior

Upon reset, the ISR flags (`overflow_is`, `sign_is`, `parity_is`, `zero_is`) must be cleared.

**Expected Failure Message:**  
`Assertion Failed: ISR flags not cleared on reset.`

---

##  Expected Behavior on Assertion Failure

If any of the above assertions fail, the simulation should generate a **clear and descriptive error message**, with enough context to trace the violation quickly during debugging.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
