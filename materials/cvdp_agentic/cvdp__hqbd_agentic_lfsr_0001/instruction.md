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

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a **Linear Feedback Shift Register (LFSR) module** at `rtl/lfsr_8bit.sv` and a **test bench** at `verif/lfsr_8bit.sv`. The testbench simulation shows **errors**, resulting in a test failure.

## Module Specifications

### RTL (rtl/lfsr_8bit.sv)
The **8-bit LFSR module** has the following characteristics:

#### Inputs:
- `clk`: Clock signal  
- `rst`: Reset signal (active high)  
- `seed`: 8-bit **user-defined initial seed**

#### Output:
- `lfsr_out`: 8-bit **LFSR output**

#### Internal Logic:
- On **reset**, the LFSR is initialized with the user-defined **seed** value.
- The feedback is generated using the polynomial:
```verilog
  lfsr_out = {lfsr_out[6:0], lfsr_out[7] ^ lfsr_out[5] ^ lfsr_out[4] ^ lfsr_out[3]};
```
- On every **clock edge**, the LFSR shifts and updates its state.

### Testbench (verif/lfsr_8bit.sv)
The testbench is designed to validate the correctness of the LFSR module.

#### Clock Generation
- A **10ns clock period** (`#5 clk = ~clk;`)

#### Stimulus and Self-Checking
- **Initialization**
- The LFSR is initialized with the **seed** (`8'b10101010`) on reset.
- **Functional Test**
- Runs the LFSR for **20 cycles**, updating an expected **shift register** with the same feedback polynomial.
- Compares `lfsr_out` against `expected_lfsr`.
- **Error Checking**
- If the expected and actual outputs **do not match**, it prints an error message:
  ```verilog
  $error("ERROR at cycle %d: Expected %b, Got %b", i, shift_reg, lfsr_out);
  ```

#### Waveform Dumping
- Creates a waveform dump (`lfsr_8bit.vcd`) for debugging.

## Issue Observed
The testbench simulation **reports mismatches** between the expected and actual LFSR outputs.  

Could you help debug and fix the RTL to ensure the LFSR operates correctly?

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
