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

Design a SystemVerilog module named `simd_matrix_engine_top` that implements a **two‑level SIMD-based matrix arithmetic engine**. The module processes two flattened square input matrices using **SIMD vector instructions** and produces a flattened result matrix through parallel lane computation.

---

### Module Requirements:

The module should accept two sets of flattened matrix inputs, one for matrix A and one for matrix B, and apply a specified vector operation (ADD, SUB, or MUL) in **SIMD-width chunks**. It should generate a flattened result matrix as output and indicate when the computation is complete using a `done` signal.

---

### Two‑Level Execution Logic:

#### Primary Level: FSM-Based Matrix Traversal
Use a finite state machine (FSM) to manage matrix traversal row-by-row and column-by-column. The FSM must include the following states:

- `IDLE`: Waits for `start` to assert.
- `COMPUTE`: Slices rows into `SIMD_WIDTH` chunks and feeds them into the SIMD datapath.
- `STORE`: Captures and writes the SIMD results into the output buffer.
- `DONE`: Asserts `done` and resets the FSM to IDLE.

#### Secondary Level: SIMD Lane Computation
The sliced matrix chunks are passed into a `simd_datapath` submodule that instantiates parallel `simd_lane` units. Each lane performs the selected operation (ADD, SUB, or MUL) and returns individual results. These are packed into the output result vector for storage.

---

###  Default Behavior:

- If no valid operation is selected (`op_select` outside `000`, `001`, `010`), default all SIMD results to 0.
- If `start` is not asserted, the FSM remains in the `IDLE` state, and all outputs remain inactive.
- If no lane is valid, the result should be zero, and `ready` should be asserted immediately.

---

### Interfaces

 Parameterization

- N: Defines the number of rows and columns in each square matrix (default: 8).

SIMD_WIDTH:
- Number of parallel processing lanes (default: 4). This allows row slices to be processed in parallel across the SIMD datapath.

DATA_WIDTH:
- Bit-width of each matrix element (default: 16).

#### Clock and Reset

- `clk` (1-bit): Clock input
- `rst` (1-bit): Synchronous active-high reset

#### Data Inputs

- `mat_a_flat` (N×N×DATA_WIDTH): Flattened input matrix A
- `mat_b_flat` (N×N×DATA_WIDTH): Flattened input matrix B

#### Control Inputs

- `start` (1-bit): Start computation
- `op_select`: Operation code:
  - `3'b000`: ADD
  - `3'b001`: SUB
  - `3'b010`: MUL

#### Outputs

- `mat_result_flat` (N×N×DATA_WIDTH): Flattened result matrix
- `done` (1-bit): Asserted for one cycle when processing is complete

---

### Comprehensive Testbench:

Develop a complete SystemVerilog testbench that:

- Instantiates the `simd_matrix_engine_top` module
- Applies a wide range of **matrix operand test vectors** including:
  - All-zero matrices
  - All-maximum-value matrices
  - Alternating bit patterns
  - Identity matrix patterns
  - Fully randomized values
- Applies all supported operations (ADD, SUB, MUL)
- Includes matrix slicing and flattening helpers (`flatten_matrix`, `unflatten_matrix`)
- Uses `$display` to report:
  - Current test ID
  - Operation performed
  - Input and output matrix content
- Uses `$monitor` to trace signal transitions (e.g., FSM states, `done`)
- Ends simulation with `$finish` after all test cases are completed

---

### Design Reference:

Refer to the functional specification in `docs/simd_datapath_specs.md` and `docs/simd_lane_specs.md` for functional specifications and creation.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
