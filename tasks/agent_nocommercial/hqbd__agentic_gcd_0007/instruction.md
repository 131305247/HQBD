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

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Design a cryptographic accelerator that performs RSA-like encryption operations, details of which are given in the specification provided in the `docs` folder.
The required RTL files are present in the `rtl` folder, and their corresponding specifications are in the `docs` directory. Choose the appropriate RTL modules based on the descriptions given in the RTL specification documents, and create the System Verilog RTL module `crypto_accelerator` and add it to the `rtl` directory.
Use the existing module that calculates the GCD using Stein's algorithm (as described in the specification) to perform the check for coprimes. If the public exponent (e) and totient φ(n) are coprimes, then perform the encryption using the module that performs modular exponentiation of the inputs.

The existing modular_exponentiation provides incorrect output. Resolve the RTL issues in the module and update it.

Below is the port list of the `crypto_accelerator` module that you have to generate:
```verilog
module crypto_accelerator #(
    parameter WIDTH = 8
)(
    input                     clk,
    input                     rst,
    input      [WIDTH-1:0]    candidate_e,     // Candidate public exponent.
    input      [WIDTH-1:0]    totient,             // Euler's totient φ(n).
    input                     start_key_check,
    output logic              key_valid,
    output logic              done_key_check,
    input      [WIDTH-1:0]    plaintext,
    input      [WIDTH-1:0]    modulus,
    output logic [WIDTH-1:0]  ciphertext,
    output logic              done_encryption
);
```

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
