Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `cvdp_sram_fd` module. The assertions should ensure that the module accurately implements the full duplex SRAM.

## **RTL Design Overview**  
 
A full-duplex SRAM allows simultaneous read and write operations on two separate ports (Port A and Port B)

### **Key Components of the Module**       

1. **Parameters:**
   - `DATA_WIDTH` (default value: 8): Defines the width of the data bus.
   - `ADDR_WIDTH` (default value: 4): Defines the width of the address bus.
   - **Derived Parameter:**
     - `RAM_DEPTH`: Determines the depth of the memory. It is derived using the ADDR_WIDTH parameter to match the full range of unique addresses possible with the given address width.

2. **Ports:**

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
     
3. **Operational Behavior:**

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

4. **Simultaneous Access Handling:**
   - The memory supports simultaneous operations on both ports, including:
     - Reads on both ports.
     - Writes on both ports.
     - A read on one port and a write on the other.
   - **Same Address Access:**
     - **If both ports access the same address:**
       - Read and write: Follows a "read-first" approach which means that if a write and read occur at the same address simultaneously, data previously stored at the address appears on the output while the input data is being stored in memory.
       - Reads on both ports: Supports with both ports providing the same output data.
       - It is assumed that the write access will not occur for the same address on both ports together. Such a collision is not handled. 

5. **Assumptions and Constraints:**
   - All inputs are synchronous and are sampled on the rising edge of `clk`.
   - Input addresses (`a_addr`, `b_addr`) are within the valid range (`0` to `RAM_DEPTH - 1`).
   - Data inputs (`a_wdata`, `b_wdata`) are valid when write enables (`a_we`, `b_we`) are high.
   - If neither read nor write is enabled for a port during a clock cycle (with `ce` high), the port maintains its previous output state.
   
6. **Boundary Conditions:**
    - **Data Width and Address Width:**
      - `DATA_WIDTH` and `ADDR_WIDTH` are positive integers greater than zero.
   
---

## **Assertion Details**  
The assertions should verify the following conditions:  
- **Read first behavior and Simultaneous access handling**
- **Behaviour with chip enable deasserted and the behaviour when chip enable is asserted with no read or write enabled.**

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
