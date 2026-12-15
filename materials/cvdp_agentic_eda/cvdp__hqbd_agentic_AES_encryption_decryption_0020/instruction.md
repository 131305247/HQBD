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

I have a hierarchical AES encryption design with 3 main modules:
- `aes_enc_top` (top-level interface: key, mode, IV, counter, control),
- `aes_encrypt` (core round logic and key expansion).
- `sbox` (byte substitution in the AES rounds).

These modules are located in the `rtl` directory. Please enhance the design by adding **SystemVerilog Assertions (SVA)** to verify control logic, functional behavior, round sequencing, and mode-dependent correctness.

---

### Assertion Requirements

Implement assertions to cover the following conditions:

1. **Reset Behavior**  
   On reset (`rst_async_n`), all outputs and internal registers must be cleared.

2. **Ciphertext Update Timing**  
   `o_ciphertext` must update only when encryption is completed.

3. **Done Signal Validity**  
   `o_done` must deassert only on new `i_start`.

4. **Key Register Update**  
   `key_ff` must update only when a valid key update occurs during start.

5. **CTR Counter Control**  
   `counter_ff` must increment only in CTR mode after encryption.

6. **Encryption Round Progression**  
   `round_ff` must increment on every valid encryption cycle, and `o_done` must assert when round 14 is reached.

7. **Key Expansion Handling**  
   When `i_update_key` is asserted, `expanded_key_ff` must load `i_key`.

8. **Initial XOR Logic**  
   First-round `current_data_ff` values must be the result of a valid XOR between `i_data` and either `i_key` or `expanded_key_ff`..

---

### Expected Behavior

If any of the above conditions are violated, the assertion must fail and produce an informative error message that clearly identifies the failure scenario and expected behavior.

---

### Notes

- All assertions must use **SystemVerilog Assertions (SVA)** syntax.
- Only the `rtl` directory files should be modified to implement this.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
