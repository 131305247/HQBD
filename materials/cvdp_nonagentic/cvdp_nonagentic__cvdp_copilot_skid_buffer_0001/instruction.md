Complete the module named `pipelined_skid_buffer` in System Verilog. The module should meet the specifications below.

---


## Design specification:  `pipelined_skid_buffer`

Design a pipelined buffer system for efficient data transfer between modules using skid buffers and registers. The pipelined system should consist of the following components:

### **Interface:**

**Input signals:**

 - `clock`: Input clock signal.
 - `rst`: Active-high asynchronous reset to initialize the system.
 - `data_i[3:0]`: Input data bus.
 -  `valid_i`: Indicate the input is valid. 
 - `ready_i`: To indicate downstream readiness.

**Output signals:**

 - `data_o[3:0]`: output data bus
 - `valid_o`:  Indicate the output is valid for downstream blocks. 
 - `ready_o`: to signal readiness of pipelined register to receive data from upstream blocks.

### **Internal Functionality:**

**Skid Buffer Modules:**

Implement data buffering and back pressure handling using a `skid_buffer` module.
Each skid buffer should handle ready/valid handshake signals and ensure data flow control.

**Register Modules:**

Use register modules to store and forward data while maintaining valid and ready signals.

**Pipelined Structure:**

The design should include:
An input skid buffer (`skid_0`) for data input and initial buffering.
A register (`reg1`) to store and forward data after the first buffer.
A second skid buffer (`skid_2`) for intermediate buffering.
Another register (`reg3`) at the end to finalize the data pipeline.

**Signal Flow and Ports:**


Requirements:

The design must handle the following:
Proper handshake between ready and valid signals at each stage.
Accurate data transfer through the pipeline, maintaining sequential integrity.
Reset logic to clear pipeline states during initialization or reset conditions.
Deliverables:


## Design specification:  `register`

Design a **register module** for a data pipeline system to store and forward data between stages. The module should support a handshake mechanism using ready and valid signals. The requirements for the register module are as follows:  

### Module Functionality:
1. **Data Storage and Forwarding:**
   - The register should temporarily store the input data (`data_in`) and make it available on the output (`data_out`) when valid and ready conditions are met.  

2. **Handshake Support:**
   - The module should implement a ready-valid handshake protocol:
     - Input signals: `valid_in`, `ready_in`.  
     - Output signals: `valid_out`, `ready_out`.  

3. **Reset Logic:**
   - On assertion of the reset signal (`rst`), the register should clear all internal states, including the stored data (`mem`) and the data validity status (`data_present`).  

### **Interface:**
- **Inputs:**
  - `clk`: Clock signal for synchronous operation.
  - `rst`: Active-high reset to initialize the module.
  - `data_in`: 4-bit input data to be stored in the register.
  - `valid_in`: Indicates that input data is valid.
  - `ready_in`: Indicates readiness of downstream logic to accept data.

- **Outputs:**
  - `data_out`: 4-bit output data from the register.
  - `valid_out`: Indicates that the register contains valid data for downstream consumption.
  - `ready_out`: Indicates the register is ready to accept new input data.

### Design Details:
- Use an internal memory register (`mem`) to store the input data.  
- Track the validity of the stored data using a flag (`data_present`).  
- On reset, clear the stored data and validity flag.  
- Maintain current data until downstream logic indicates readiness to accept it (`ready_in`).  


## Design specification:  `skid buffer`


Design a **skid_buffer** module to support data transfer in a pipelined system. The skid buffer should handle back pressure and ensure that no data is lost when the downstream module is not ready to receive data. The design must use a single register to temporarily store data when needed.

### Interface:

- **Inputs:**
  - `clk`: Clock signal for synchronous operation.  
  - `reset`: Active-high reset to clear all internal states.  
  - `i_data`: 4-bit input data to the skid buffer.  
  - `i_valid`: Indicates that the input data is valid.  
  - `i_ready`: Indicates the readiness of downstream logic to accept data.  

- **Outputs:**
  - `o_data`: 4-bit output data from the skid buffer.  
  - `o_valid`: Indicates that the output data is valid and ready for consumption.  
  - `o_ready`: Indicates that the skid buffer is ready to accept new input data.  


### Module Functionality:
1. **Data Skid Management:**
   - Temporarily store incoming data when the downstream module indicates it is not ready (`i_ready` is low).  
   - Forward data directly to the output when no buffering is required.  

2. **Control Logic:**
   - Use a `buffer` flag to indicate whether the internal register (`data_reg`) is storing a value.  
   - Handle conditions where the downstream module becomes ready (`i_ready` goes high) to accept buffered data.  


### Design Details:
- Use an internal register (`data_reg`) to temporarily store the incoming data when the downstream module is not ready.  
- The `buffer` flag determines whether the buffer currently holds data.  
- On reset, clear both the `buffer` flag and the internal register.  
- Directly forward data to the output when no buffering is necessary.  

## **Task: Complete the Verilog Implementation**

Using the provided specifications, complete the following Verilog template. Ensure correctness and synthesizability.  

```verilog
module pipelined_skid_buffer(
    input wire clock,
    input wire rst,

    input wire [3:0] data_i,
    input wire valid_i,
    output wire ready_o,
    output wire valid_o,
    output wire [3:0] data_o,
    input wire ready_i

    );    
//insert your code here

endmodule

module register(
    input clk,
    input rst,

    input [3:0] data_in,
    input valid_in,
    output ready_out,
    output valid_out,
    output [3:0] data_out,
    input  ready_in    
    );
//insert your code here

endmodule


module skid_buffer(

input  clk,
input  reset ,

input  [3:0]i_data,
input  i_valid,
output o_ready,

output [3:0]o_data,
output o_valid,
input  i_ready

);

//insert your code here

endmodule

```


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
