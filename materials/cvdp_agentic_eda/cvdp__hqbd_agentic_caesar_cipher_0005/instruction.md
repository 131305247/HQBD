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

I have a `caesar_cipher` module available in the `rtl` directory, and its specification is in the `docs` directory. Kindly modify the module by adding SystemVerilog assertions. The assertions should ensure that the Caesar cipher module correctly encrypts and decrypts ASCII characters within expected ranges, handles shifts correctly, and provides valid outputs for both alphabetic and non-alphabetic cases.

## **Assertion Details**  
1. **Shift Key Range Check**:  
   - Confirm that the `shift_val` does not exceed 5 bits (i.e., must be `<= 31`).  
   - If any invalid shift exceeds this range, it should trigger an **error message**.

2. **Alphabetic Character Handling**:  
   - **Lowercase**: Ensure that when encrypting lowercase characters (`a` to `z`), the output remains within `a–z`.  
   - **Uppercase**: Ensure that when encrypting uppercase characters (`A` to `Z`), the output remains within `A–Z`.  
   - **Decryption**: Validate that encrypted alphabetic characters correctly wrap back into the same case range.

3. **Non-Alphabetic Character Handling**:  
   - In encryption mode, non-alphabetic ASCII characters should have their ASCII value incremented by the shift.  
   - In decryption mode, these characters should have their ASCII value decremented by the shift.  
   - If these operations push the character code outside of printable ASCII (`0x00–0x7F`), an **error message** should be triggered.

4. **Zero Shift Check**:  
   - If `shift_val` is zero, encryption or decryption should leave the input unchanged.  
   - Assert that if `shift_val == 0`, `output_char` remains identical to `input_char`.

## **Expected Behavior**  
- All assertions must generate an **error message** if their conditions are violated.  
- Any attempt to encrypt or decrypt characters outside the valid ASCII range (`0x00–0x7F`) should cause an assertion to fail with an **error**.
- Alphabetic characters should remain in their respective alphabetic range after encryption or decryption.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
