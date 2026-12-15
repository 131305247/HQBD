Modify the given testbench to validate the results of a **full-duplex dual-port Static Random Access Memory (SRAM)** design named `cvdp_sram_fd` that allows simultaneous read and write operations on two separate ports (Port A and Port B). The stimulus is already provided and the modification should implement the checker logic that validates the functionality of the design described below.

## Design Details
1. **Module Name:** `cvdp_sram_fd`

2. **Parameters:**
   - `DATA_WIDTH` (default value: 8): Defines the width of the data bus.
   - `ADDR_WIDTH` (default value: 4): Defines the width of the address bus.
   - **Derived Parameter:**
     - `RAM_DEPTH`: Determines the depth of the memory. Should be derived using the ADDR_WIDTH parameter to match the full range of unique addresses possible with the given address width.

3. **Ports:**

   - **Clock and Control Signals:**
     - `input clk`: Clock signal.
     - `input ce`: Active-high chip enable signal.

   - **Port A Signals:**
     - `input a_we`: Active-high write enable for Port A.
     - `input a_oe`: Active-high output (read) enable for Port A.
     - `input [ADDR_WIDTH-1:0] a_addr`: Address bus for Port A.
     - `input [DATA_WIDTH-1:0] a_wdata`: Write data bus for Port A.
     - `output logic [DATA_WIDTH-1:0] a_rdata`: Read data output for Port A.

   - **Port B Signals:**
     - `input b_we`: Active-high write enable for Port B.
     - `input b_oe`: Active-high output (read) enable for Port B.
     - `input [ADDR_WIDTH-1:0] b_addr`: Address bus for Port B.
     - `input [DATA_WIDTH-1:0] b_wdata`: Write data bus for Port B.
     - `output logic [DATA_WIDTH-1:0] b_rdata`: Read data output for Port B.

4. **Clock Behavior:**
   - The module should operate on the **positive edge** of the clock signal `clk`.
   - There is no reset signal; initial memory contents to be left undefined.

5. **Chip Enable (`ce`):**
   - When `ce` is **low**, the memory ignores all inputs and does not perform read or write operations (`a_rdata` and `b_rdata` should be set to zero).
   - When `ce` is **high**, the memory operates normally.

6. **Memory Array:**
   - Implement an internal memory array `mem` with depth `RAM_DEPTH` and width `DATA_WIDTH`.

7. **Operational Behavior:**

   - **Port A Operations:**
     - **Write Operation:**
       - Occurs when `ce` and `a_we` are high.
       - The data on `a_wdata` is written to the memory location specified by `a_addr`.
     - **Read Operation:**
       - Occurs when `ce` is high,  and `a_oe` is high.
       - The data from the memory location specified by `a_addr` is loaded into `a_rdata`.
       - `a_rdata` retains its previous value if `a_oe` is low while `ce` is high
     - **Priority:**
       - If both `a_we` and `a_oe` are high, the read operation takes precedence, where data previously stored at the address appears on the output while the input data is being stored in memory.
     - **Timing:**
       - **Write Latency:** 1 clock cycle.
       - **Read Latency:** 1 clock cycle.

   - **Port B Operations:**
     - This port behaves same as Port A. The signals controlling this port are `b_we`, `b_oe`, `b_addr`, `b_wdata` and the output is driven on `b_rdata`.

8. **Simultaneous Access Handling:**
   - The memory should support simultaneous operations on both ports, including:
     - Reads on both ports.
     - Writes on both ports.
     - A read on one port and a write on the other.
   - **Same Address Access:**
     - **If both ports access the same address:**
       - Read and write: Follow a "read-first" approach which means that if a write and read occur at the same address simultaneously, data previously stored at the address appears on the output while the input data is being stored in memory.
       - Reads on both ports: Should be supported with both ports providing the same output data.
       - It is assumed that the write access will not occur for the same address on both ports together. Such a collision need not be handled. 

9. **Assumptions and Constraints:**
   - All inputs are synchronous and are sampled on the rising edge of `clk`.
   - Input addresses (`a_addr`, `b_addr`) are within the valid range (`0` to `RAM_DEPTH - 1`).
   - Data inputs (`a_wdata`, `b_wdata`) are valid when write enables (`a_we`, `b_we`) are high.
   - If neither read nor write is enabled for a port during a clock cycle (with `ce` high), the port maintains its previous output state.

10. **Boundary Conditions:**
    - **Data Width and Address Width:**
      - `DATA_WIDTH` and `ADDR_WIDTH` must be positive integers greater than zero.


## Testbench requirements:

### Instantiation

- Module Instance: The `cvdp_sram_fd` module is instantiated as `DUT`, with the input and output signals connected for testing.

#### 1. Device Under Test (DUT)
- **cvdp_sram_fd Instantiation**:
  - cvdp_sram_fd module is already configured with the parameters for data and address widths.
  - DUT is connected to the testbench signals for clock, control, and data handling.

#### 2. Testbench Functionality
- **Clock Generation**:
  - Given testbench generates a continuous clock with a period of 10 ns (100 MHz frequency).
- **Input Data Initialization and Driving**:
  - Testbench intializes test data and control signals as input to the DUT.
  - It sequentially loads data into the DUT and initiates the operation.

#### 3. Test Procedures
- **Deterministic Test Case**:
  - Provide the given set of testcases as inputs to the design
  - Add RTL code to perform checking of the output from the DUT and matching it with the expected output.
  - Ensure RTL functionality described above (including operations on both ports, and simultaneous access) matches the expected output.
  - Feed the input data and control signal to the DUT as required by different test cases.

#### 4. Output Verification
- **Comparison of DUT Output with Expected Result**:
  - Use `$error` to report test failure if the outputs do not match.
### 5. Simulation Control
- Execute the test cases using procedural blocks, monitoring the process with appropriate delays and synchronization methods.
- Use `$display` to log results and facilitate debugging.

## Deliverables
Provide a modified **complete SystemVerilog testbench** that effectively tests and verifies the `cvdp_sram_fd` module's functionality for the input data as expected.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
