Modify the given SystemVerilog testbench to include checkers to validate the output of **axi_dsp_op** module, that calculates the multiply accumulate operation inside DSP unit and is communicating through AXI lite interface. In this design, the control unit is triggered externally and is responsible to start and stop the DSP unit. The dual port RAM stores the operands (A,B,C and O) and gives read/write access to DSP unit and AXI lite channels. The **stimulus is provided**, and the modified testbench should add the logic to verify that the **DUT (Design Under Test)** correctly computes the output according to the expected behavior.

---

## **1. Design Details**

### **1.1 Parameterization**

| Parameter | Description                                           | Default Value | Sizing         |
|-----------|-------------------------------------------------------|---------------|----------------|
| `ADDR_W`  | Address width of AXI read and write channels (global) | 2 bits        | Multiples of 2 |
| `DATA_W`  | Data width of AXI read and write channels (local)     | 32 bits       | User Dependent |
| `STRB_W`  | Strobe width of AXI write channel (local)             | 4 bits        | DATA_W/8       |
| `OPR_A_W` | Operand A width for DSP MAC operation (local)         | 32 bits       | Same as DATA_W |
| `OPR_B_W` | Operand B width for DSP MAC operation (local)         | 32 bits       | Same as DATA_W |
| `OPR_C_W` | Operand C width for DSP MAC operation (local)         | 32 bits       | Same as DATA_W |
| `OPR_O_W` | Operand O width for DSP MAC operation (local)         | 32 bits       | Same as DATA_W |

---

### **1.2 Functional Behavior**

#### **AXI Handshakes**
- **Read Handshakes**:  
  - Read address and data valid/ready handshakes occur for **valid memory addresses**.
  - **Out-of-range addresses** result in a read response (`SLVERR`).

- **Write Handshakes**:  
  - Write address and data valid/ready handshakes occur for **valid memory addresses (first four word addresses)**.
  - **Out-of-range or invalid addresses** result in a write response (`SLVERR`).

#### **Reading and Writing to Dual-Port RAM**
- **Operands (`A, B, C`)** are written to RAM via AXI and fetched by the DSP unit.
- **Operand `O` (output)** is written by the DSP unit and read by AXI.

#### **Strobe Behavior**
- Each bit of write strobe is a byte enable for data. 
- In case of inactive strobe bit, the byte data will retain its previous state and is not made zero.

#### **Control Unit Behavior**
- **`trigger_ctrl`**: Starts the control unit.
- **`start`**: Starts the DSP unit.
- **`stop`**: Stops the DSP unit and clears the result register.

#### **DSP Unit Behavior**
- Performs **multiplication**, **accumulation**, and **truncation** of registered operands and stores the result.

#### **Reset Behavior**
- **`ARESET_n` (Active-low reset)**: Clears registers/memory and sets `ready's` of channels from the slave to high.

### **1.3 Timing Behavior**
   - Fetching the operands from DPRAM to DSP take 3 consecutive read cycles. 
   - The result is registered 
   - The RDATA is sequential which takes a cycle

The overall result read latency is **5 cycles**

---

## **2. Interface Details**

### **2.1 Inputs**
| Signal Name    | Description                                 |
|----------------|---------------------------------------------|
| `ACLK`         | Global clock signal (rising-edge triggered) |
| `ARESET_n`     | Active-low asynchronous reset               |
| `trigger_ctrl` | External signal to start the control unit   |
| `AWADDR`       | Write address                               |
| `AWVALID`      | Write address valid                         |
| `WDATA`        | Write data                                  |
| `WSTRB`        | Write strobe (byte enables)                 |
| `WVALID`       | Write data valid                            |
| `BREADY`       | Write response ready                        |
| `ARADDR`       | Read address                                |
| `ARVALID`      | Read address valid                          |
| `RREADY`       | Read data ready                             |

### **2.2 Outputs**
| Signal Name | Description                             |
|-------------|-----------------------------------------|
| `AWREADY`   | Write address ready                     |
| `WREADY`    | Write data ready                        |
| `BRESP`     | Write response (`OKAY = 0, SLVERR = 2`) |
| `BVALID`    | Write response valid                    |
| `ARREADY`   | Read address ready                      |
| `RDATA`     | Read data                               |
| `RRESP`     | Read response (`OKAY = 0, SLVERR = 2`)  |
| `RVALID`    | Read data valid                         |

---

## **3. Testbench Requirements**

### **3.1 Instantiation**
- `axi_dsp_op` is already instantiated as `u_axi_dsp_op` with all necessary **input and output connections**.

### **3.2. Clock and Reset Generation**
- The clock is already generated with time period of **10ns**.
- The reset is active-low which is asserted after **50ns**.

### **3.3. Testbench Components**

#### **Local Parameters**
- `RES_RD_LATENCY`: The latency of valid read data from trigger.
- All other design parameters with default values declared as localparameters

#### **Internal Signals**
- `clk`: Clock signal.  
- `arst_n`: Asynchronous reset.  
- All the module interface signals in lower case
- `out_data`: Obtained data from module
- `exp_result`: Expected result
- `A_rand`: A signal to hold random data generated for operand a that can be passed to DUT and reference/ expected data function.
- `B_rand`: A signal to hold random data generated for operand b that can be passed to DUT and reference/ expected data function.
- `C_rand`: A signal to hold random data generated for operand c that can be passed to DUT and reference/ expected data function.

### **3.4. Design Under Test (DUT)**
- The **stimulus is provided**, which applies test patterns to the DUT.  
- The testbench should focus on enhancing this by **writing a checker** that verifies correctness.

---

## **4. Test Procedure**

The testbench must validate the **following test cases**:
#### **1. Writing through AXI**
- Make sure to check the `bresp` if it is `OKAY` or `SLVERR` . 
#### **2. Reading through AXI**
- Make sure to check the `rresp` if it is `OKAY` or `SLVERR` and return the data read from design for comparison with expected data
#### **3. Edge Cases**
- Check the expected results of **0s** and **maximum signal width values** for address, data, and strobe.
- Check the **invalid write addresses** (memory addresses > 3 are **read-only**).


### **4.1 Checker Functionality**
- Implement a **checker logic** that:
  - Computes the **expected output** using a reference model based on the **Multiply Accumulate Operation** and the result truncated to use only 32bits LSB of result. The computation should be done in a function and it should take operands and strobe as arguments. The functions should return the expected result. Note that the design retains the previous state of data in case of inactive strobe bit so the memory address where the masked data is to be written to should be read with cross referencing from design.
  - Compares the **DUT output (`out_data`)** against the expected result (`exp_result`).
  - Reports errors using `$error` when mismatches occur and display the failing result with operands otherwise only display the passing result.

### **4.2 Simulation Control**
- Use `$display` statements to log test case execution.
- Print **"All tests passed."** if all cases pass; otherwise, report errors and stop the simulation.

---

## **Expected Deliverables**
- Modified testbench with **SystemVerilog checker** that verifies the `axi_dsp_op` module's output against expected results.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
