Modify the existing SystemVerilog testbench to include a **SystemVerilog checker** to validate the output of a **cascaded adder module** `cascaded_adder`, which performs the summation of multiple input data elements. The **stimulus is provided**, and the checker should verify that the **DUT (Design Under Test)** correctly computes the cumulative sum of all input elements.

---
## **Design Functionality**

1. **Cascaded addition process of the design**:  
   - The module receives `IN_DATA_NS` elements, each `IN_DATA_WIDTH` bits wide, as a **flattened 1D vector (`i_data`)**.  
   - Parameter REG (default = 4'b1010) Controls whether each intermediate stage in the adder tree will be registered or combinational. Each bit of REG corresponds to one summation stage, starting from the least significant bit (LSB) at the first stage.
       - 1: The stage will be registered, introducing a clock cycle latency.
       - 0: The stage will be combinational, with no added latency.
       - The width of REG should match IN_DATA_NS to allow control over each stage in the adder tree.
   - The sum of the elements is computed using **cascaded addition**, where each stage accumulates the sum from the previous stage.  
   - The final sum is stored in `o_data`.

2. **Latency**:  
   - Minimum latency: The minimum latency for `o_valid` is a fixed latency of 2 clock cycles (Example: when REG = 4'b0000, all stages of the adder tree are combinational,with input-output latching adding the 2 clock cycle latency.).
    - Maximum latency: The maximum latency for `o_valid` when all bits of REG are 1, is IN_DATA_NS+2 clock cycles (Example: when REG = 4'b1111 all stages registered. There will be a 4 cycle latency for the stages in the adder + 2 cycles for input and output latching)

3. **Control signal behavior**:  
   - **Reset (`srst`)**: Active-high synchronous reset that clears all registers and sets `o_valid` and `o_data` to zero.  
   - **Input Valid (`i_valid`)**: Active-high signal that indicates valid input data.  
   - **Output Valid (`o_valid`)**: Active-high signal that indicates when `o_data` contains valid summed output data.  

### **Inputs and Outputs of the RTL design**

#### **Inputs**
- `clk`: Clock signal (positive edge-triggered).  
- `srst`: Active-high synchronous reset.  
- `i_valid`: Active-high signal indicating valid input.  
- `[IN_DATA_WIDTH*IN_DATA_NS-1:0] i_data`: Flattened 1D representation of `IN_DATA_NS` input elements.  

#### **Outputs**
- `o_valid`: Active-high signal indicating valid output.  
- `[(IN_DATA_WIDTH+$clog2(IN_DATA_NS))-1:0] o_data`: Computed sum of `IN_DATA_NS` input elements.  

### **Example of input data flattening**

Suppose the module processes `IN_DATA_NS = 4` elements per cycle, each `IN_DATA_WIDTH = 16` bits:

- **Input Data Elements**:  

```text
i_data = {data4, data3, data2, data1}
```

Where data1 is the least significant element and data4 is the most significant.

- **Summation Example**:  
```text
o_data = data1 + data2 + data3 + data4
```

---

## **Testbench Details**

### **1. Instantiation**
-  `cascaded_adder` is instantiated as `dut`, with all input and output signals connected.

### **2. Clock generation**
- The testbench uses a **500 MHz clock** to synchronize the DUT.
- The **clock period is 2 ns**, meaning the signal toggles **every 1 ns**.

### **3. Testbench components**

#### **Parameters**
- IN_DATA_WIDTH, IN_DATA_NS: Define input data size and number of elements.
- REG: Controls whether each intermediate stage in the adder tree should be registered or combinational.
- NUM_SAMPLES: Number of test samples for verification.

#### **Signals**
- clk: Clock signal.
- srst: Active-high synchronous reset.
- i_valid: Input valid signal.
- i_data: Input data containing IN_DATA_NS elements.
- o_valid: Output valid signal.
- o_data: Computed sum of input elements.
- i_data_queue: Queue storing input data samples for verification.
- o_data_queue: Queue storing expected output sums for verification.
- o_data_expected: Expected sum for verification.
- i_valid_cnt: Counter tracking the number of valid inputs processed.
- give_input: Signal to enable data input
- give_input_reg: Shift register controlling input enable.

### **4. Stimulus provided**
- The existing testbench randomly generates stimulus for the following input signals:
  - i_data: Provide randomized input data.
  - i_valid: Toggle the input valid signal randomly to simulate realistic input patterns.
- Ensures input data is applied:
  - Every next clock cycle if `count_ones(REG) < 2`.
  - After `count_ones(REG)` cycles if `count_ones(REG) ≥ 2`.
- Testbench uses `give_input_reg` as a shift register to control input enable timing.
     
### **5. Modification required with the use of queues in verification and checker functionality**
- Queues enable continuous input processing without waiting for prior results.
- This allows new inputs to be applied every clock cycle, while previous results are still in computation.
- The process works as follows:
  1. When `i_valid` is asserted, push `i_data` into `i_data_queue`.
  2. After(count_ones(REG)+2) cycles when `o_valid` is asserted:
     - Pop the corresponding `i_data` from `i_data_queue`.
     - Compute `o_data_expected` as the sum of all elements in `i_data`.
     - Compare `o_data_expected` with `o_data`.
  3. If a mismatch occurs, log an error using `$error` and end the simulation, reporting errors

### **6. Simulation control**
- Use `$display` statements to log test case execution.  
- Print a message if all cases pass; otherwise, report errors.  

---

## **Expected Deliverables**
- **SystemVerilog checker** that uses existing stimulus and verifies the `cascaded_adder` module’s output against expected results with added checker logic.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
