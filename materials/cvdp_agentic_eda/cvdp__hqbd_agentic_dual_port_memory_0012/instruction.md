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

The `dual_port_memory` module's `specification.md` is in the `docs` folder. Write a SystemVerilog testbench `tb_dual_port_memory.sv` in the `verif` directory to generate **only stimulus** for the `dual_port_memory` module to achieve **maximum coverage** of the DUT.

---

###  Include the Following:

#### **1. Module Instance**
- Instantiate the `dual_port_memory` module as `dut`.
- Connect all input and output ports for testing.
- Parameters `DATA_WIDTH`, `ECC_WIDTH`, `ADDR_WIDTH`, and `MEM_DEPTH` must be configurable at the top of the testbench.

#### **2. Input Generation**
- The testbench must apply the following test cases to stimulate the DUT:

#####  Functional & Stimulus-Based Test Cases:
| **Test #** | **Stimulus Description**                                                                |
|------------|-----------------------------------------------------------------------------------------|
| 1          | Write and read from the same address.                                                   |
| 2          | Back-to-back sequential writes and reads to multiple addresses.                         |
| 3          | Sequential read-after-write hazard (write to `i`, read from `i-1`).                     |
| 4          | Same data (`4'b1111`) to different addresses.                                           |
| 5          | Inject single-bit **data** corruption after a valid write.                              |
| 6          | Inject single-bit **ECC** corruption while data remains intact.                         |
| 7          | Write to **minimum (0)** and **maximum (MEM_DEPTH - 1)** addresses.                     |
| 8          | Write and read **walking 1s** pattern.                                                  |
| 9          | Fill the memory with all `0`s and read back to verify.                                  |
| 10         | Write valid data and corrupt ECC on every 4th address.                                  |
| 11         | Simultaneous read and write to the **same** address.                                    |
| 12         | One-hot addressing pattern (e.g., 1, 2, 4, 8...).                                       |
| 13         | Write all possible 4-bit patterns (0 to 15) to the same address.                        |
| 14         | Invert a value read from memory and write it back to a new address.                     |
| 15         | Read-modify-write test: read, update, and re-write the value.                           |
| 16         | Full corruption: invert **data** and **ECC** bits.                                      |
| 17         | Flip each ECC bit individually and verify error detection.                              |
| 18         | Flip each data bit individually and verify error detection.                             |
| 19         | Toggle between writing to min and max addresses.                                        |
| 20–36      | Random writes/reads, including even/odd patterns, address gaps, wraparounds, and reuse. |
| 37–45      | Repeating write-read cycles with incrementing data to stress address space.             |

#### **3. Computation Period**
- After applying each input (especially `we = 0` for read), wait **until `data_out` and `ecc_error` settle** or a **timeout of 50 clock cycles**, whichever comes first.
- Ensure the testbench never enters an infinite loop while waiting for an ECC response.

#### **4. Monitoring and Tracing**
- Use `$display` to mark the beginning of each test case (e.g., `[Test 5] ECC Error - Data Flip`).
- Use `$monitor` to track changes in key signals:
  - `clk`, `rst_n`, `we`, `addr_a`, `addr_b`, `data_in`, `data_out`, and `ecc_error`.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
