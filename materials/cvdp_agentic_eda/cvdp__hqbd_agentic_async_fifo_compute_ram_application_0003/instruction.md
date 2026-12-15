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
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Create a self-checking test bench in SystemVerilog for a Verilog module named `async_fifo`. The **async_fifo** design is a parameterizable asynchronous FIFO module. It uses separate clock domains for writing and reading, providing safe data transfer between two clock domains. The design employs dual-port memory and Gray-coded pointers for reliable synchronization. The test bench should systematically generate input vectors along with checkers and apply them to the module under test (MUT).

# Stimulus and checker Generation

Below are all test cases designed to verify the `async_fifo` module.

**Setup:**
- `p_data_width = 8`
- `p_addr_width = 4`
- Write clk = 10 ns, Read clk = 12 ns

---

## Test Case 1: Basic Write-Read

**Description:**  
Write a sequence of data and read it back with asynchronous clocks.

**Sequence:**
1. Deassert resets.
2. Write 8 sequential values.
3. Read back all values.

**Expected Output:**
- Read data matches write data in order.
- `o_fifo_empty` = 1 after final read.
- `o_fifo_full` remains 0.

---

## Test Case 2: Fill-and-Drain (Full/Empty Flag Test)

**Description:**  
Completely fill and then completely drain the FIFO.

**Sequence:**
1. Write 16 items to FIFO.
2. Observe `o_fifo_full = 1`.
3. Read all data.
4. Observe `o_fifo_empty = 1`.

**Expected Output:**
- Full flag asserted on 16th write.
- Empty flag asserted after final read.
- Data preserved in order.

---

## Test Case 3: Pointer Wrap-Around

**Description:**  
Test pointer wrap-around logic at FIFO depth boundaries.

**Sequence:**
1. Continuously write 20 items.
2. Slowly read back data.

**Expected Output:**
- No data corruption.
- Flags assert/deassert correctly.
- Wrap-around handled correctly i.e data will not be overwritten. 

---

## Test Case 4: Write Domain Reset

**Description:**  
Test behavior when only the write side is reset.

**Sequence:**
1. Write till Fifo is full.
2. Reset `i_wr_rst_n`.
3. Read Back.

**Expected Output:**
- Write pointer resets.
- o_fifo_full should dessert.
- Read should all be 0.

---

## Test Case 5: Read Domain Reset

**Description:**  
Test behavior when only the read side is reset.

**Sequence:**
1. Continuously write data.
2. Reset `i_rd_rst_n`.
3. Read Back.

**Expected Output:**
- Read pointer resets and o_fifo_empty should assert.
- Read should all be 0.

---

## Test Case 6: Simultaneous Reset

**Description:**  
Reset both domains simultaneously.

**Sequence:**
1. Write and read some data.
2. Assert both resets.
3. Resume operation.

**Expected Output:**
- FIFO is reset (empty).
  - o_fifo_full should dessert.
  - o_fifo_empty should assert.
- No data corruption.
- Full functionality restored.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
